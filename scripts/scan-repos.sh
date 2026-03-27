#!/bin/bash
# scan-repos.sh — Scans all repos under ~/repo/ and updates the skills catalog
# Usage: bash scripts/scan-repos.sh

set -euo pipefail

REPO_ROOT="/home/magooo/repo"
SELF="myClaudeSkills"
CATALOG="$REPO_ROOT/$SELF/catalog"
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

# Scan each repo
for repo_path in "$REPO_ROOT"/*/; do
  repo_name=$(basename "$repo_path")

  # Skip self
  [ "$repo_name" = "$SELF" ] && continue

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
done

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
