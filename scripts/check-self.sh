#!/bin/bash
# check-self.sh — Detects in-repo changes to definition files on session open
# Reports modified/untracked agents, commands, scripts, and docs
# Optionally syncs changed local agents/commands back into catalog/
# Usage: bash scripts/check-self.sh [--sync]

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CATALOG="$REPO/catalog"

SYNC=false
[ "${1:-}" = "--sync" ] && SYNC=true

cd "$REPO"

# Relevant file patterns to monitor
WATCH_PATTERNS=(
  ".claude/agents/*.md"
  ".claude/commands/*.md"
  "scripts/*.sh"
  "CLAUDE.md"
  "README.md"
  "catalog/agents/*.md"
)

modified_agents=()
modified_commands=()
modified_scripts=()
modified_docs=()
untracked_agents=()
untracked_commands=()
untracked_scripts=()

# --- Parse git status ---
while IFS= read -r line; do
  status="${line:0:2}"
  file="${line:3}"

  # Strip leading/trailing whitespace
  file="${file#"${file%%[![:space:]]*}"}"

  case "$file" in
    .claude/agents/*.md)
      if [[ "$status" == *M* || "$status" == *A* ]]; then
        modified_agents+=("$file")
      elif [[ "$status" == "??" ]]; then
        untracked_agents+=("$file")
      fi
      ;;
    .claude/commands/*.md)
      if [[ "$status" == *M* || "$status" == *A* ]]; then
        modified_commands+=("$file")
      elif [[ "$status" == "??" ]]; then
        untracked_commands+=("$file")
      fi
      ;;
    scripts/*.sh)
      if [[ "$status" == *M* || "$status" == *A* || "$status" == "??" ]]; then
        modified_scripts+=("$file")
      fi
      ;;
    CLAUDE.md|README.md|catalog/agents/*.md|catalog/commands/*.md)
      if [[ "$status" == *M* || "$status" == *A* ]]; then
        modified_docs+=("$file")
      fi
      ;;
  esac
done < <(git status --porcelain 2>/dev/null)

# Also check unstaged changes (modified but not staged)
while IFS= read -r line; do
  file="${line#* }"
  case "$file" in
    .claude/agents/*.md)
      [[ " ${modified_agents[*]:-} " == *" $file "* ]] || modified_agents+=("$file")
      ;;
    .claude/commands/*.md)
      [[ " ${modified_commands[*]:-} " == *" $file "* ]] || modified_commands+=("$file")
      ;;
    scripts/*.sh)
      [[ " ${modified_scripts[*]:-} " == *" $file "* ]] || modified_scripts+=("$file")
      ;;
  esac
done < <(git diff --name-only 2>/dev/null)

# --- Determine if anything changed ---
total_changes=$(( ${#modified_agents[@]} + ${#modified_commands[@]} + ${#modified_scripts[@]} + ${#modified_docs[@]} + ${#untracked_agents[@]} + ${#untracked_commands[@]} + ${#untracked_scripts[@]} ))

if [ "$total_changes" -eq 0 ]; then
  echo "✓ In-repo definition files are clean (no local changes)"
  exit 0
fi

# --- Report ---
echo ""
echo "┌──────────────────────────────────────────────────────────────┐"
echo "│              IN-REPO CHANGES DETECTED                        │"
echo "└──────────────────────────────────────────────────────────────┘"
echo ""

if [ "${#modified_agents[@]}" -gt 0 ]; then
  echo "  Modified agents:"
  for f in "${modified_agents[@]}"; do
    echo "    ✎  $f"
  done
fi
if [ "${#untracked_agents[@]}" -gt 0 ]; then
  echo "  New (untracked) agents:"
  for f in "${untracked_agents[@]}"; do
    echo "    +  $f"
  done
fi
if [ "${#modified_commands[@]}" -gt 0 ]; then
  echo "  Modified commands:"
  for f in "${modified_commands[@]}"; do
    echo "    ✎  $f"
  done
fi
if [ "${#untracked_commands[@]}" -gt 0 ]; then
  echo "  New (untracked) commands:"
  for f in "${untracked_commands[@]}"; do
    echo "    +  $f"
  done
fi
if [ "${#modified_scripts[@]}" -gt 0 ]; then
  echo "  Modified scripts:"
  for f in "${modified_scripts[@]}"; do
    echo "    ✎  $f"
  done
fi
if [ "${#modified_docs[@]}" -gt 0 ]; then
  echo "  Modified catalog/docs:"
  for f in "${modified_docs[@]}"; do
    echo "    ✎  $f"
  done
fi

echo ""

# --- Sync changed agents/commands into catalog ---
needs_dep_refresh=false
synced=0

sync_to_catalog() {
  local src="$1"
  local dest_dir="$2"
  local filename
  filename=$(basename "$src")
  local dest="$dest_dir/$filename"

  # Get repo name from existing source comment, or use "myClaudeSkills"
  existing_source="myClaudeSkills"
  if [ -f "$dest" ]; then
    existing_source=$(head -1 "$dest" | sed 's/# source: //' || echo "myClaudeSkills")
  fi

  new_content="# source: $existing_source"$'\n'"$(cat "$src")"
  echo "$new_content" > "$dest"
  synced=$((synced + 1))
}

changed_local_agents=( "${modified_agents[@]:-}" "${untracked_agents[@]:-}" )
changed_local_commands=( "${modified_commands[@]:-}" "${untracked_commands[@]:-}" )

if $SYNC; then
  for f in "${changed_local_agents[@]}"; do
    [ -f "$REPO/$f" ] && sync_to_catalog "$REPO/$f" "$CATALOG/agents" && needs_dep_refresh=true
  done
  for f in "${changed_local_commands[@]}"; do
    [ -f "$REPO/$f" ] && sync_to_catalog "$REPO/$f" "$CATALOG/commands" && needs_dep_refresh=true
  done

  if [ "$synced" -gt 0 ]; then
    echo "  ✓ Synced $synced file(s) into catalog/"
    if $needs_dep_refresh; then
      echo "  ↻ Refreshing dependency map..."
      bash "$REPO/scripts/check-deps.sh" 2>/dev/null
      echo "  ✓ catalog/DEPENDENCIES.md updated"
    fi
    echo ""
  fi
else
  # Just advise — don't auto-sync without flag
  has_local_changes=$(( ${#changed_local_agents[@]} + ${#changed_local_commands[@]} ))
  if [ "$has_local_changes" -gt 0 ]; then
    echo "  ⚠  Local .claude/ changes are NOT yet reflected in catalog/"
    echo "     Run:  bash scripts/check-self.sh --sync"
    echo "     Or:   /scan-catalog  (also runs the sync)"
    echo ""
  fi
  if [ "${#modified_scripts[@]}" -gt 0 ]; then
    echo "  ℹ  Script changes won't affect the catalog (scripts are referenced, not copied)"
    echo "     Remember to update PROJECT_ROOT paths if you rename or move scripts."
    echo ""
  fi
fi

# --- Git diff summary for definition files ---
diff_count=$(git diff --name-only 2>/dev/null | grep -cE "\.claude/(agents|commands)/|scripts/|CLAUDE\.md|README\.md" || true)
if [ "$diff_count" -gt 0 ]; then
  echo "  ℹ  $diff_count definition file(s) have unstaged changes."
  echo "     Run 'git diff .claude/ scripts/' to review."
  echo ""
fi
