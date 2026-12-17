#!/bin/bash
# PostToolUse hook — watches for git commit commands and sets .audit-needed flag
# Triggered after every Bash tool call; exits quickly if not a commit

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
AUDIT_NEEDED="$PROJECT_ROOT/docs/.audit-needed"

INPUT=$(cat)

COMMAND=$(echo "$INPUT" | python3 -c "
import json, sys
try:
    d = json.load(sys.stdin)
    print(d.get('tool_input', {}).get('command', ''))
except:
    print('')
" 2>/dev/null)

# Only act on actual git commit/push commands (not strings inside JSON or echo)
if echo "$COMMAND" | grep -qE "(^|;|&&|\|\|)\s*git (commit|push)"; then
  touch "$AUDIT_NEEDED"
fi
