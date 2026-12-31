# Compare matched before/after trials in seconds, one pair per argument.
require "json"

def median(values)
  a = values.sort
  (a[(a.size-1)/2] + a[a.size/2])/2.0
end

abort "usage: ruby compare_runs.rb BEFORE:AFTER [BEFORE:AFTER ...]" if ARGV.empty?
pairs = ARGV.map do |pair|
  values = pair.split(":", -1).map { |s| Float(s) }
  abort "expected two positive seconds" unless values.size == 2 && values.all? { |s| s.finite? && s.positive? }
  values
end
before, after = pairs.transpose
deltas = pairs.map { |a, b| a - b }
center = median(deltas)
puts JSON.pretty_generate(n: pairs.size, before_median_s: median(before), after_median_s: median(after),
  paired_savings_s: deltas, median_savings_s: center, savings_mad_s: median(deltas.map { |x| (x-center).abs }),
  median_paired_reduction_pct: median(pairs.map { |a,b| 100*(a-b)/a }), faster_pairs: deltas.count(&:positive?))
