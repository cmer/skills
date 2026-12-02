# frozen_string_literal: true

namespace :db do
  namespace :test do
    desc "Drop idle leftover parallel test worker databases for this worktree"
    task cleanup_workers: :environment do
      unless Rails.env.local?
        abort "Refusing to run db:test:cleanup_workers in #{Rails.env} environment (development/test only)."
      end

      if ENV["DATABASE_URL"].present?
        abort "Refusing to run db:test:cleanup_workers while DATABASE_URL is set."
      end

      dropped = ParallelTestDatabases.cleanup_leftovers(env_name: "test")
      if dropped.empty?
        puts "No leftover parallel test databases found."
      else
        dropped.each { |name| puts "Dropped database '#{name}'" }
      end
    end

    desc "Drop idle legacy (pre--w) test databases for this worktree"
    task cleanup_legacy: :environment do
      unless Rails.env.local?
        abort "Refusing to run db:test:cleanup_legacy in #{Rails.env} environment (development/test only)."
      end

      if ENV["DATABASE_URL"].present?
        abort "Refusing to run db:test:cleanup_legacy while DATABASE_URL is set."
      end

      dropped = ParallelTestDatabases.cleanup_legacy_test_databases(env_name: "test")
      if dropped.empty?
        puts "No legacy test databases found."
      else
        dropped.each { |name| puts "Dropped database '#{name}'" }
      end
    end
  end
end
