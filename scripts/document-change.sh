#!/bin/bash
# Auto-documentation hook — triggered by PostToolUse (Edit/Write/MultiEdit)
# Reads JSON from stdin, extracts file info, appends a DEVLOG entry via claude

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEVLOG="$PROJECT_ROOT/docs/DEVLOG.md"
RAWLOG="$PROJECT_ROOT/docs/RAW_LOG.md"

# Parse stdin JSON using python3
INPUT=$(cat)

TOOL_NAME=$(echo "$INPUT" | python3 -c "
import json, sys
try:
    d = json.load(sys.stdin)
    print(d.get('tool_name', ''))
except:
    print('')
" 2>/dev/null)

FILE_PATH=$(echo "$INPUT" | python3 -c "
import json, sys
try:
    d = json.load(sys.stdin)
    print(d.get('tool_input', {}).get('file_path', ''))
except:
    print('')
" 2>/dev/null)

# Skip if no file path resolved
if [ -z "$FILE_PATH" ]; then
  exit 0
fi

# Skip self-referential edits to avoid infinite loops
case "$FILE_PATH" in
  *DEVLOG* | *RAW_LOG* | *document-change* | *settings.json* | *.gitkeep*)
    exit 0
    ;;
esac

# Get short git diff for context (limit size)
DIFF=$(cd "$PROJECT_ROOT" && git diff --stat 2>/dev/null | head -20)
TIMESTAMP=$(date "+%Y-%m-%d %H:%M")

PROMPT="You are a project documentation assistant. A file was just modified.

Timestamp: $TIMESTAMP
Tool used: $TOOL_NAME
File modified: $FILE_PATH
Git diff stat:
$DIFF

Write a single DEVLOG entry using exactly this format and nothing else:

### $TIMESTAMP — <one-line summary>

**Files changed:** \`$FILE_PATH\`
**What:** <what was changed>
**Why:** <inferred reason>
**Impact:** <what this enables or affects>

---

Be concise (2-3 sentences max per field). Output only the entry block, no extra text."

# Call claude in non-interactive print mode
ENTRY=$(claude -p "$PROMPT" --model claude-haiku-4-5-20251001 2>/dev/null)

# Append raw prompt + output to RAW_LOG (no cleanup)
{
  echo "================================================================"
  echo "TIMESTAMP: $TIMESTAMP"
  echo "TOOL: $TOOL_NAME | FILE: $FILE_PATH"
  echo "--- PROMPT ---"
  echo "$PROMPT"
  echo "--- OUTPUT ---"
  echo "$ENTRY"
  echo ""
} >> "$RAWLOG"

if [ -n "$ENTRY" ]; then
  # Prepend to DEVLOG (insert after the header line)
  TEMP=$(mktemp)
  head -4 "$DEVLOG" > "$TEMP" 2>/dev/null || true
  echo "" >> "$TEMP"
  echo "$ENTRY" >> "$TEMP"
  echo "" >> "$TEMP"
  tail -n +5 "$DEVLOG" >> "$TEMP" 2>/dev/null || true
  mv "$TEMP" "$DEVLOG"
fi
