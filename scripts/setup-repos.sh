#!/usr/bin/env bash
# setup-repos.sh — Bootstrap the multi-repo coordination setup
#
# Run this script once after cloning this template to configure
# Claude Code's additionalDirectories for your local repo structure.
#
# Usage: ./scripts/setup-repos.sh [repo1] [repo2] ...
#
# Example:
#   ./scripts/setup-repos.sh backend frontend shared-lib
#
# This will:
#   1. Verify each sibling repo exists (or clone it if a GitHub URL is given)
#   2. Update .claude/settings.json with the correct additionalDirectories
#   3. Print a summary of what Claude can now access

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
PARENT_DIR="$(dirname "$PROJECT_ROOT")"
SETTINGS_FILE="${PROJECT_ROOT}/.claude/settings.json"

if [[ $# -eq 0 ]]; then
  echo "Usage: $0 <repo1> [repo2] [repo3] ..."
  echo ""
  echo "Specify sibling directory names (or GitHub URLs) that Claude should have access to."
  echo ""
  echo "Examples:"
  echo "  $0 backend frontend shared-lib"
  echo "  $0 https://github.com/yourorg/backend https://github.com/yourorg/frontend"
  exit 1
fi

echo "Setting up multi-repo coordination..."
echo "Project root: $PROJECT_ROOT"
echo "Looking for siblings in: $PARENT_DIR"
echo ""

ADDITIONAL_DIRS=()

for arg in "$@"; do
  if [[ "$arg" == https://github.com/* ]]; then
    # Clone from GitHub
    REPO_NAME=$(basename "$arg" .git)
    TARGET="${PARENT_DIR}/${REPO_NAME}"
    if [[ -d "$TARGET" ]]; then
      echo "  ✓ ${REPO_NAME} already exists at ${TARGET}"
    else
      echo "  ↓ Cloning ${arg}..."
      git clone "$arg" "$TARGET"
      echo "  ✓ Cloned to ${TARGET}"
    fi
    ADDITIONAL_DIRS+=("../${REPO_NAME}")
  else
    # Local sibling directory
    TARGET="${PARENT_DIR}/${arg}"
    if [[ -d "$TARGET" ]]; then
      echo "  ✓ ${arg} found at ${TARGET}"
      ADDITIONAL_DIRS+=("../${arg}")
    else
      echo "  ✗ ${arg} not found at ${TARGET} — skipping"
      echo "    (create this directory or pass a GitHub URL to clone it)"
    fi
  fi
done

if [[ ${#ADDITIONAL_DIRS[@]} -eq 0 ]]; then
  echo ""
  echo "No valid repos found. settings.json not updated."
  exit 1
fi

# Build JSON array
DIRS_JSON=$(printf '"%s",' "${ADDITIONAL_DIRS[@]}")
DIRS_JSON="[${DIRS_JSON%,}]"

# Update settings.json
# Read current settings, merge additionalDirectories
if [[ -f "$SETTINGS_FILE" ]]; then
  # Use python to safely merge JSON (available on macOS)
  python3 - <<EOF
import json, sys

with open('${SETTINGS_FILE}', 'r') as f:
    settings = json.load(f)

settings['additionalDirectories'] = ${DIRS_JSON}

with open('${SETTINGS_FILE}', 'w') as f:
    json.dump(settings, f, indent=2)
    f.write('\n')

print('Updated ${SETTINGS_FILE}')
EOF
else
  echo '{"additionalDirectories": '"${DIRS_JSON}"'}' > "$SETTINGS_FILE"
  echo "Created ${SETTINGS_FILE}"
fi

echo ""
echo "Done! Claude now has access to:"
for dir in "${ADDITIONAL_DIRS[@]}"; do
  echo "  • ${PARENT_DIR}/$(basename "$dir")"
done
echo ""
echo "Start a session with: claude (from ${PROJECT_ROOT})"
