#!/usr/bin/env sh
# Managed by the orchestrator-setup skill (layout 2). Do not edit: the skill
# replaces this file wholesale. Reference: references/orchestrators/worktree.md
#
# Catch-all linked git worktree adapter: claims any linked git worktree
# (git --git-dir != --git-common-dir, falling back to [ -f .git ] if git is
# unavailable) that no other enabled adapter claims. Covers T3 Code worktrees
# (~/.t3/worktrees/<repo>/t3-*), .claude/worktrees, and `git worktree add`,
# while keeping the main checkout (including --separate-git-dir checkouts) on
# ORCHESTRATOR_DEFAULT_PORT and shared databases. Keep `worktree` last in
# ORCHESTRATOR_ADAPTERS.

orchestrator_worktree_detected() {
  for orchestrator_other_id in $ORCHESTRATOR_ADAPTERS; do
    [ "$orchestrator_other_id" = worktree ] && continue
    "orchestrator_${orchestrator_other_id}_detected" && return 1
  done
  checkout_root="$ORCHESTRATOR_DIR/../.."
  if command -v git >/dev/null 2>&1; then
    git_dir="$(git -C "$checkout_root" rev-parse --git-dir 2>/dev/null)" || return 1
    common_dir="$(git -C "$checkout_root" rev-parse --git-common-dir 2>/dev/null)" || return 1
    case "$git_dir" in /*) ;; *) git_dir="$checkout_root/$git_dir" ;; esac
    case "$common_dir" in /*) ;; *) common_dir="$checkout_root/$common_dir" ;; esac
    git_dir="$(cd "$git_dir" 2>/dev/null && pwd -P)" || return 1
    common_dir="$(cd "$common_dir" 2>/dev/null && pwd -P)" || return 1
    [ "$git_dir" != "$common_dir" ]
  else
    [ -f "$checkout_root/.git" ]
  fi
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
