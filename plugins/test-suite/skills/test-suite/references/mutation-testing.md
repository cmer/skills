# Checking fault detection

For each distinct obligation affected by consolidation, describe the defect, trigger, observed outcome and surviving test. Prioritize historical regressions and high-impact boundaries. Assertion totals and line coverage are supporting evidence only.

When permitted, use an isolated disposable copy with a dedicated test environment. Start from passing baseline and candidate cases. Introduce one plausible defect in the relevant production behavior, such as dropping a write or ignoring a callback. Run both selections against the same fault. Verify the intended assertion fails for each and the fault was reached. A syntax error, unrelated exception or setup crash proves nothing. Restore the temporary change and confirm both pass.

A surviving mutation may reflect an equivalent change, unreachable branch, missing assertion or lost coverage. Diagnose which applies. If only the old suite catches it, retain or strengthen the replacement. If neither catches it, report a gap. Preserve separate tests when failures at different boundaries require different evidence. If mutation is unavailable, label the proof incomplete and avoid claiming safe removal. Never mutate the user's working files for this experiment.
