# Context Engineering Guide

> "Separate instruction modules from context isolation. These are two orthogonal concepts."
> — Dex, HumanLayer (AI That Works Ep. 48)

## The Core Problem

Claude Code has a context window. Every token in it has a cost. Poor context engineering means:
- Slow responses (model processes irrelevant tokens on every turn)
- Degraded output (important instructions buried in noise)
- Wasted money (MCP tools loaded but never used)

Good context engineering means the right information arrives at the right time, in the right amount.

---

## The Primitive Hierarchy

```
┌─────────────────────────────────────────────────────────┐
│  Slash Commands (.claude/commands/)                      │
│  User-invoked. Wrap a prompt. Run in parent context.     │
│  Best for: workflows you trigger manually (/commit, /pr) │
├─────────────────────────────────────────────────────────┤
│  Skills (.claude/skills/)                                │
│  Instruction modules loaded on demand by the model.      │
│  Best for: role-specific behavior (security, backend)    │
├─────────────────────────────────────────────────────────┤
│  Subagents (Agent tool)                                  │
│  New context window. Isolated. Returns condensed result. │
│  Best for: context isolation (read 20 files → 500 tokens)│
├─────────────────────────────────────────────────────────┤
│  Coordination Repo                                       │
│  Runs Claude across multiple repos via additionalDirs.   │
│  Best for: multi-repo projects without git submodules    │
└─────────────────────────────────────────────────────────┘
```

---

## When to Use What

### Slash Command
Use when you want to manually trigger a workflow — the model should not decide when to run it.

```yaml
# .claude/commands/standup.md
---
disable_model_invocation: true  # ONLY accessible via /standup
---
```

Good fits: `/commit`, `/standup`, `/deploy`, `/pr-review`

### Skill
Use when you want the model to load role-specific instructions automatically, but only when relevant.

The skill **description** is the trigger. Write it like a routing rule:

```yaml
# .claude/skills/security-audit.md
---
description: Security auditor. Invoke only when explicitly asked to audit for
             security vulnerabilities, check OWASP compliance, or review auth/authz code.
---
```

Good fits: `backend-engineer`, `security-audit`, `architecture-analyst`, `code-reviewer`

### Subagent
Use when the task will expand context significantly and the result can be compressed.

```
Reading 30 files to find all usages of a deprecated API?
  → Subagent reads all 30 files, returns a 200-token list.
  → Parent context stays clean.
```

Good fits: codebase exploration, multi-file search, running tests, parallel research tasks

### Coordination Repo (this pattern)
Use when you work across multiple repos and want shared commands/skills without forking them into each one.

```
~/source/
├── agent-skills-template/   ← run Claude from here
├── backend/                 ← additionalDirectories
├── frontend/
└── shared-lib/
```

Claude has full read/write access to all siblings via `.claude/settings.json`.

---

## Context Budget Rules

| Layer | Cost | Action |
|-------|------|--------|
| CLAUDE.md | Every token, every turn | Keep under 80 lines |
| MCP tools | ~100 tokens each, every turn | Install only tools used daily |
| Skill descriptions | Listed on demand | Can have many; keep descriptions short |
| Subagent descriptions | Shown every turn in Agent tool | Keep brief, no implementation details |

**Anti-patterns:**
- 200-line CLAUDE.md with every project rule imaginable
- 40 MCP servers installed "just in case"
- A skill for every micro-task ("format-this-json", "rename-variable")
- Putting full instructions in subagent descriptions instead of skills

**Good patterns:**
- CLAUDE.md = team norms + project structure (not tutorials)
- MCPs = integrations you use in >50% of sessions
- Skills = substantial role contexts (>1 paragraph of instructions)
- Subagents = isolation, not instruction delivery

---

## Skill Description Tips

The description is what the model reads when deciding whether to invoke the skill. Treat it like a routing rule:

```
✅ "Security auditor. Invoke only when explicitly asked to audit for
    security vulnerabilities or review auth/authz code."

❌ "Security helper"
```

Add a "do not invoke" clause to reduce false positives:
```
"Do not invoke for general coding tasks."
```

Use `disable_model_invocation: true` if you want slash-only access:
```yaml
---
disable_model_invocation: true
---
```

---

## Progressive Context Disclosure

Don't give the model all context upfront. Instead, provide:
1. A lightweight index (keys + summaries)
2. A tool to load full details on demand

This mirrors the `DiscoveryTool` pattern in `agent-orchestrator`:
- Agent receives a list of available skills/files with one-line summaries
- Agent calls `load_context("topic")` only when needed
- Parent context grows only with what was actually required

```
❌ Load 20 files upfront → 50K tokens consumed before first tool call
✅ Give index → model loads 3 relevant files → 3K tokens used
```

---

## Designing Multi-Repo Projects

When you have sibling repos that Claude needs to read/write:

**Step 1**: Create a coordination repo (this template)

**Step 2**: Configure `additionalDirectories` in `.claude/settings.json`:
```json
{
  "additionalDirectories": ["../backend", "../frontend", "../shared-lib"]
}
```

**Step 3**: Run `claude` from the coordination repo root. Claude now has access to all configured directories.

**Step 4**: Put shared commands and skills here. Individual repos keep repo-specific CLAUDE.md files.

---

## References

- [AI That Works Ep. 48 — Claude Agent Skills Deep Dive](https://www.youtube.com/@ai-that-works)
- [Thariq's "Seeing Like an Agent" — Claude Code lessons](https://github.com/ai-that-works/ai-that-works/tree/main/2026-03-10-claude-agent-skills-deep-dive)
- [Claude Code Documentation](https://docs.anthropic.com/claude/docs/claude-code)
