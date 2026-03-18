# Claude Agent Skills Template

A production-ready Claude Code coordination repo — shared commands, skills, and multi-repo configuration for AI-assisted development teams.

Based on patterns from [AI That Works Ep. 48](https://github.com/ai-that-works/ai-that-works/tree/main/2026-03-10-claude-agent-skills-deep-dive) and Thariq's ["Seeing Like an Agent"](https://github.com/ai-that-works) lessons from building Claude Code.

---

## What's Included

### Slash Commands (`.claude/commands/`)

| Command | Description |
|---------|-------------|
| `/commit` | Conventional commit workflow — git diff analysis, message generation, stage and commit |
| `/pr-review` | Parallel subagent PR review — security + performance + logic reviewers in parallel |
| `/plan` | Plan-before-code workflow — writes `PLAN.md` before touching files |
| `/debug` | Systematic debug loop — reproduce → hypothesize → isolate → fix → verify |
| `/standup` | Git activity → standup format (slash-only, `disable_model_invocation: true`) |

### Skills (`.claude/skills/`)

| Skill | Trigger |
|-------|---------|
| `code-reviewer` | Invoked when asked to review code, audit a file, or check for bugs |
| `backend-engineer` | Invoked when writing APIs, database logic, or server-side code |
| `architecture-analyst` | Invoked for system design, ADRs, trade-off analysis |
| `security-audit` | Invoked only for explicit security audits, OWASP compliance, auth/authz review |
| `context-engineer` | Invoked when designing Claude Code workflows or choosing between primitives |

---

## Quick Start

### Option A: Use as a coordination repo (recommended for multi-repo projects)

```bash
# Clone into a sibling directory alongside your repos
cd ~/source
git clone https://github.com/hanu-tayal/claude-agent-skills-template

# Configure which repos Claude can access
cd claude-agent-skills-template
./scripts/setup-repos.sh backend frontend shared-lib

# Start Claude — it now has access to all configured repos
claude
```

### Option B: Copy into an existing project

```bash
# Copy just the .claude/ directory into your project
cp -r claude-agent-skills-template/.claude your-project/
cp claude-agent-skills-template/CLAUDE.md your-project/
```

### Option C: Fork and customize

Fork this repo, add your own commands and skills, configure `additionalDirectories` for your repo layout.

---

## Repository Structure

```
claude-agent-skills-template/
├── CLAUDE.md                        # Project context loaded every session
├── .claude/
│   ├── settings.json                # additionalDirectories, permissions
│   ├── commands/                    # Slash commands (user-invoked workflows)
│   │   ├── commit.md
│   │   ├── pr-review.md
│   │   ├── plan.md
│   │   ├── debug.md
│   │   └── standup.md
│   └── skills/                      # Instruction modules (model-invoked)
│       ├── code-reviewer.md
│       ├── backend-engineer.md
│       ├── architecture-analyst.md
│       ├── security-audit.md
│       └── context-engineer.md
├── docs/
│   └── context-engineering-guide.md # Full guide on commands vs skills vs subagents
├── scripts/
│   ├── setup-repos.sh               # Bootstrap multi-repo access
│   └── create-worktree.sh           # Create isolated git worktrees for features
└── LICENSE
```

---

## Core Concepts

### Skills ≠ Subagents

The most important distinction in Claude Code context engineering:

- **Skills** = instruction modules. Load role-specific behavior into the current context window.
- **Subagents** = context isolation. Spawn a new context window for expensive work; return a condensed result.

Don't conflate them. A skill doesn't isolate context. A subagent doesn't deliver instructions.

### The Context Budget

Every token in your context window costs latency and money — every turn:

```
CLAUDE.md         → loaded every turn (keep under 80 lines)
MCP tool schemas  → loaded every turn (install only what you use daily)
Skill descriptions→ listed on demand (can have many; keep descriptions short)
```

### Multi-Repo Access

Run Claude from this coordination repo. All sibling repos configured in `.claude/settings.json` are accessible:

```json
{
  "additionalDirectories": ["../backend", "../frontend", "../shared-lib"]
}
```

Claude reads and writes across all of them without switching directories.

---

## Customization Guide

### Adding a command

Create `.claude/commands/your-command.md`:

```markdown
---
description: What this command does
---

Your prompt here. Use $ARGUMENTS for parameters.
```

Then invoke with `/your-command`.

### Adding a skill

Create `.claude/skills/your-skill.md`:

```markdown
---
name: your-skill
description: Precise trigger description. Invoke when [specific condition].
             Do not invoke for [what to exclude].
---

Your role instructions here.
```

The model reads the description to decide when to load the skill. Be specific.

### Adding repos to the coordination setup

```bash
./scripts/setup-repos.sh new-repo-name
# or
./scripts/setup-repos.sh https://github.com/yourorg/new-repo
```

---

## The Primitive Hierarchy

```
┌─────────────────────────────────────────────────────────┐
│  Slash Commands    User-invoked. Wraps a prompt.         │
│                    Best for: /commit, /standup, /deploy  │
├─────────────────────────────────────────────────────────┤
│  Skills            Model-invoked instruction modules.    │
│                    Best for: role-specific behavior      │
├─────────────────────────────────────────────────────────┤
│  Subagents         New context window. Returns summary.  │
│                    Best for: reading 20+ files cleanly   │
├─────────────────────────────────────────────────────────┤
│  Coordination Repo  Multi-repo access via additionalDirs │
│                    Best for: monorepo-style workflows    │
└─────────────────────────────────────────────────────────┘
```

See [`docs/context-engineering-guide.md`](docs/context-engineering-guide.md) for the full guide.

---

## References

- [AI That Works Ep. 48 — Claude Agent Skills Deep Dive](https://github.com/ai-that-works/ai-that-works/tree/main/2026-03-10-claude-agent-skills-deep-dive)
- [Claude Code Documentation](https://docs.anthropic.com/en/docs/claude-code)
- Related projects in this series: [agent-orchestrator](https://github.com/hanu-tayal/agent-orchestrator), [codex-subagent-engine](https://github.com/hanu-tayal/codex-subagent-engine)

## License

MIT — see [LICENSE](LICENSE)
