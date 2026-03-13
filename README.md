# wtfClaude

A personal Claude Code configuration template — global behavior rules, permissions, skills, and agents, all in one place.

[中文版](README.zh.md)

---

## Overview

Claude Code reads configuration from two locations:

- `~/.claude/` — global config, applies to every project
- `<project>/.claude/` + `<project>/CLAUDE.md` — project-level config, overrides global

`wtfClaude` is a maintained source for the global layer. Run `install.sh` once and every Claude Code session inherits these rules automatically.

---

## Repository Structure

```
wtfClaude/
├── CLAUDE.md                        # Global behavior rules (entry point)
├── install.sh                       # Setup script (macOS/Linux)
├── install.ps1                      # Setup script (Windows)
├── .gitignore
├── README.md
├── README.zh.md
└── .claude/
    ├── settings.json                # Tool permissions (no secrets)
    ├── rules/
    │   ├── core.md                  # Language, code style, tool usage
    │   ├── config.md                # File structure, naming, dependencies
    │   └── release.md               # Release flow, versioning, forbidden ops
    ├── commands/
    │   ├── runtime-diagnosis.md     # /runtime-diagnosis — collect logs & status
    │   ├── incident-triage.md       # /incident-triage — triage production issues
    │   ├── config-migration.md      # /config-migration — safe config changes
    │   ├── release-check.md         # /release-check — pre-release checklist
    │   └── handoff.md               # /handoff — generate session handoff doc
    ├── skills/
    │   ├── runtime-diagnosis/       # Auto-invoked: runtime diagnosis context
    │   ├── incident-triage/         # Auto-invoked: incident triage context
    │   ├── config-migration/        # Auto-invoked: config migration context
    │   ├── release-check/           # Auto-invoked: release check context
    │   └── handoff/                 # Auto-invoked: handoff reminder
    └── agents/
        ├── reviewer.md              # Subagent: code review
        └── explorer.md              # Subagent: codebase exploration
```

### Layer breakdown

| Layer | File | Purpose |
|-------|------|---------|
| Entry point | `CLAUDE.md` | Top-level rules Claude reads first |
| Permissions | `.claude/settings.json` | Whitelist/blacklist shell commands |
| Rules | `.claude/rules/*.md` | Detailed behavior rules by topic |
| Commands | `.claude/commands/*.md` | User-invoked slash commands (`/xxx`) |
| Skills | `.claude/skills/*/SKILL.md` | Auto-invoked by Claude based on context |
| Agents | `.claude/agents/*.md` | Specialized subagents for specific tasks |

---

## Install

macOS / Linux:
```bash
git clone https://github.com/YOUR_USERNAME/wtfClaude
cd wtfClaude
bash install.sh
```

Windows (PowerShell):
```powershell
git clone https://github.com/YOUR_USERNAME/wtfClaude
cd wtfClaude
.\install.ps1
```

The script will:
1. Create or merge `~/.claude/CLAUDE.md`
2. Merge `permissions` into `~/.claude/settings.json` (preserves your existing `env` keys)
3. Optionally copy `rules/`, `skills/`, `agents/`, `commands/` to `~/.claude/`

> Requires `node` or `python3` for settings.json merging. If neither is available, merge manually.

### Update

```bash
git pull
bash install.sh   # or .\install.ps1 on Windows
```

---

## Usage

### Slash commands

After installing, use these commands directly in any Claude Code session:

| Command | What it does |
|---------|-------------|
| `/runtime-diagnosis` | Collects process status, logs, and dependency health, outputs a diagnosis report |
| `/incident-triage` | Triages a production incident — recent deploys, logs, resource usage, probable causes |
| `/config-migration` | Backs up config, applies changes, validates, rolls back on failure |
| `/release-check` | Pre-release checklist — git status, version bump, changelog, lock file sync |
| `/handoff` | Generates a `HANDOFF.md` with current progress, tried approaches, dead ends, and next steps — lets the next Claude session pick up exactly where you left off |

### Recommended third-party skill

```bash
npx skills add tw93/claude-health
```

Audits your Claude Code configuration health across all layers (CLAUDE.md, rules, skills, hooks, MCP). Run periodically or when collaboration feels off. Invoked automatically via `/health`.

### Agents

Agents are invoked by Claude automatically when the task matches, or you can reference them explicitly:

- **reviewer** — ask Claude to "review this file" and it will apply the reviewer agent's criteria (correctness, security, simplicity, consistency)
- **explorer** — ask Claude to "explore this codebase" and it will produce a structured report of the project structure, entry points, and key files

---

## Per-project Customization

Each project can have its own `CLAUDE.md` to override or extend global rules. Claude loads both global and project-level config and merges them. When rules conflict, project-level generally takes precedence, but Claude may attempt to satisfy both — keep conflicting rules explicit and unambiguous.

```markdown
# Project-specific rules
- Package manager: pnpm only
- Never modify files under src/generated/
- Always run `pnpm lint` before committing
```

You can also add project-specific commands:

```
my-project/
└── .claude/
    └── commands/
        └── db-migrate.md    # /db-migrate — project-specific command
```

---

## Adding or Modifying Content

### Add a new rule

Edit the relevant file in `.claude/rules/`, or create a new one, then re-run `install.sh`.

### Add a new command

Create `.claude/commands/my-command.md` with frontmatter:

```markdown
---
description: What this command does
allowed-tools: [Read, Bash]
---

# My Command

Instructions for Claude when this command is invoked...
```

### Add a new skill

Create `.claude/skills/my-skill/SKILL.md` with frontmatter:

```markdown
---
name: my-skill
description: When Claude should auto-invoke this skill...
version: 1.0.0
---
```

### Add a new agent

Create `.claude/agents/my-agent.md` with frontmatter:

```markdown
---
name: my-agent
description: When to invoke this agent...
tools: Read, Glob, Grep
model: sonnet
color: blue
---
```

### Modify permissions

Edit `.claude/settings.json`. Note: `Bash(git *)` (with space) requires arguments, `Bash(git*)` (no space) matches any string starting with `git`.

---

## Secrets & Environment Variables

API tokens and secrets are **not** stored in this repo. Keep them in `~/.claude/settings.json` under `env`:

```json
{
  "env": {
    "ANTHROPIC_AUTH_TOKEN": "your-token-here",
    "ANTHROPIC_BASE_URL": "https://..."
  },
  "permissions": { ... }
}
```

`install.sh` never touches the `env` key — your secrets are safe during updates.

---

## Notes

- Rules in `CLAUDE.md` and `.claude/rules/` are instructions to Claude, not enforced programmatically. Claude may occasionally not follow them perfectly.
- `settings.json` permissions are enforced by Claude Code — denied commands will be blocked regardless of what Claude wants to do.
- Project-level `CLAUDE.md` and global `~/.claude/CLAUDE.md` are both loaded and merged. When rules conflict, project-level generally takes precedence, but Claude may attempt to satisfy both. Keep conflicting rules explicit and unambiguous.
- Commands, skills, and agents installed to `~/.claude/` are available globally. If you only want one in a specific project, put it in that project's `.claude/` instead.
- After editing files in `wtfClaude`, re-run `install.sh` to sync changes to `~/.claude/`.
