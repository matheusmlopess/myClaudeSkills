#!/bin/bash
# scan-repos.sh — Copies skills from the repos in scripts/scan-allowlist.txt into the catalog
# Usage: bash scripts/scan-repos.sh
#
# This catalog is PUBLIC. Only allowlisted repos are read, and only after `gh` confirms that GitHub shows them as
# PUBLIC. Private projects sit next to public ones in ~/repo, so an unknown visibility means skip.

set -euo pipefail

REPO_ROOT="${REPO_ROOT:-$HOME/repo}"
SELF="myClaudeSkills"
SELF_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CATALOG="$SELF_DIR/catalog"
ALLOWLIST="$SELF_DIR/scripts/scan-allowlist.txt"
AGENTS_DIR="$CATALOG/agents"
COMMANDS_DIR="$CATALOG/commands"
CLAUDE_MD_DIR="$CATALOG/claude-md"
INDEX="$CATALOG/INDEX.md"

ADDED=0
UPDATED=0
SKIPPED=0
REPOS_SCANNED=0

mkdir -p "$AGENTS_DIR" "$COMMANDS_DIR" "$CLAUDE_MD_DIR"

# Helper: copy a file into the catalog with a source comment
# Args: source_file dest_dir repo_name
copy_to_catalog() {
  local src="$1"
  local dest_dir="$2"
  local repo="$3"
  local filename
  filename=$(basename "$src")
  local dest="$dest_dir/$filename"

  # Conflict: same filename, different source already exists
  if [ -f "$dest" ]; then
    existing_source=$(head -1 "$dest" | grep "^# source:" | sed 's/# source: //' || true)
    if [ -n "$existing_source" ] && [ "$existing_source" != "$repo" ]; then
      # Rename conflicting file to be prefixed with its source
      mv "$dest" "$dest_dir/${existing_source}--${filename}"
      dest="$dest_dir/${repo}--${filename}"
    fi
  fi

  # Build new content with source comment prepended
  new_content="# source: $repo"$'\n'"$(cat "$src")"

  if [ -f "$dest" ]; then
    existing_content=$(cat "$dest")
    if [ "$existing_content" = "$new_content" ]; then
      SKIPPED=$((SKIPPED + 1))
      return
    fi
    echo "$new_content" > "$dest"
    UPDATED=$((UPDATED + 1))
  else
    echo "$new_content" > "$dest"
    ADDED=$((ADDED + 1))
  fi
}

# Is this repo public on GitHub? (yes / no / unknown when gh or the remote is unavailable)
is_public() {
  local slug
  command -v gh >/dev/null 2>&1 || { echo unknown; return; }
  slug=$(git -C "$1" remote get-url origin 2>/dev/null | sed -E 's#.*github\.com[:/]##; s#\.git$##') || true
  [ -n "$slug" ] || { echo unknown; return; }
  case "$(gh repo view "$slug" --json visibility -q .visibility 2>/dev/null)" in
    PUBLIC) echo yes ;;
    "") echo unknown ;;
    *) echo no ;;
  esac
}

[ -f "$ALLOWLIST" ] || { echo "scan-repos: missing $ALLOWLIST" >&2; exit 1; }

# Scan each allowlisted repo
while IFS= read -r entry || [ -n "$entry" ]; do
  entry="${entry%%#*}"; entry="$(echo "$entry" | xargs)"
  [ -n "$entry" ] || continue
  case "$entry" in
    personal|personal/*|career|career/*|worktrees|worktrees/*|/*|*..*)
      echo "scan-repos: refusing '$entry' (private area or unsafe path)" >&2; continue ;;
  esac
  repo_path="$REPO_ROOT/$entry"
  [ -d "$repo_path" ] || { echo "scan-repos: skipping '$entry' (not found)" >&2; continue; }
  repo_name=$(basename "$repo_path")

  # Skip self
  [ "$repo_name" = "$SELF" ] && continue

  case "$(is_public "$repo_path")" in
    yes) ;;
    no) echo "scan-repos: skipping '$entry' (not public on GitHub; this catalog is public)" >&2; continue ;;
    *) echo "scan-repos: skipping '$entry' (could not confirm that it is public; check gh and the origin remote)" >&2; continue ;;
  esac

  REPOS_SCANNED=$((REPOS_SCANNED + 1))

  # Scan agents
  if [ -d "$repo_path/.claude/agents" ]; then
    for f in "$repo_path/.claude/agents/"*.md; do
      [ -f "$f" ] && copy_to_catalog "$f" "$AGENTS_DIR" "$repo_name"
    done
  fi

  # Scan commands
  if [ -d "$repo_path/.claude/commands" ]; then
    for f in "$repo_path/.claude/commands/"*.md; do
      [ -f "$f" ] && copy_to_catalog "$f" "$COMMANDS_DIR" "$repo_name"
    done
  fi

  # Scan CLAUDE.md
  if [ -f "$repo_path/CLAUDE.md" ]; then
    dest="$CLAUDE_MD_DIR/${repo_name}.md"
    new_content="# source: $repo_name"$'\n'"$(cat "$repo_path/CLAUDE.md")"
    if [ -f "$dest" ] && [ "$(cat "$dest")" = "$new_content" ]; then
      SKIPPED=$((SKIPPED + 1))
    elif [ -f "$dest" ]; then
      echo "$new_content" > "$dest"
      UPDATED=$((UPDATED + 1))
    else
      echo "$new_content" > "$dest"
      ADDED=$((ADDED + 1))
    fi
  fi
done < "$ALLOWLIST"

# Generate INDEX.md
{
  echo "# Skills Catalog Index"
  echo ""
  echo "_Last updated: $(date '+%Y-%m-%d %H:%M')_"
  printf '_Repos scanned: %s_\n' "$REPOS_SCANNED"
  echo ""

  echo "## Agents"
  echo ""
  echo "| File | Source | Description |"
  echo "|---|---|---|"
  for f in "$AGENTS_DIR"/*.md; do
    [ -f "$f" ] || continue
    fname=$(basename "$f")
    source=$(head -1 "$f" | sed 's/# source: //')
    desc=$(grep -m1 "^description:" "$f" | sed 's/description: *//' | cut -c1-80 || echo "—")
    echo "| \`$fname\` | $source | $desc |"
  done
  echo ""

  echo "## Commands"
  echo ""
  echo "| File | Source | Description |"
  echo "|---|---|---|"
  for f in "$COMMANDS_DIR"/*.md; do
    [ -f "$f" ] || continue
    fname=$(basename "$f")
    source=$(head -1 "$f" | sed 's/# source: //')
    desc=$(grep -v "^# source:" "$f" | grep -v "^$" | head -1 | cut -c1-80 || echo "—")
    echo "| \`$fname\` | $source | $desc |"
  done
  echo ""

  echo "## CLAUDE.md Snapshots"
  echo ""
  echo "| File | Source |"
  echo "|---|---|"
  for f in "$CLAUDE_MD_DIR"/*.md; do
    [ -f "$f" ] || continue
    fname=$(basename "$f")
    source=$(head -1 "$f" | sed 's/# source: //')
    echo "| \`$fname\` | $source |"
  done

} > "$INDEX"

# Fix the scanned count in the index (shell var substitution issue in heredoc)


echo ""
echo "✓ Catalog updated"
echo "  Repos scanned : $REPOS_SCANNED"
echo "  Added         : $ADDED"
echo "  Updated       : $UPDATED"
echo "  Skipped       : $SKIPPED"
echo "  Index         : $INDEX"
