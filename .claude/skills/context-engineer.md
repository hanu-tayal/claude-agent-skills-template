---
name: context-engineer
description: Context engineering guide. Invoke when asked about designing Claude Code workflows, choosing between commands vs skills vs subagents, or optimizing agent context windows.
---

# Context Engineering for Claude Code

This skill captures the key principles for designing effective Claude Code workflows.
Based on: "AI That Works" Episode 48 — Claude Agent Skills Deep Dive (2026-03-10).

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

## When to Use What

### Use a Slash Command when:
- You want to invoke it manually (not have the model decide)
- It's a workflow: commit, standup, plan, deploy
- You want `disable_model_invocation: true` so it's only slash-accessible

### Use a Skill when:
- You want role-specific instructions the model loads when relevant
- The instructions are >1 paragraph (too long for a command description)
- You want model invocation control (load only when needed)
- Example: `security-audit`, `backend-engineer`, `architecture-analyst`

### Use a Subagent when:
- The task will consume a lot of context (reading 20+ files)
- You want context isolation — don't pollute the parent window
- The result can be expressed in much less space than the work to get it
- Example: "explore codebase → return a 500-word summary"

### Use Coordination Repo when:
- You work across multiple repos that live in sibling directories
- You want shared skills/commands without git submodules
- Run Claude from the coordination repo root for full access

## Context Budget Rules

Every token in your context window has a cost. Priorities:
1. **Instructions** (CLAUDE.md, system prompt) — keep focused
2. **Tools** (built-in + MCPs) — each MCP tool costs tokens every session
3. **Skills** — listed in context; tool search kicks in at ~10K tool tokens
4. **Subagent descriptions** — in the Agent tool description every session

**Don't**: install 50 MCP servers, write 200-line CLAUDE.md files, create a skill for every micro-task.
**Do**: keep CLAUDE.md under 100 lines, install only MCPs you use daily, prefer skills over always-on instructions.

## Skill Description Tips

The skill description is what the model uses to decide when to invoke it:
- Be specific: "Invoke when reviewing code for security vulnerabilities" > "Security helper"
- Add a "do not invoke" clause: "Do not invoke for general coding tasks"
- Use `disable_model_invocation: true` if you only want slash access

## The Key Principle

> "Separate instruction modules from context isolation. These are two orthogonal concepts."
> — Dex, HumanLayer (AI That Works Ep. 48)

Skills = instruction modules. Subagents = context isolation. Don't conflate them.
