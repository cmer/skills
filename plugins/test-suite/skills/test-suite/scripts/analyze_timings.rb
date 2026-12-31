# Analyze one execution, optionally split across multiple disjoint shards.
require "json"

def seconds(value)
  n = Float(value)
  raise "invalid duration" unless n.finite? && n >= 0
  n
end

def parse_report(path)
  body = File.read(path)
  if body.lstrip.start_with?("{")
    report = JSON.parse(body)
    rows = report.fetch("examples").map do |e|
      { id: e.fetch("id"), file: e.fetch("file_path"), seconds: seconds(e.fetch("run_time")),
        status: e.fetch("status"), name: e.fetch("full_description") }
    end
    expected = report.fetch("summary").fetch("example_count")
  else
    clean = body.gsub(/\e\[[0-9;]*m/, "")
    counts = clean.scan(/^(\d+) runs?, \d+ assertions?,/)
    raise "#{path}: expected one Minitest summary" unless counts.one?
    expected = counts.first.first.to_i
    rows = clean.scan(/^([^\s#]+#test[^\r\n]*?) = ([\d.]+) s = ([.SEF])\s*$/).map do |id, t, mark|
      { id: id, seconds: seconds(t), status: { "." => "passed", "S" => "skipped",
        "E" => "error", "F" => "failed" }.fetch(mark) }
    end
  end
  raise "#{path}: parsed #{rows.size} of #{expected}, check formatter/interleaving" unless rows.size == expected && expected > 0
  rows
end

abort "usage: ruby analyze_timings.rb REPORT [SHARD ...]" if ARGV.empty?
rows = ARGV.flat_map { |path| parse_report(path) }
times = rows.map { |r| r[:seconds] }.sort
n = rows.size
duplicates = rows.group_by { |r| r[:id] }.select { |_, group| group.size > 1 }.keys
files = rows.select { |r| r[:file] }.group_by { |r| r[:file] }.transform_values { |group| group.sum { |r| r[:seconds] } }
puts JSON.pretty_generate(count: n, statuses: rows.map { |r| r[:status] }.tally,
  total_case_s: times.sum, median_case_s: (times[(n-1)/2] + times[n/2])/2.0,
  zero_count: times.count(0), duplicate_ids: duplicates, files_s: files.sort_by { |_, t| -t }.to_h,
  cases: rows.sort_by { |r| -r[:seconds] })
