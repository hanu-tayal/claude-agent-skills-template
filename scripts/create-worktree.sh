#!/usr/bin/env bash
# create-worktree.sh — Create a git worktree for isolated feature branch work
#
# Usage: ./scripts/create-worktree.sh <branch-name> [target-repo]
#
# Example:
#   ./scripts/create-worktree.sh feature/auth-refactor backend
#   ./scripts/create-worktree.sh fix/login-bug
#
# This creates a worktree at ../worktrees/<branch-name> so you can run
# Claude in an isolated copy of the repo without affecting your main branch.

set -euo pipefail

BRANCH="${1:-}"
REPO="${2:-}"

if [[ -z "$BRANCH" ]]; then
  echo "Usage: $0 <branch-name> [target-repo]"
  echo ""
  echo "Examples:"
  echo "  $0 feature/auth-refactor backend"
  echo "  $0 fix/login-bug frontend"
  exit 1
fi

# Sanitize branch name for use as directory name
DIR_NAME="${BRANCH//\//-}"
WORKTREES_DIR="$(dirname "$(pwd)")/worktrees"
WORKTREE_PATH="${WORKTREES_DIR}/${DIR_NAME}"

# If a target repo is specified, work in that repo
if [[ -n "$REPO" ]]; then
  REPO_PATH="$(dirname "$(pwd)")/${REPO}"
  if [[ ! -d "$REPO_PATH" ]]; then
    echo "Error: repo '$REPO_PATH' not found"
    exit 1
  fi
  cd "$REPO_PATH"
fi

# Check we're in a git repo
if ! git rev-parse --git-dir > /dev/null 2>&1; then
  echo "Error: not in a git repository"
  exit 1
fi

# Create worktrees directory if needed
mkdir -p "$WORKTREES_DIR"

# Check if branch already exists
if git show-ref --verify --quiet "refs/heads/${BRANCH}"; then
  echo "Branch '${BRANCH}' already exists, creating worktree from existing branch..."
  git worktree add "$WORKTREE_PATH" "$BRANCH"
else
  echo "Creating new branch '${BRANCH}' and worktree..."
  git worktree add -b "$BRANCH" "$WORKTREE_PATH"
fi

echo ""
echo "✓ Worktree created at: $WORKTREE_PATH"
echo ""
echo "Next steps:"
echo "  1. cd $WORKTREE_PATH"
echo "  2. claude  (Claude will work in this isolated branch)"
echo "  3. When done: git worktree remove $WORKTREE_PATH"
echo ""
echo "Or to clean up all worktrees for this branch:"
echo "  git worktree prune"
