# Coverage tradeoffs

Look for expensive checks whose next repetition adds little protection. Include opportunities to run fewer cases, move some checks to a cheaper layer, or run them less often. Keep the current policy as an option. Recommend keeping it when the evidence favors it.

## Find the marginal value

1. Inventory actual combinations across viewports, browsers, locales, roles, flags, data variants and operating systems. Expand shared examples, loops inside one test and CI matrices. Count what executes, including retries. Find expensive cross-products and repeated full journeys that differ in one dimension.
2. Map each candidate to a distinct failure it can catch. Check supported configurations, usage where available, change frequency, incident history, unique failures and other checks that would detect the defect. Few historical failures alone do not establish low risk. Flag sparse evidence. Preserve mandatory checks and give rare, high-impact failures like data loss, access violations and incorrect payments extra weight.
3. Compare a representative subset, narrower checks at the right layer, a full matrix triggered by relevant changes or on a schedule, and outright retirement where justified. Explain which defects would escape, which would surface later, who could be affected and how quickly the team could recover. For selective runs consider shared dependencies and unknown changes. Fall back to a full run when selection is uncertain.
4. Estimate marginal time from measured iterations or a bounded trial. Subtract fixed setup only if it disappears. Recompute shard finishes and the last required check. Show elapsed time and runner minutes separately. Account for added jobs, fallback runs, reruns and scheduled work at realistic frequencies. Label assumptions and uncertainty. Avoid double-counting savings already credited to other fixes.

## Example — responsive layouts

Suppose one serial browser job spends 60 seconds on setup and 12 seconds at each of 30 widths. Another required job takes 300 seconds. Keeping six widths cuts the browser job from 420 to 132 seconds. The suite saves 120 seconds per run and compute drops by 4.8 runner minutes. Removing 80% of widths only reduces elapsed time by about 29%. These figures are illustrative.

Choose widths from actual layout transitions, supported extremes, production usage and past regressions. Test both sides of risky breakpoints and consider text expansion, zoom and touch input. Six is illustrative, never a quota. Keep focused layout checks across more widths if they are cheap. A sparse sample may miss clipping between breakpoints. If that risk is acceptable, recommend representative widths on ordinary changes and broader runs on shared layout changes. Compare a temporary full run alongside the subset to identify unique misses before retiring checks.

## Present the decision

Give the strongest material options alongside the current policy. For each, name exactly what runs and when, the expected elapsed and compute savings, the newly exposed failure and affected users, mitigating coverage, evidence quality and maintenance cost. Recommend one option with a reason and a rollback trigger such as a confirmed missed regression. Report the remaining gap to the requested target separately for equivalent verification and reduced coverage.

When a decision is needed, present the evidence first. Offer the recommendation, unchanged coverage and a meaningful alternative using the harness question tool if available. Ask only about concrete changes within the requested scope. A speed target or Optimize mode alone does not grant permission to reduce or defer coverage. Continue independent improvements while waiting. After approval, verify actual selection, retained fault detection and elapsed savings. Record accepted risk explicitly.
