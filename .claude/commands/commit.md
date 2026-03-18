---
description: Create a well-structured git commit with conventional commit format
---

Review all staged and unstaged changes, then create a conventional commit.

Steps:
1. Run `git diff --staged` and `git diff` to understand all changes
2. Run `git status` to see untracked files
3. Identify the commit type: feat / fix / refactor / docs / test / chore
4. Stage all relevant files (be selective — don't stage .env, secrets, or unrelated changes)
5. Write a commit message following this format:
   ```
   <type>(<scope>): <short summary>

   <optional body: what changed and why, not how>
   ```
6. Run `git commit` with the message
7. Show the commit hash and summary

Rules:
- Subject line ≤ 72 characters
- Use present tense ("add feature" not "added feature")
- If there are unrelated changes, ask the user how to split them
- Never use --no-verify to skip hooks
