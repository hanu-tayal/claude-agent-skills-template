# Claude Agent Skills Template

This is a coordination repo for AI-assisted development. It contains shared
Claude Code commands, skills, and subagent configurations for the project.

## What's Here

- `.claude/commands/` — slash commands you invoke manually (e.g. `/commit`, `/pr-review`)
- `.claude/skills/` — instruction modules Claude loads on demand
- `docs/` — context engineering notes and patterns

## Project Structure

This repo sits alongside your project repos:

```
~/source/
├── claude-agent-skills-template/   ← you are here (run Claude from here)
├── your-backend/
├── your-frontend/
└── your-shared-lib/
```

Claude has read/write access to all sibling directories (configured in `.claude/settings.json`).

## Workflow

1. Run `claude` from this directory to start a session
2. Claude can access all repos in `~/source/` via additional directories config
3. Use `/plan` before big tasks, `/commit` to close them out
4. Skills are loaded automatically when relevant

## Key Rules

- Always plan before implementing features that touch >2 files
- Run tests before committing (`npm test` or `pytest`)
- Use work trees for feature branches (see `scripts/create-worktree.sh`)
- Don't ship code without a human reviewing the design intent
