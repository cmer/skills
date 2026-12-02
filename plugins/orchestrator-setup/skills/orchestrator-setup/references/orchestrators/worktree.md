# Linked git worktrees (catch-all)

The `worktree` adapter isolates **any linked git worktree** that no other enabled orchestrator claims:

- **T3 Code** worktrees (`~/.t3/worktrees/<repo>/t3-*`) when you want the main checkout to stay on `ORCHESTRATOR_DEFAULT_PORT` (3000) even from a T3 Code terminal or agent shell
- **Claude Code** agent worktrees under `.claude/worktrees/`
- Worktrees created by hand with `git worktree add`

Git writes `.git` as a **file** in a linked worktree and as a **directory** in the main checkout. Using the checkout itself as the signal means every linked worktree gets its own 10-port block and databases while the main checkout keeps `ORCHESTRATOR_DEFAULT_PORT` (3000) and the shared databases.

## Adapter

`bin/orchestrator/adapters/worktree.sh` (managed). Traits: `allocate-ports`, `worktree-include`. Enable it by listing `worktree` **last** in `ORCHESTRATOR_ADAPTERS` in `bin/orchestrator/config`.

## Environment variables

None. Detection checks that no other enabled adapter is active and that the checkout is a linked git worktree (`git rev-parse --git-dir` and `git rev-parse --git-common-dir` resolve to different directories, falling back to `[ -f "$ORCHESTRATOR_DIR/../../.git" ]` only when `git` is unavailable). This avoids misclassifying a main checkout created with `--separate-git-dir`.

## Config file

None of its own. When using `worktree` for **T3 Code**, add `t3.json` at the repository root (see `references/orchestrators/t3code.md`) so T3 Code runs `bin/orchestrator/setup` on worktree creation, `bin/dev` as the dev server action, and `bin/orchestrator/teardown` when a thread settles.

## `worktree` vs `t3code`

Both adapters support T3 Code worktrees; choose based on how you want the main checkout to behave:

- **`worktree` + `t3.json`**: main checkout always stays on `ORCHESTRATOR_DEFAULT_PORT` (3000), even from a T3 Code terminal or local-mode thread; also covers `.claude/worktrees` and `git worktree add`.
- **`t3code` + `t3.json`**: allocates a 10-port block in the main checkout too when running inside a T3 Code terminal or agent shell.

## Port strategy

**Project allocates a 10-port block** via `bin/orchestrator/port`, keyed by the checkout's canonical path (`pwd -P`). No `.superset/ports.json` labels file is written.

## `.worktreeinclude`

The adapter carries the `worktree-include` trait so `bin/orchestrator/setup` copies gitignored files listed in `.worktreeinclude` from the main checkout into new worktrees without overwriting existing files.

## Workspace name resolution

Returns no orchestrator name; `workspace_setup_name` uses `ORCHESTRATOR_WORKSPACE_ENV` if set, then `tmp/WORKSPACE_NAME` if already written, else `basename "$PWD"`. `bin/orchestrator/setup` persists that name to `tmp/WORKSPACE_NAME`.
