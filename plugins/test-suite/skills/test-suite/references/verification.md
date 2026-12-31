# Verification by risk

- For isolated setup changes, run affected tests with representative controls and matched timing trials. Check state before and after, including callbacks and job side effects.
- For moving, merging or removing cases, map old IDs and obligations to surviving checks. Follow [fault injection](mutation-testing.md). Confirm diagnostic messages remain actionable when multiple checks share a scenario.
- For shared setup or parallelism, test multiple seeds and relevant concurrency within project limits. Compare alone versus mixed order. Look for cross-worker state, file collisions, hidden reliance on prior tests and resource leaks.
- For workflow changes, compare actual discovery, job membership, shard union, retry policy, artifacts, cold starts and required checks. Validate the final combination under equivalent CI when authorized. A local result leaves CI unconfirmed.

Compare inventories, pending/skipped cases, assertions where available, failures and first-attempt reliability. Explain every unexpected difference and investigate zero-case successes. Preserve original failure artifacts. Reject gains caused by missing work, hidden errors or leaked state. A few green trials cannot rule out rare flakes.

Use targeted probes while iterating. Follow repo rules for full runs. If comparable validation is unavailable, report the uncertainty and exact outstanding check. Record attempted changes, reversals and evidence. Track both absolute time and per-case costs so suite growth and slower individual cases can be distinguished.
