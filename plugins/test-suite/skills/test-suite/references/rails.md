# Rails, RSpec and Minitest

Inspect Gemfile.lock, Ruby version, CI invocation and binstubs before selecting commands. Use project equivalents for engines, monorepos, alternative runners and non-Rails Ruby. Verify flags with the installed runner. Replace sample paths with real focused files. Use a private OUT directory from [measurement](measurement.md). Preserve exit status and check what actually ran.

## RSpec

Read .rspec, spec_helper, rails_helper, required support files, metadata filters, custom formatters and CI tags. Inspect randomization, pending examples, shared examples, auto-included contexts and focus filters. Respect project binstubs. Typical focused probes:

```sh
bundle exec rspec spec/models/example_spec.rb --seed 1234 --profile 20
bundle exec rspec spec/models/example_spec.rb --seed 1234 --format json --out "$OUT/spec.json"
ruby "$SKILL/scripts/analyze_timings.rb" "$OUT/spec.json" > "$OUT/spec-analysis.json"
```

Use one output path per process. Compare example time with reported load time and command elapsed. Suite/context hooks and boot may be outside example timings. Inspect nested before/around hooks, eager let!, subject evaluation, repeated factories, heavy support requires and database cleaning. Count actual calls before converting eager setup to lazy setup. Preserve side effects and evaluation order. Shared examples can expand into many distinct contracts. Verify generated IDs and call sites before treating them as duplicates. IDs can shift after editing example order.

For an order failure reproduce the original selection and seed. When supported, use a bounded `bundle exec rspec <paths> --seed 1234 --bisect` on that selection. Confirm the minimal pair in both orders. Check whether parallel tooling splits by process and changes ordering. Avoid moving mutable records into before(:context) without isolation and cleanup evidence.

## Minitest

Inspect test_helper, base classes, plugins, fixture loading, parallelization thresholds and separate system commands. Prefer the Rails binstub when present. For plain Ruby use the project's Rake task or a focused command such as `ruby -Itest test/example_test.rb -v --seed 1234`.

```sh
bin/rails test test/models/example_test.rb -v --seed 1234 > "$OUT/mini.log" 2>&1
ruby "$SKILL/scripts/analyze_timings.rb" "$OUT/mini.log" > "$OUT/mini-analysis.json"
```

Where the installed Rails plugin supports it, use `bin/rails test test/models/example_test.rb --profile 20` for triage. Check the summary count and seed. A small selected group may run serially or the runner may decide using a larger discovery count. Verify actual worker use. For order failures replay the failing seed with its original files, then reduce the selection and check ordering again.

Verbose reports round short tests and can interleave. Use a reporter recording runtime ID, source location, elapsed monotonic seconds, result and worker per case when precision matters. Prefer existing reporters. Validate source locations for generated methods, inherited tests and helper-defined cases. For file weights, one known file per log is usable after confirming no extra cases were discovered. Never infer file paths from class names alone.

## Both runners

- Measure boot, eager loading, database preparation and assets separately. Avoid production data. Respect worker caps. Check database isolation and shared files, ports, cache keys, queues, time, locale and environment across workers.
- Sample ActiveSupport::Notifications events such as sql.active_record. Aggregate counts and durations without bind values. Distinguish cached queries, schema work and transaction overhead. Compare instrumented and uninstrumented trials. With forked workers collect results per worker.
- Check actual fixture and factory usage, callback trees, password hashing, mail delivery, job drains, storage, rendering and image processing. If test-prof is already available, verify installed adapter and profiler support before using tools such as FPROF or EVENT_PROF. Keep profiling optional.
- Measure browser launch, reset, login, navigation and condition waits. A negated positive Capybara query can consume a timeout. Prefer assert_no_selector or RSpec's have_no_selector matcher when appropriate. Preserve real interactions for JS, session, accessibility and browser-specific behavior. Confirm a negative assertion runs after the relevant event.
