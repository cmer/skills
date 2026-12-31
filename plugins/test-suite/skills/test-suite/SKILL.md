---
name: test-suite
description: Diagnose slow Rails, Ruby, RSpec and Minitest suites or CI regressions. Find expensive setup, redundant or weak tests and flakes, implement requested speedups and verify fault detection. Use for performance or suite-quality work.
---

# Test suite

## Choose how to run

In Claude Code, treat `/test-suite:test-suite` or the project command `/test-suite` as equivalent to `$test-suite`. Use `AskUserQuestion` for guided choices when available.

When the user invokes `$test-suite` alone, open the guided choices below. Treat a bare skill chip or "Use $test-suite" the same way. Skip the menu for direct commands, a clear natural-language task, implicit skill selection, or a reply to an existing question. Use the surrounding request to preserve any stated constraints.

### Guided choices

Use the harness's native structured question tool. In Codex use `request_user_input_async` when available, or `request_user_input` in Plan mode. In another harness use its equivalent question tool. Ask these three questions together in one interaction. Put the recommended option first, mark it recommended using the tool's conventions, and allow a custom answer. Use short labels with the descriptions below. If structured questions are unavailable, present the same choices together in chat and accept “defaults”.

1. **Mode** — What would you like to do?
   - **Audit** (recommended) — Find bottlenecks and weak tests, then report without changing the project.
   - **Optimize** — Implement improvements and verify speed and coverage.
2. **Scope** — Where should I focus?
   - **Whole suite** (recommended) — Review all active test runners and CI jobs.
   - **Slow tests** — Focus on expensive tests, shared setup and waits.
   - **Test quality** — Focus on duplicate, weak and flaky tests.
3. **Goal** — What runtime goal should I use?
   - **Best practical gains** (recommended) — Rank improvements by measured benefit and risk without a fixed threshold.
   - **50% less time** — Aim to halve elapsed time.
   - **90% less time** — Aim for one tenth of current elapsed time and assess structural changes.

Wait for the answer before starting work. A preselected option or elapsed time is not a response. For an asynchronous tool, leave the questions pending and yield to the user. Apply defaults to omitted fields in a submitted answer. Accept custom paths, targets and instructions. A goal alone never authorizes edits. Respect the current harness mode and project rules.

### Direct commands

Interpret `$test-suite [audit|optimize] [scope] [target]` as natural language. Scope and target can appear in either order. No shell command is required.

- `$test-suite audit` reviews the whole suite.
- `$test-suite optimize 90%` aims to reduce elapsed time by 90%.
- `$test-suite optimize spec/requests 50%` targets that directory.
- `$test-suite optimize ci 3min` targets a three-minute CI clock.
- `$test-suite audit flaky` focuses on intermittent failures.

Default a scope-only or target-only request to audit. Interpret percentages as reductions in elapsed time and durations as maximum elapsed time. Honor explicit runner, file, directory, category, CI or local scope. Use the whole suite and best practical gains when unspecified.

**Audit** gathers evidence and runs bounded experiments outside the checkout, leaving tracked files unchanged. **Optimize** implements and verifies improvements within the requested scope. Respect repository instructions, worker limits, test budgets and existing changes in either mode.

## 1. Discover the suite and set the clock

Read the project's own instructions, locked dependencies, binstubs, active CI commands, test helpers and parallelization settings. Trace what CI actually executes. A dependency or directory alone can be stale. Check for multiple runners, separate system suites, generated cases and custom tasks. Never assume a directory, provider, database, worker count or shard algorithm.

Read [Rails and runner profiling](references/rails.md) for Rails, RSpec or Minitest. Use [measurement and Ruby tools](references/measurement.md) to collect and analyze evidence. Store artifacts in a private temporary directory outside the project. Keep personal data, credentials and raw payloads out of reports.

Choose one primary clock. For CI default to workflow creation through the last required green check. For local speed use the developer command from launch through exit. For a reliability complaint include time lost to retries. Track runner minutes and first actionable failure separately. Use the requested target. If none was given, quantify attainable savings without inventing a threshold.

**Ready when** the baseline states clock, scope, median, range, sample size, conditions and limitations. For a regression, compare a faster window and narrow the onset to the smallest supported interval.

## 2. Explain the delay

Map dependencies and measure the chain that determines completion. Use [CI analysis](references/ci-architecture.md) when jobs overlap. Reconcile scheduling, provision, install, build, database, boot, discovery, execution, teardown and upload. Report unexplained time and investigate if it could change priorities.

Profile three views together. Rank slow cases and files, measure common costs across typical tests, and break work down by operation. Include frequency, total exclusive time, median and tail. Sample fast controls. Separate first use, contention and steady-state cost. Compare runtime IDs across jobs and inspect setup shared by distinct behaviors.

**Check for busy waits even in passing tests.** For retries, rate limits, polling and deadlines, trace fake sleeps to the clock the loop actually reads. Follow [the clock and sleeper check](references/optimization.md#clock-and-sleeper-check) and inspect other callers of the same helper.

For duplicates, reliability, low-value tests or proposed removals, apply [the test value review](references/value.md). Report how many cases were actually reviewed and which expensive tests deserve protection.

**Ready when** the dominant cost has a measured explanation or a clearly labeled hypothesis with the smallest experiment that could disprove it.

## 3. Rank opportunities

Use [optimization choices](references/optimization.md). Estimate elapsed savings by replaying dependencies. For baseline B and requested reduction r, budget B × (1 − r). Zero the targeted work to find the remaining floor. If it exceeds the budget, name the other changes needed. Evaluate combinations and overlapping savings. Include small improvements that add up.

**Look for worthwhile compromises in both modes.** Follow [coverage tradeoffs](references/tradeoffs.md) to identify costly combinations and repeated checks with little additional fault detection. Estimate what running fewer tests would save and what could slip through. Obtain explicit user agreement before reducing or deferring coverage unless the specific change is already authorized.

**Audit mode** goes to the report here. **Optimize mode** continues with the best supported opportunity.

## 4. Implement and verify

Change one mechanism at a time. Follow [verification](references/verification.md) and use [fault injection](references/mutation-testing.md) for changed coverage. Keep evidence for ineffective experiments and undo only your own unsuccessful edits. Recompute the critical path after every meaningful improvement.

Stop when the goal is verified, further scope needs a user decision, or no supported combination offers worthwhile gains within constraints. If blocked, distinguish missing evidence from a demonstrated limit. Do not quietly trade verification for speed.

## 5. Report

Lead with the primary clock, baseline, measured result or forecast, target and remaining gap. Give ranked changes with evidence links, cause, elapsed savings, runner minutes, confidence, risk, effort and status. Label measured, estimated and unknown values. Include local versus CI scope, tests retained or changed, failed experiments, exact reproduction commands and remaining decisions.

Include a separate **Coverage tradeoffs** section when a material opportunity exists. Compare today's coverage with specific alternatives, quantify savings and downsides, and recommend one. Keep these forecasts separate from verified improvements at equivalent coverage.

For ambitious goals give three scenarios when supported by evidence — low-risk work, structural changes and the best credible result at equivalent verification. Explain assumptions and uncertainty. Recommend one guard using existing timing history, such as a sustained increase beyond normal variation with a specific investigation step.
