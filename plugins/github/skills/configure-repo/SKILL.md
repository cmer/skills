---
name: configure-repo
description: Configure a GitHub repository with standard merge, Dependabot, and Actions settings.
argument-hint: "[OWNER/REPOSITORY] [--dry-run]"
disable-model-invocation: true
---

# Configure GitHub Repository

Run the bundled configuration script from the user's current directory. `<skill-dir>` is the absolute path of the folder containing this `SKILL.md`:

```sh
"<skill-dir>/scripts/configure-repo" [--dry-run] [OWNER/REPOSITORY]
```

Requirements:

- Pass any repository and `--dry-run` flag the user gave through unchanged. With no repository, let the script infer the repository from the current checkout.
- Do not add branch protection or rulesets.
- Do not replace the bundled script with direct `gh api` calls.
- If the command fails, report the exact failure and stop. Do not claim partial settings were applied.
- On success, report the configured repository and whether this was a dry run.
