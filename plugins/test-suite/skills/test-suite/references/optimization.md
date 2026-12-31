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

## Clock and sleeper check

1. Search tests, shared helpers and the code under test for injected sleepers, stubbed sleep, frozen time, retry delays, Retry-After, polling and deadline loops. Include successful tests. A runtime close to the sum of configured delays is a clue.
2. Trace the actual branch. A fixed-attempt retry may only record a delay. A rate limiter may repeatedly recompute remaining time from a deadline. If sleep returns immediately while the deadline uses real time, the loop can spin until the full delay expires. A frozen clock can hang it indefinitely. Check wall and monotonic clocks separately.
3. Confirm with a bounded probe. Count sleeps, clock reads and attempts. Fail early on unexpected extra calls or repeated positive waits with no progress. Cap recorded samples. Compare elapsed time and CPU against a matched control. Avoid running a suspected infinite loop unbounded.
4. In optimize mode, reuse a per-test fake clock whose sleeper records each delay and advances the exact time source read by the loop, in the same units. Preserve cancellation, jitter, caps and retry limits. Keep real scheduling where concurrency itself is under test.
5. Assert the attempts, delay sequence, virtual elapsed time and final outcome. For deterministic exponential backoff of 1, 2, 4 and 8 seconds, expect four waits and 15 virtual seconds. For jitter, control the random source or assert allowed bounds. Exercise the deadline branch explicitly. Verify a non-advancing fake trips the call guard promptly. Prefer this deterministic regression check over a tight wall-time assertion.
