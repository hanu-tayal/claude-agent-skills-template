---
description: Build a detailed implementation plan before writing code
---

Before writing any code, build a thorough implementation plan.

Steps:
1. Clarify the requirement — ask the user structured questions if anything is ambiguous:
   - What's the acceptance criteria?
   - Are there constraints (performance, backward compat, existing patterns to follow)?
   - Which repos/files are in scope?

2. Explore the codebase using a subagent:
   - Find related existing code (don't reinvent what exists)
   - Identify integration points
   - Note existing patterns (naming, error handling, testing conventions)

3. Write the plan to `PLAN.md`:
   ```markdown
   # Plan: <feature name>

   ## Problem
   [What are we solving and why]

   ## Approach
   [High-level strategy, alternatives considered]

   ## Files to Change
   - `path/to/file.py` — what changes and why
   - ...

   ## New Files
   - `path/to/new.py` — purpose

   ## Test Plan
   - [ ] Unit test: ...
   - [ ] Integration test: ...
   - [ ] Manual verification: ...

   ## Out of Scope
   [What we're explicitly NOT doing]
   ```

4. Present the plan and wait for approval before writing any code.

Rule: Do not write a single line of implementation code until the plan is approved.
