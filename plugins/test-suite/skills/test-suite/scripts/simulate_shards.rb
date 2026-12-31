# Greedy longest-processing-time estimate for equal-speed serial shards.
require "json"

abort "usage: ruby simulate_shards.rb WEIGHTS.json COUNT" unless ARGV.size == 2
data = JSON.parse(File.read(ARGV.first))
weights = data.fetch("files_s", data)
abort "missing file durations" unless weights.is_a?(Hash) && !weights.empty?
if data.key?("cases")
  abort "unmapped or duplicate tests" if data["cases"].any? { |r| !r["file"] } || !data.fetch("duplicate_ids").empty?
end
abort "expected nonnegative file seconds" unless weights.values.all? { |v| v.is_a?(Numeric) && v.finite? && v >= 0 }
count = Integer(ARGV.last)
abort "need 1..#{weights.size} shards" unless (1..weights.size).cover?(count)
bins = Array.new(count) { { seconds: 0.0, files: [] } }
weights.sort_by { |name,t| [-t, name] }.each do |file,t|
  bin = bins.min_by { |b| [b[:seconds], b[:files].size] }
  bin[:seconds] += t
  bin[:files] << file
end
puts JSON.pretty_generate(lower_bound_s: [weights.values.max, weights.values.sum.to_f/count].max,
  estimated_execution_s: bins.map { |bin| bin[:seconds] }.max, shards: bins)
