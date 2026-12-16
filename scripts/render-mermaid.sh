#!/bin/bash
# PostToolUse hook — detects Mermaid blocks in edited files and auto-renders to SVG
# Triggered after Edit / Write / MultiEdit

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIAGRAMS_DIR="$PROJECT_ROOT/diagrams"
MMDC="/home/magooo/.npm-global/bin/mmdc"
PUPPETEER_CFG="$PROJECT_ROOT/.puppeteer.json"

# Parse file path from stdin JSON
INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | python3 -c "
import json, sys
try:
    d = json.load(sys.stdin)
    print(d.get('tool_input', {}).get('file_path', ''))
except:
    print('')
" 2>/dev/null)

# Only process actual files with content
if [ -z "$FILE_PATH" ] || [ ! -f "$FILE_PATH" ]; then
  exit 0
fi

# Skip binary-like and non-text files
case "$FILE_PATH" in
  *.png|*.jpg|*.svg|*.pdf|*.gz|*.zip)
    exit 0
    ;;
esac

# Skip diagrams dir itself to avoid loops
if [[ "$FILE_PATH" == "$DIAGRAMS_DIR"* ]]; then
  exit 0
fi

# Check if file contains mermaid blocks
if ! grep -q '```mermaid' "$FILE_PATH" 2>/dev/null; then
  exit 0
fi

# Extract mermaid blocks using python3
BLOCKS=$(python3 - "$FILE_PATH" <<'PYEOF'
import sys, re

with open(sys.argv[1], 'r', errors='replace') as f:
    content = f.read()

blocks = re.findall(r'```mermaid\s*\n(.*?)```', content, re.DOTALL)
for i, block in enumerate(blocks):
    print(f"BLOCK_{i}::{block.strip()}")
PYEOF
)

if [ -z "$BLOCKS" ]; then
  exit 0
fi

# Derive base name from file path
BASENAME=$(basename "$FILE_PATH" | sed 's/\.[^.]*$//')
RENDERED=0
FAILED=0

while IFS= read -r LINE; do
  INDEX="${LINE%%::*}"
  INDEX="${INDEX#BLOCK_}"
  MERMAID_CODE="${LINE#*::}"

  # Write to temp .mermaid file
  MERMAID_FILE=$(mktemp --suffix=.mmd)
  echo "$MERMAID_CODE" > "$MERMAID_FILE"

  # Output SVG path
  OUTPUT="$DIAGRAMS_DIR/${BASENAME}-diagram-${INDEX}.svg"

  # Render (pass puppeteer config if present to handle --no-sandbox for root/WSL2)
  PUPPETEER_ARGS=()
  [ -f "$PUPPETEER_CFG" ] && PUPPETEER_ARGS=(--puppeteerConfigFile "$PUPPETEER_CFG")
  if "$MMDC" -i "$MERMAID_FILE" -o "$OUTPUT" -b transparent "${PUPPETEER_ARGS[@]}" 2>/dev/null; then
    RENDERED=$((RENDERED + 1))
  else
    FAILED=$((FAILED + 1))
  fi

  rm -f "$MERMAID_FILE"
done <<< "$BLOCKS"

# Print summary to stdout (visible in Claude Code as hook output)
if [ "$RENDERED" -gt 0 ]; then
  echo "[mermaid] Rendered $RENDERED diagram(s) from $(basename "$FILE_PATH") → diagrams/"
fi
if [ "$FAILED" -gt 0 ]; then
  echo "[mermaid] $FAILED diagram(s) failed to render — check syntax"
fi
