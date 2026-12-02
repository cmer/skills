#!/usr/bin/env sh
# Managed by the orchestrator-setup skill (layout 2). Do not edit: the skill
# replaces this file wholesale. Reference: references/orchestrators/worktree.md
#
# Catch-all linked git worktree adapter: claims any linked git worktree (.git
# is a file) that no other enabled adapter claims. Covers T3 Code worktrees
# (~/.t3/worktrees/<repo>/t3-*), .claude/worktrees, and `git worktree add`,
# while keeping the main checkout (.git is a directory) on
# ORCHESTRATOR_DEFAULT_PORT and shared databases. Keep `worktree` last in
# ORCHESTRATOR_ADAPTERS.

orchestrator_worktree_detected() {
  for orchestrator_other_id in $ORCHESTRATOR_ADAPTERS; do
    [ "$orchestrator_other_id" = worktree ] && continue
    "orchestrator_${orchestrator_other_id}_detected" && return 1
  done
  [ -f "$ORCHESTRATOR_DIR/../../.git" ]
}
orchestrator_worktree_path() {
  orchestrator_worktree_detected || return 1
  (cd "$ORCHESTRATOR_DIR/../.." && pwd -P)
}
orchestrator_worktree_name() { return 1; }
orchestrator_worktree_port() { return 1; }
orchestrator_worktree_main_checkout() { return 1; }
orchestrator_worktree_in_main_checkout() { return 1; }
orchestrator_worktree_traits() { echo allocate-ports worktree-include; }
