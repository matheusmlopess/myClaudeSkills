#!/bin/bash
# Stop hook — runs at the end of every Claude session
# Checks for: unresolved CRITICAL findings, pending audit flag, stale audit
# Outputs visible warnings to the user when action is needed

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SECURITY_REPORT="$PROJECT_ROOT/docs/SECURITY_REPORT.md"
AUDIT_META="$PROJECT_ROOT/docs/.audit-meta.json"
AUDIT_NEEDED="$PROJECT_ROOT/docs/.audit-needed"

WARNINGS=()

# --- Check 1: Unresolved CRITICAL security findings ---
if [ -f "$SECURITY_REPORT" ]; then
  CRITICAL_TOTAL=$(grep -c "\[CRITICAL\]" "$SECURITY_REPORT" 2>/dev/null) || CRITICAL_TOTAL=0
  CRITICAL_RESOLVED=$(grep -c "\[CRITICAL\].*RESOLVED\|RESOLVED.*\[CRITICAL\]" "$SECURITY_REPORT" 2>/dev/null) || CRITICAL_RESOLVED=0
  CRITICAL_OPEN=$(( ${CRITICAL_TOTAL:-0} - ${CRITICAL_RESOLVED:-0} ))

  if [ "$CRITICAL_OPEN" -gt 0 ]; then
    WARNINGS+=("CRITICAL SECURITY: $CRITICAL_OPEN unresolved CRITICAL finding(s) in docs/SECURITY_REPORT.md — do not push until resolved")
  fi
fi

# --- Check 2: Audit needed flag (set after git commit/push) ---
if [ -f "$AUDIT_NEEDED" ]; then
  WARNINGS+=("AUDIT PENDING: Code was committed without a full audit — run /run-audit before next push")
  rm -f "$AUDIT_NEEDED"
fi

# --- Check 3: Stale audit (>10 commits since last audit) ---
if [ -f "$AUDIT_META" ]; then
  LAST_COMMIT=$(python3 -c "
import json, sys
try:
    d = json.load(open('$AUDIT_META'))
    print(d.get('last_audit_commit') or '')
except:
    print('')
" 2>/dev/null)

  if [ -n "$LAST_COMMIT" ]; then
    COMMITS_SINCE=$(git -C "$PROJECT_ROOT" rev-list --count "${LAST_COMMIT}..HEAD" 2>/dev/null || echo 0)
    if [ "$COMMITS_SINCE" -ge 10 ]; then
      WARNINGS+=("STALE AUDIT: $COMMITS_SINCE commits since last full audit — run /run-audit")
    fi
  fi
fi

# --- Check 4: Uncommitted changes ---
UNCOMMITTED=$(git -C "$PROJECT_ROOT" status --porcelain 2>/dev/null | wc -l | tr -d ' ')
UNPUSHED=$(git -C "$PROJECT_ROOT" log @{u}..HEAD --oneline 2>/dev/null | wc -l | tr -d ' ')

# --- Output: Audit warnings ---
if [ "${#WARNINGS[@]}" -gt 0 ]; then
  echo ""
  echo "╔══════════════════════════════════════════════════════════════╗"
  echo "║                    AUDIT GATE WARNINGS                      ║"
  echo "╠══════════════════════════════════════════════════════════════╣"
  for W in "${WARNINGS[@]}"; do
    echo "║  ⚠  $W"
  done
  echo "╚══════════════════════════════════════════════════════════════╝"
  echo ""
fi

# --- Output: Commit prompt (separate from warnings) ---
if [ "$UNCOMMITTED" -gt 0 ] || [ "$UNPUSHED" -gt 0 ]; then
  echo ""
  echo "┌──────────────────────────────────────────────────────────────┐"
  echo "│                     COMMIT & PUSH                           │"
  if [ "$UNCOMMITTED" -gt 0 ]; then
    echo "│  📝  $UNCOMMITTED uncommitted file(s)                                │"
  fi
  if [ "$UNPUSHED" -gt 0 ]; then
    echo "│  📤  $UNPUSHED unpushed commit(s)                                    │"
  fi
  echo "│                                                              │"
  echo "│  Tell Claude: 'commit and push' to stage and push now       │"
  echo "└──────────────────────────────────────────────────────────────┘"
  echo ""
fi
