---
description: Generate a standup update from recent git activity
disable_model_invocation: true
---

Generate a concise standup update based on recent work.

Steps:
1. Run `git log --since="24 hours ago" --oneline --all --author="$(git config user.name)"`
2. Run `git diff HEAD~5..HEAD --stat` to see scope of changes
3. Check for any open PRs: `gh pr list --author @me`
4. Check for any blocking issues or review requests: `gh pr list --review-requested @me`

Format the standup as:
```
## Standup — [today's date]

**Yesterday**
- [what was shipped/completed]

**Today**
- [what's being worked on]

**Blockers**
- [anything blocking, or "none"]

**PRs Needing Review**
- [links to open PRs]
```

Keep it under 150 words. Focus on outcomes, not activity.
