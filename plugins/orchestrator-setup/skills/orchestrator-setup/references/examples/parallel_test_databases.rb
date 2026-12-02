# frozen_string_literal: true

require "open3"
require "pg"
require "set"

# Lifecycle helpers for Rails parallel test worker databases (`<test_db>_<N>`).
#
# `config/database.yml` ends every test database name with {WORKER_MARKER}
# (`-w`), which workspace sanitization (`gsub(/[^a-z0-9_]/i, "_")`) can never
# produce. Parallel workers append `_<N>` to produce `<test_db>-w_<N>`, so
# worker databases can never collide with another worktree's base test database
# (such as `<ours>_345` or an all-digit workspace).
#
# {drop_worker} drops a worker's own database when it exits without hanging the
# test run on failure. {cleanup_leftovers} removes idle worker databases left
# behind by killed runs for the current worktree only. {orphaned_databases}
# identifies idle databases belonging to deleted worktrees for opt-in pruning.
module ParallelTestDatabases
  # Suffix on every test database name in `config/database.yml`. Cannot be
  # produced by workspace sanitization because `-` is mapped to `_`.
  WORKER_MARKER = "-w"

  # Valid base test database name: `<app>_test-w` or `<app>_test_<workspace>-w`.
  TEST_BASE_PATTERN = /\A[a-z0-9_]+_test(?:_[a-z0-9_]+)?#{Regexp.escape(WORKER_MARKER)}\z/

  # Standard Rails environment names excluded from the legacy `<app>_test_<ws>`
  # pattern so a sibling app named `<app>_test` (e.g. `<app>_test_development`,
  # `<app>_test_production`) is never mistaken for a workspace test database.
  RESERVED_ENV_NAMES = %w[development test staging production].freeze

  module_function

  # Whether a database name is a valid base test database name carrying
  # {WORKER_MARKER}.
  #
  # @param name [String, nil]
  # @return [Boolean]
  def test_base_database?(name)
    TEST_BASE_PATTERN.match?(name.to_s)
  end

  # Exact pattern matching parallel worker databases for a given base test
  # database name (`<base>_<digits>`, where `<base>` ends with {WORKER_MARKER}).
  #
  # @param base_database [String] base test database name (e.g. `myapp_test_wt-w`)
  # @return [Regexp]
  def worker_database_pattern(base_database)
    unless test_base_database?(base_database)
      raise ArgumentError, "base_database '#{base_database}' must be a test database ending in '#{WORKER_MARKER}'"
    end

    /\A#{Regexp.escape(base_database)}_\d+\z/
  end

  # Whether a database name is a parallel worker database belonging to
  # `base_database`.
  #
  # @param name [String] candidate Postgres database name
  # @param base_database [String] base test database name for this worktree
  # @return [Boolean]
  def worker_database?(name, base_database:)
    worker_database_pattern(base_database).match?(name.to_s)
  end

  # Drops the current parallel worker's `_<worker>` database(s) on teardown.
  #
  # Rails invokes `parallelize_teardown` both in each worker (with an integer
  # `worker` id) and again in the parent process (with `worker = nil`). Passing
  # `nil` is a no-op so the base test database and `ENV["VERBOSE"]` are never
  # touched. Errors during drop are warned and swallowed so the worker always
  # calls `stop_worker` and never hangs the parent runner.
  #
  # @param worker [Integer, nil] parallel worker index
  # @param env_name [String] Active Record environment name
  # @param configs [Array<ActiveRecord::DatabaseConfigurations::DatabaseConfig>, nil]
  #   optional override for testing
  # @return [void]
  def drop_worker(worker, env_name: ActiveRecord::ConnectionHandling::DEFAULT_ENV.call, configs: nil)
    return if worker.nil? || !ActiveSupport.parallelize_test_databases

    ActiveRecord::Base.connection_handler.clear_all_connections!(:all) if configs.nil?

    db_configs = configs || ActiveRecord::Base.configurations.configs_for(env_name: env_name, include_hidden: true)
    db_configs.each do |db_config|
      next unless db_config.database_tasks?
      next unless db_config.database.to_s.end_with?("#{WORKER_MARKER}_#{worker}")

      begin
        with_admin_connection(db_config) do |conn|
          conn.exec("DROP DATABASE IF EXISTS #{conn.quote_ident(db_config.database)}")
        end
      rescue StandardError => e
        warn "ParallelTestDatabases: could not drop '#{db_config.database}' (#{e.class}: #{e.message}); leaving for cleanup"
      end
    end
  rescue StandardError => e
    warn "ParallelTestDatabases: teardown failed for worker #{worker} (#{e.class}: #{e.message})"
  end

  # Parent-process teardown sweep run after all parallel worker processes have
  # exited. Active Record's own cleanup calls `discard!` on worker pools before
  # `parallelize_teardown`, which can leave a worker's socket open until the
  # worker exits; this pass drops any remaining idle worker databases for this
  # worktree without ever raising or touching active databases.
  #
  # @param env_name [String] Active Record environment name
  # @return [void]
  def cleanup_after_workers(env_name: ActiveRecord::ConnectionHandling::DEFAULT_ENV.call)
    return unless ActiveSupport.parallelize_test_databases
    return if ENV["DATABASE_URL"].present?

    cleanup_leftovers(env_name: env_name)
  rescue StandardError => e
    warn "ParallelTestDatabases: post-worker cleanup failed (#{e.class}: #{e.message})"
  end

  # Drops idle leftover `<test_db>_<N>` databases for this worktree only.
  #
  # Refuses to run when `DATABASE_URL` is set or when the configured database
  # name is not a marked test database (`<app>_test... -w`). Databases with
  # active connections, the base test database, development databases, and
  # other worktrees' databases are never touched.
  #
  # @param env_name [String] Active Record environment name
  # @param configs [Array<ActiveRecord::DatabaseConfigurations::DatabaseConfig>, nil]
  #   optional override for testing
  # @return [Array<String>] names of databases that were dropped
  def cleanup_leftovers(env_name: "test", configs: nil)
    if ENV["DATABASE_URL"].present?
      raise ArgumentError, "Refusing to clean up parallel test databases while DATABASE_URL is set"
    end

    db_configs = configs || ActiveRecord::Base.configurations.configs_for(env_name: env_name, include_hidden: true)
    dropped = []

    db_configs.each do |db_config|
      next unless db_config.database_tasks?

      base_database = db_config.database
      unless test_base_database?(base_database)
        raise ArgumentError, "Refusing to clean up non-test or unmarked database '#{base_database}'"
      end

      dropped.concat(drop_idle_workers_for(db_config))
    end

    dropped
  end

  # Drops idle pre-`-w` legacy test databases (`<app>_test_<ws>` and
  # `<app>_test_<ws>_<N>`) for the current worktree only.
  #
  # Refuses to run when `DATABASE_URL` is set or when the configured database
  # name is not a marked test database (`<app>_test...-w`). Main checkout
  # databases (`<app>_test-w`), active databases, and other worktrees' databases
  # are never touched.
  #
  # @param env_name [String] Active Record environment name
  # @param app_name [String, nil] sanitized application prefix (defaults to {.app_name_for})
  # @param configs [Array<ActiveRecord::DatabaseConfigurations::DatabaseConfig>, nil]
  #   optional override for testing
  # @return [Array<String>] names of databases that were dropped
  def cleanup_legacy_test_databases(env_name: "test", app_name: nil, configs: nil)
    if ENV["DATABASE_URL"].present?
      raise ArgumentError, "Refusing to clean up legacy test databases while DATABASE_URL is set"
    end

    resolved_app = app_name || app_name_for
    raise ArgumentError, "app_name must be present" if resolved_app.blank?

    db_configs = configs || ActiveRecord::Base.configurations.configs_for(env_name: env_name, include_hidden: true)
    dropped = []

    db_configs.each do |db_config|
      next unless db_config.database_tasks?

      base_database = db_config.database
      unless test_base_database?(base_database)
        raise ArgumentError, "Refusing to clean up non-test or unmarked database '#{base_database}'"
      end

      dropped.concat(drop_idle_legacy_test_databases_for(db_config, app_name: resolved_app))
    end

    dropped
  end

  # Lists idle worktree databases for `app_name` whose worktree no longer
  # exists. Main checkout databases (`<app>_development`, `<app>_test`,
  # `<app>_test-w`), active databases, and databases belonging to any workspace
  # in `live_workspaces` are excluded.
  #
  # Defaults to test databases only (`include_development: false`) because
  # agents may rewrite `tmp/WORKSPACE_NAME` in live worktrees, which would
  # otherwise surface their earlier development databases as orphans.
  #
  # @param db_config [ActiveRecord::DatabaseConfigurations::DatabaseConfig]
  # @param app_name [String] sanitized application prefix (e.g. `myapp`)
  # @param live_workspaces [Enumerable<String>] sanitized workspace names still present on disk
  # @param include_development [Boolean] whether to include orphaned `<app>_development_<ws>` databases
  # @return [Array<String>] sorted list of orphaned database names
  def orphaned_databases(db_config:, app_name:, live_workspaces:, include_development: false)
    raise ArgumentError, "app_name must be present" if app_name.blank?

    live = live_workspaces.map { |ws| sanitize_identifier(ws) }.reject(&:empty?).to_set
    with_admin_connection(db_config) do |conn|
      idle_database_names(conn).select do |name|
        orphaned_worktree_database?(
          name,
          app_name: app_name,
          live_workspaces: live,
          include_development: include_development
        )
      end
    end
  end

  # Whether `name` is a worktree-scoped development database (`<app>_development_<ws>`)
  # for `app_name`.
  #
  # @param name [String] Postgres database name
  # @param app_name [String] sanitized application prefix
  # @return [Boolean]
  def development_database?(name, app_name:)
    /\A#{Regexp.escape(app_name)}_development_[a-z0-9_]+\z/.match?(name.to_s)
  end

  # Whether `name` is a worktree-scoped database for `app_name` whose workspace
  # is not in `live_workspaces`. Never matches main checkout databases or
  # sibling apps named `<app>_test`.
  #
  # @param name [String] Postgres database name
  # @param app_name [String] sanitized application prefix
  # @param live_workspaces [Set<String>] sanitized workspace names still present on disk
  # @param include_development [Boolean] whether to match `<app>_development_<ws>` databases
  # @return [Boolean]
  def orphaned_worktree_database?(name, app_name:, live_workspaces:, include_development: false)
    app = Regexp.escape(app_name)
    reserved_envs = RESERVED_ENV_NAMES.map { |env| Regexp.escape(env) }.join("|")

    if (match = /\A#{app}_development_([a-z0-9_]+)\z/.match(name))
      include_development && !live_workspaces.include?(match[1])
    elsif (match = /\A#{app}_test_([a-z0-9_]+)#{Regexp.escape(WORKER_MARKER)}(?:_\d+)?\z/.match(name))
      !live_workspaces.include?(match[1])
    elsif (match = /\A#{app}_test_(?!(?:#{reserved_envs})(?:_|\z))([a-z0-9_]+)\z/.match(name))
      suffix = match[1]
      return false if live_workspaces.include?(suffix)

      base_suffix = suffix.sub(/_\d+\z/, "")
      return false if base_suffix != suffix && live_workspaces.include?(base_suffix)

      true
    else
      false
    end
  end

  # Drops the given database names using `db_config`'s connection settings,
  # skipping any database that became active (`PG::ObjectInUse`).
  #
  # @param names [Array<String>] database names to drop
  # @param db_config [ActiveRecord::DatabaseConfigurations::DatabaseConfig]
  # @return [Array<String>] names actually dropped
  def drop_databases(names, db_config:)
    dropped = []
    with_admin_connection(db_config) do |conn|
      names.each do |name|
        conn.exec("DROP DATABASE IF EXISTS #{conn.quote_ident(name)}")
        dropped << name
      rescue PG::ObjectInUse
        next
      end
    end
    dropped
  end

  # Collects sanitized workspace names for every currently checked-out git
  # worktree (from `tmp/WORKSPACE_NAME`, the worktree folder basename, and
  # the project workspace env var).
  #
  # Replace `MYAPP_WORKSPACE_NAME` with your project's `ORCHESTRATOR_WORKSPACE_ENV`
  # (matching `config/database.yml` and `bin/orchestrator/config`), or pass
  # `workspace_env:` explicitly.
  #
  # @param repo_root [Pathname, String] checkout path
  # @param workspace_env [String] env var holding the current workspace name
  # @return [Set<String>]
  def live_workspaces_for(repo_root: Rails.root, workspace_env: "MYAPP_WORKSPACE_NAME")
    workspaces = Set.new
    if ENV[workspace_env].present?
      workspaces << sanitize_identifier(ENV[workspace_env])
    end

    stdout, status = Open3.capture2("git", "-C", repo_root.to_s, "worktree", "list", "--porcelain")
    raise "git worktree list failed" unless status.success?

    stdout.each_line do |line|
      next unless line.start_with?("worktree ")

      path = line.delete_prefix("worktree ").strip
      next if path.empty?

      name_file = File.join(path, "tmp", "WORKSPACE_NAME")
      if File.file?(name_file)
        persisted = sanitize_identifier(File.read(name_file).strip)
        workspaces << persisted unless persisted.empty?
      end

      folder = sanitize_identifier(File.basename(path))
      workspaces << folder unless folder.empty?
    end

    workspaces
  end

  # Derives the sanitized main repository name matching `config/database.yml`.
  #
  # @param repo_root [Pathname, String] checkout path
  # @return [String]
  def app_name_for(repo_root: Rails.root)
    root = repo_root.to_s
    git_path = File.join(root, ".git")
    name = if File.file?(git_path)
      raw_gitdir = File.read(git_path)[/gitdir:\s*(.+)/, 1].to_s.strip
      gitdir = File.expand_path(raw_gitdir, root)
      main_repo_root = File.expand_path("../../..", gitdir)
      sanitize_identifier(File.basename(main_repo_root))
    else
      sanitize_identifier(File.basename(root))
    end
    name.empty? ? "app" : name
  end

  # Sanitizes a string to a lowercase Postgres identifier fragment, matching
  # `config/database.yml`.
  #
  # @param value [String]
  # @return [String]
  def sanitize_identifier(value)
    value.to_s.gsub(/[^a-z0-9_]/i, "_").downcase
  end

  # @param db_config [ActiveRecord::DatabaseConfigurations::DatabaseConfig]
  # @return [Array<String>]
  def drop_idle_workers_for(db_config)
    base_database = db_config.database
    dropped = []

    with_admin_connection(db_config) do |conn|
      candidates = idle_database_names(conn).select { |name| worker_database?(name, base_database: base_database) }
      candidates.each do |name|
        conn.exec("DROP DATABASE IF EXISTS #{conn.quote_ident(name)}")
        dropped << name
      rescue PG::ObjectInUse
        next
      end
    end

    dropped
  end
  private_class_method :drop_idle_workers_for

  # @param db_config [ActiveRecord::DatabaseConfigurations::DatabaseConfig]
  # @param app_name [String] sanitized application prefix
  # @return [Array<String>]
  def drop_idle_legacy_test_databases_for(db_config, app_name:)
    app = Regexp.escape(app_name)
    match = /\A#{app}_test_([a-z0-9_]+)#{Regexp.escape(WORKER_MARKER)}\z/.match(db_config.database.to_s)
    return [] unless match

    legacy_base = "#{app_name}_test_#{match[1]}"
    legacy_pattern = /\A#{Regexp.escape(legacy_base)}(?:_\d+)?\z/
    dropped = []

    with_admin_connection(db_config) do |conn|
      candidates = idle_database_names(conn).select { |name| legacy_pattern.match?(name) }
      candidates.each do |name|
        conn.exec("DROP DATABASE IF EXISTS #{conn.quote_ident(name)}")
        dropped << name
      rescue PG::ObjectInUse
        next
      end
    end

    dropped
  end
  private_class_method :drop_idle_legacy_test_databases_for

  # @param db_config [ActiveRecord::DatabaseConfigurations::DatabaseConfig]
  # @yieldparam conn [PG::Connection]
  def with_admin_connection(db_config)
    config = db_config.configuration_hash
    params = {
      host: config[:host],
      port: config[:port],
      user: config[:username],
      password: config[:password],
      dbname: "postgres",
      gssencmode: config[:gssencmode]
    }.compact

    conn = PG.connect(params)
    yield conn
  ensure
    conn&.close
  end
  private_class_method :with_admin_connection

  # @param conn [PG::Connection]
  # @return [Array<String>]
  def idle_database_names(conn)
    result = conn.exec(<<~SQL)
      SELECT d.datname
      FROM pg_database d
      WHERE d.datistemplate = false
        AND NOT EXISTS (
          SELECT 1
          FROM pg_stat_activity a
          WHERE a.datname = d.datname
            AND a.pid <> pg_backend_pid()
        )
      ORDER BY d.datname
    SQL
    result.column_values(0)
  end
  private_class_method :idle_database_names
end
