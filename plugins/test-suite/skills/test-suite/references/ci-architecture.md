# CI and sharding

Read required check configuration and active workflows. Map retries, conditional execution, dependencies, matrix limits, shared bottlenecks, queues and artifacts. Validate the expected test inventory against the union and intersections of actual runtime IDs. Check missing files, duplicated jobs, stale weights, generated cases and fallback rules for new files.

For GitHub Actions where the CLI is appropriate, set REPO to owner/repo, RUN_ID and ATTEMPT to the specific observed run and attempt. Use the private OUT and SKILL paths in [measurement](measurement.md).

```sh
gh api --paginate --slurp "repos/$REPO/actions/runs/$RUN_ID/attempts/$ATTEMPT/jobs?per_page=100" > "$OUT/jobs.json"
ruby "$SKILL/scripts/timeline.rb" "$OUT/jobs.json"
```

The script accepts one complete response object or an array of pages per input. It checks pagination, uniqueness and attempt identity. It summarizes all non-skipped jobs including optional and failed ones. Offsets start at first job start. Use run metadata for initial delay, identify required jobs separately and check terminal results. Unaccounted seconds are outside the union of reported step intervals. Job minutes are summed durations before billing adjustments. For other CI providers use equivalent timestamps and explicit gate membership.

For each job model finish as latest predecessor finish plus scheduling delay and revised duration. Replay dependencies, then take the latest required finish. Halving a 600-second job next to a 540-second job saves only 60 seconds. Recompute with combined changes. Check sensitivity to queue limits, new dependencies and transfer costs. Worker seconds are work, not elapsed savings.

The simulator greedily assigns longest files first to the least loaded bin. Its floor is the greater of the largest file and total divided by shard count, assuming whole files, equal serial workers and additive costs. Treat parallel workers inside jobs, contention, per-shard boot and nonlinear browser startup separately. Compare the model against actual finishes before forecasting. Investigate stragglers by comparing the same file across runners. Check the final manifest for exact coverage before adopting it.
