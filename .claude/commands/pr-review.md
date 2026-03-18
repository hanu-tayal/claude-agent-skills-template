---
description: Review the current PR branch against main — security, performance, correctness
---

Review this pull request thoroughly. Use subagents for parallel analysis.

Steps:
1. Run `git diff main...HEAD` to see all changes
2. Run `git log main..HEAD --oneline` to see commits
3. Spawn three parallel subagents:
   - **Security reviewer**: SQL injection, XSS, auth bypasses, hardcoded secrets, input validation
   - **Performance reviewer**: N+1 queries, blocking I/O, missing indexes, memory leaks
   - **Logic reviewer**: correctness, edge cases, test coverage, missing error handling
4. Wait for all three to complete
5. Synthesize findings into a structured review:

```
## PR Review

### Summary
[2-3 sentence overview of what this PR does]

### 🔴 Must Fix Before Merge
- ...

### 🟡 Should Fix (Not Blocking)
- ...

### 🔵 Nice to Have
- ...

### ✅ Looks Good
- ...

### Recommendation: APPROVE / REQUEST CHANGES / BLOCK
```

Note: Use subagents for the three reviewers to isolate their contexts and avoid cross-contamination.
