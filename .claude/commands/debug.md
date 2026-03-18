---
description: Systematic debugging — reproduce, isolate, identify root cause, fix
---

Debug this issue systematically. Do not guess — follow the evidence.

Steps:
1. **Reproduce**: confirm you can reproduce the issue with a minimal test case
2. **Gather evidence**: collect logs, stack traces, relevant config
3. **Hypothesize**: list the top 3 most likely root causes, ordered by probability
4. **Isolate**: use a subagent to read and analyze the relevant code paths
5. **Identify root cause**: narrow down to the single root cause with evidence
6. **Fix**: make the minimal change that fixes the root cause
7. **Verify**: show that the fix resolves the original reproduction case
8. **Prevent regression**: add or update a test that would catch this

Output format:
```
## Debug Report

**Issue**: [one-line description]
**Root Cause**: [exact cause, not symptoms]
**Fix**: [what changed and why]
**Evidence**: [the specific code/log that confirms this]
**Test Added**: [path to test, or why no test is needed]
```

Rules:
- Never suppress errors with try/except or null checks as a "fix"
- If you can't find the root cause, say so — don't guess
- Prefer fixing the cause over working around the symptom
