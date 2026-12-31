# Skills

Public, open-source agent skills maintained by Carl Mercier. They work in Claude Code, Codex, Antigravity and other agents that read `SKILL.md`.

Contact: [foss@carlmercier.com](mailto:foss@carlmercier.com)

## Installation

The plugins are `design-system`, `orchestrator-setup`, `github` and `test-suite`.

### Claude Code

```
/plugin marketplace add cmer/skills
/plugin install <plugin>@cmer-skills
```

### Codex

```sh
codex plugin marketplace add cmer/skills
codex plugin add <plugin>@cmer-skills
```

### Antigravity

```sh
# One plugin
agy plugin install https://github.com/cmer/skills/tree/main/plugins/<plugin>

# All of them
agy plugin install https://github.com/cmer/skills
```

### Other agents

```sh
npx skills add cmer/skills
```

## Skills

- [**Design System**](#design-system) — Scaffold a shadcn-backed React + Tailwind v4 design-system reference page and agent guardrails.
- [**Orchestrator Setup**](#orchestrator-setup) — Configure Rails projects for agent orchestrators with isolated worktrees, databases, ports, and lifecycle hooks.
- [**GitHub Repository Configuration**](#github-repository-configuration) — Apply standard merge, Dependabot, and Actions settings to a repository.
- [**Test Suite**](#test-suite) — Audit and optimize Rails, RSpec and Minitest suites.

### Design System

`design-system`

Scaffolds a shadcn-backed design system into a React + Tailwind v4 codebase: initializes or reuses shadcn, optionally applies a shadcn preset, installs a baseline set of official shadcn components, adds a live reference page at `/admin/design-system`, and writes managed instructions in `AGENTS.md` (and `CLAUDE.md`, if the project has one) so future agents use shadcn as the source of truth.

### Orchestrator Setup

`orchestrator-setup`

Configures a Rails project for agent orchestrators including Conductor, Paseo, Superset, super.engineering, Orca, T3 Code, and others. It detects existing workspace conventions, creates or updates orchestrator config files, installs `bin/orchestrator/` lifecycle scripts, handles database isolation, manages dev-server ports, copies `.worktreeinclude` files for tools that don't, and documents the resulting setup for future agents.

Orchestrator support is one adapter file per tool, installed verbatim; project settings live in `bin/orchestrator/config`. Orchestrators can be added or removed at any time, and older hand-adapted scripts can be upgraded. A bundled check (`scripts/orchestrator-check`) simulates every orchestrator in a sandbox before and after each change, to prove the others still behave the same.

### GitHub Repository Configuration

`github`

Configures a GitHub repository for squash-only merging, automatic merged-branch deletion, Dependabot alerts and security updates, and read-only default GitHub Actions token permissions. It intentionally leaves branch protection and rulesets unchanged.

It only runs when you ask for it: `/github:configure-repo` in Claude Code, `/configure-repo` in Antigravity, or pick `configure-repo` from `/skills` in Codex. Add `--dry-run` to see the changes without applying them.

### Test Suite

`test-suite`

Find slow tests, repeated setup, weak assertions and CI bottlenecks. Run the command without arguments for guided choices. Audit mode leaves project files unchanged. Optimize mode makes changes and verifies the results.

```
/plugin install test-suite@cmer-skills
/test-suite:test-suite
/test-suite:test-suite audit
/test-suite:test-suite optimize 50%
```

The [skill directory](plugins/test-suite/skills/test-suite) also works as a standalone project skill. Copy it into `.claude/skills/` or `.agents/skills/`. The bundled analysis scripts use Ruby's standard library.

## License

MIT

## Attribution

This project was forked and adapted from [buildermethods/bm-skills](https://github.com/buildermethods/bm-skills).
