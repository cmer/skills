# Skills

This repo is a public, open-source collection of agent skills maintained by Carl Mercier (foss@carlmercier.com). It is packaged as plugins that install in Claude Code, Codex and Antigravity.

## Repo structure

Each plugin is a self-contained area of work or process, holding one or a few related skills used in that area. The list of plugins grows over time as new areas of work are introduced.

```
plugins/
  <plugin-name>/
    plugin.json               portable manifest (Codex, Antigravity)
    .claude-plugin/
      plugin.json             identical copy for Claude Code
    skills/
      <skill-name>/
        SKILL.md
        ...other skill files (steps/, references/, scripts/, templates/, etc.)
```

## Portability

Every skill must work in any agent that reads `SKILL.md`:

- Describe the action, not one agent's tool: "ask the user", not the name of a question tool.
- Don't use agent-specific variables or argument placeholders such as `${CLAUDE_PLUGIN_ROOT}` or `$ARGUMENTS`.
- Keep scripts and references inside the skill folder, so the skill also works when installed without its plugin. Refer to them as `<skill-dir>/...` and say that `<skill-dir>` is the folder containing `SKILL.md`.
- A skill that must only run when the user asks for it needs both `disable-model-invocation: true` in its frontmatter (Claude Code, Antigravity) and `agents/openai.yaml` with `policy.allow_implicit_invocation: false` (Codex).
- When a skill writes agent instructions into a project, it creates `AGENTS.md`. It updates `CLAUDE.md` only if the project already has one.

Don't add a `CLAUDE.md` to this repo. Claude Code would then ignore `AGENTS.md`.

Run `scripts/check` before committing. CI runs it too.

## Naming conventions

Plugin and skill names are not prefixed. The same name must appear in **every** place that references the plugin or skill — they must match exactly.

### Plugins

A plugin's name (e.g. `design-system`) must match in all of these places:

1. The plugin folder name: `plugins/<plugin-name>/`
2. The `name` field in `plugins/<plugin-name>/plugin.json` and its identical copy, `plugins/<plugin-name>/.claude-plugin/plugin.json`
3. The `name` and `source` fields in the marketplace entry in `.claude-plugin/marketplace.json`

`plugin.json` format:

```json
{
  "name": "<plugin-name>",
  "description": "<what the plugin does — one line>",
  "version": "1.0.0",
  "skills": "./skills/"
}
```

### Skills

A skill's name (e.g. `design-system`) must match in both of these places:

1. The skill folder name: `plugins/<plugin-name>/skills/<skill-name>/`
2. The `name` field in the YAML frontmatter of `SKILL.md`

`SKILL.md` frontmatter format:

```yaml
---
name: <skill-name>
description: <what the skill does — one line>
---
```

## Adding a new plugin

1. Create `plugins/<plugin-name>/plugin.json`, an identical `plugins/<plugin-name>/.claude-plugin/plugin.json`, and `plugins/<plugin-name>/skills/` using the format above.
2. Add a matching entry to the `plugins` array in `.claude-plugin/marketplace.json`.
3. Add at least one skill (see below).

## Adding a new skill

1. Create `plugins/<plugin-name>/skills/<skill-name>/SKILL.md` with the frontmatter format above.
2. Add any supporting files (steps, references, scripts, templates) under the skill folder.

## Version bumping

Whenever you edit any file under a `plugins/*/` directory, bump the patch version in both of that plugin's manifests, `plugin.json` and `.claude-plugin/plugin.json` (e.g. `1.0.1` → `1.0.2`) and the `version` in `.claude-plugin/marketplace.json` (the parent marketplace). Bump once per commit cycle — not on every individual file edit, but always bump again after a commit so that the next round of changes gets a new version number.
