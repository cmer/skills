# Choosing interventions

Use evidence to reorder these candidates. Rank by completion time saved, fault detection, reliability, compute cost, confidence and implementation effort.

1. Remove accidental duplicate execution, unused services and redundant builds. Check who consumes coverage and artifacts first.
2. Multiply common setup cost by invocation count. Trace hooks and factories to callers. Measure minimal persisted records against the current graph. Preserve callbacks when the behavior depends on them. Avoid caching mutable objects across cases.
3. Separate repeated expensive scenarios from duplicate checks. If many tests import the same data before distinct assertions, compare a smaller fixture, a lower-level contract test and one full journey with named checks. Evaluate lost diagnostics and early failures masking later assertions.
4. Replace fixed waits with observable readiness conditions. Preserve retry, time and concurrency semantics where tested. Fake external boundaries while retaining integration contracts.
5. Measure boot, schema setup, compilation and restore costs. Test cold cache and invalidation paths. Include artifact upload, download and any new barrier when sharing outputs.
6. Move combinatorial cases to the cheapest layer that detects the same defects. Preserve real browser and end-to-end checks for distinct interaction failures.
7. Rebalance with measured weights, split indivisible outliers, overlap independent jobs and compare additional capacity separately. Price runner classes, queue contention and total work. Respect the project's resource constraints.

For each candidate give a mechanism, evidence, affected frequency, likely critical-path savings range, dependencies, smallest confirming experiment and rejection criterion. Avoid counting a saved setup invocation twice. Separate policy changes such as selective execution, delayed checks, fewer environments or extra retries from equivalent speedups.
