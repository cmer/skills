# Measurement and Ruby tools

Set SKILL to the absolute directory containing this SKILL.md (the parent of references). Run the scripts with Ruby 2.7+ and its standard libraries. No app boot, Python, or extra gems are needed for analysis. Use `OUT=$(mktemp -d)` outside the checkout. Keep artifacts local and protect descriptions and logs as project data.

## Sampling

Prefer existing comparable runs. Start with about five for triage, expand to 10–20 or more when available. Match trigger, workflow, runner, workers, selection, data, dependencies and cache state. Record timestamps, revision, IDs, counts, failures and skips. Separate cold/warm, canceled, failed and retry cohorts. Track reruns through green separately. Successful first attempts alone understate flaky feedback. Report n, median, range, outliers and p90 only with enough observations. A range is descriptive and can be dominated by a single outlier.

Compare a known faster window. Inspect changes to case count, per-case distribution, helpers, dependency versions, runner capacity and workflow. Distinguish coincidence from confirmation. If comparable commits are unavailable, bracket the regression and state uncertainty.

## Commands

- `ruby "$SKILL/scripts/timeline.rb" "$OUT/jobs.json"` returns a JSON array of attempt summaries. See [CI](ci-architecture.md) for input and interpretation.
- `ruby "$SKILL/scripts/analyze_timings.rb" REPORT [SHARD ...]` accepts RSpec JSON or standard unprefixed Minitest verbose logs. Supply one logical execution with separate files per shard. Compare counts and statuses with runner summaries. Review duplicate IDs before merging data. Repeated runs belong in separate analyses. Zero durations can reflect rounding. Totals include failed and skipped cases. Analyze clean and failed runs separately. No report establishes process success on its own.
- `ruby "$SKILL/scripts/compare_runs.rb" 105:92 102:91 104:93` takes positive before:after seconds for matched pairs on one clock. Positive deltas mean faster. Report median paired savings, direction consistency and median absolute deviation (MAD) of differences. A zero MAD or tiny sample does not establish certainty. Never manufacture pairs from unrelated historical runs.
- `ruby "$SKILL/scripts/simulate_shards.rb" WEIGHTS.json 4` accepts an analysis with complete file mappings or a JSON object mapping file paths to measured seconds. Check inventory and freshness first. See [CI](ci-architecture.md) for assumptions.

For each experiment alternate baseline and candidate order, match seeds within pairs, then vary seeds. Keep cold starts comparable and retain slow trials. Evaluate consistency, magnitude, practical effect and uncertainty. Expand samples if the decision is sensitive to variability and project limits permit it.
