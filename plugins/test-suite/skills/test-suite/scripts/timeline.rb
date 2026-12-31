# Summarize one complete GitHub Actions jobs response per attempt, including paginated input.
require "json"
require "time"

def interval(item)
  first, last = %w[started_at completed_at].map { |key| Time.iso8601(item.fetch(key).to_s) }
  raise "negative duration" if last < first
  [first, last]
end

def timeline(path)
  input = JSON.parse(File.read(path))
  pages = input.is_a?(Array) ? input : [input]
  jobs = pages.flat_map { |page| page.fetch("jobs") }
  raise "empty or incomplete job list" if jobs.empty? || pages.any? { |p| p.fetch("total_count") != jobs.size }
  raise "duplicate jobs" unless jobs.map { |j| j.fetch("id") }.uniq.size == jobs.size
  attempts = jobs.map { |j| [j.fetch("run_id"), j.fetch("run_attempt")] }.uniq
  raise "mixed attempts" unless attempts.one?

  rows = jobs.reject { |j| j["conclusion"] == "skipped" }.map do |job|
    first, last = interval(job)
    steps = Array(job["steps"]).reject { |s| s["conclusion"] == "skipped" }.map do |step|
      [*interval(step), step.fetch("name")]
    end
    cursor = first
    covered = steps.sort_by(&:first).sum do |a, b, _|
      extra = [[b, last].min - [a, cursor].max, 0].max
      cursor = [cursor, b].max
      extra
    end
    { name: job.fetch("name"), result: job.fetch("conclusion"), seconds: last - first,
      unaccounted_s: last - first - covered, start_s: first, end_s: last,
      steps_s: steps.map { |a, b, name| [name, b - a] } }
  end
  raise "all jobs skipped" if rows.empty?
  origin = rows.map { |row| row[:start_s] }.min
  rows.each { |row| row[:start_s] -= origin; row[:end_s] -= origin }
  { file: path, span_s: rows.map { |r| r[:end_s] }.max, job_minutes: rows.sum { |r| r[:seconds] } / 60.0,
    skipped: jobs.size - rows.size, jobs: rows.sort_by { |r| -r[:end_s] } }
end

abort "usage: ruby timeline.rb jobs.json [jobs.json ...]" if ARGV.empty?
puts JSON.pretty_generate(ARGV.map { |path| timeline(path) })
