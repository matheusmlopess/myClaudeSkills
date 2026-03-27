# Agent: project-documenter

Maintains `docs/DEVLOG.md` by auto-generating structured log entries from git diffs.

---

## Flow Diagram

```
TRIGGER                    SKILLS                        EXPECTED RESULTS
───────────────────────────────────────────────────────────────────────────

┌──────────────────────┐   ┌──────────────────────────┐  ┌──────────────────────┐
│  "document changes"  │   │                          │  │  docs/DEVLOG.md      │
│  "log this"          │──▶│   project-documenter     │  │                      │
│  "update the devlog" │   │   model: haiku           │  │  ### 2026-03-27 —    │
│                      │   │                          │  │  Added auth module   │
│  OR auto via hook:   │   │  1. git diff HEAD        │  │                      │
│                      │   │  2. git log --oneline    │──▶  **Files changed:**  │
│  PostToolUse         │   │  3. Read DEVLOG.md       │  │  `auth.py`           │
│  (Edit/Write) ──────▶│   │  4. Generate entry       │  │  **What:** ...       │
│  document-change.sh  │   │  5. Prepend to DEVLOG    │  │  **Why:** ...        │
└──────────────────────┘   │                          │  │  **Impact:** ...     │
                           │  Tools: Read, Bash        │  │                      │
                           └──────────────────────────┘  └──────────────────────┘

Example:
  User says: "log this"
  → Agent reads: git diff (shows auth.py modified)
  → Agent reads: current DEVLOG.md (avoids duplicates)
  → Agent writes: new entry at TOP of DEVLOG.md
  → Result: structured log entry with timestamp, what/why/impact
```

---

## Dependencies

| Type | Name | Required | Notes |
|---|---|---|---|
| Script | `scripts/document-change.sh` | For auto-trigger | Calls `claude -p` CLI |
| Hook | PostToolUse (Edit/Write/MultiEdit) | For auto-trigger | In `.claude/settings.json` |
| External | `claude` CLI | For auto-trigger | Used inside document-change.sh |
| File | `docs/DEVLOG.md` | Yes | Must exist (can be empty) |
| File | `docs/RAW_LOG.md` | Yes | Created automatically |

> **Standalone use:** The agent itself has no hard dependencies — it only needs
> `docs/DEVLOG.md` to exist. The hook + script are optional (enable auto-logging on every edit).

---

## Import Checklist

When importing this agent into a new project, also copy:

- [ ] `catalog/agents/project-documenter.md` → `.claude/agents/`
- [ ] `scripts/document-change.sh` → `scripts/` *(if you want auto-trigger)*
- [ ] Hook entry in `.claude/settings.json` *(PostToolUse → document-change.sh)*
- [ ] Create `docs/DEVLOG.md` with a header
- [ ] Create `docs/RAW_LOG.md` (can be empty)
- [ ] Update `PROJECT_ROOT` path in `document-change.sh`
