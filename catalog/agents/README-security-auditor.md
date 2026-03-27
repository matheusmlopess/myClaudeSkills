# Agent: security-auditor

Performs OWASP Top 10 security audits on source code and dependencies,
producing a severity-ranked findings report in `docs/SECURITY_REPORT.md`.

---

## Flow Diagram

```
TRIGGER                    SKILLS                        EXPECTED RESULTS
───────────────────────────────────────────────────────────────────────────

┌──────────────────────┐   ┌──────────────────────────┐  ┌──────────────────────┐
│  /security-audit     │   │                          │  │  docs/               │
│  "audit security"    │   │    security-auditor      │  │  SECURITY_REPORT.md  │
│  "check for vulns"   │──▶│    model: sonnet          │  │                      │
│  "security review"   │   │                          │  │  ### 2026-03-27      │
│  "scan for issues"   │   │  1. Enumerate all files  │  │  Files: 12           │
│  "check deps"        │   │  2. Run tool scan:       │  │  Total: 5 findings   │
│                      │   │     bandit / pip-audit   │──▶  CRITICAL: 0         │
│                      │   │     npm audit            │  │  HIGH: 1             │
│                      │   │  3. Grep for secrets     │  │  MEDIUM: 2           │
│                      │   │  4. OWASP manual review  │  │  LOW: 2              │
│                      │   │  5. CVE dep check        │  │  INFO: 0             │
│                      │   │  6. Write report         │  │                      │
│                      │   │                          │  │  [HIGH] SQL inject   │
│                      │   │  Tools: Read, Bash,      │  │  File: db.py line 42 │
│                      │   │  Write                   │  │  Fix: use params     │
└──────────────────────┘   └──────────────────────────┘  └──────────────────────┘

Example:
  User: "/security-audit src/"
  → Agent lists: all .py files under src/
  → Agent runs: bandit -r src/ -f json
  → Agent greps: for hardcoded secrets (api_key=, password=, token=)
  → Agent reviews: OWASP Top 10 manually
  → Agent writes: SECURITY_REPORT.md with severity-ranked findings
  → Secrets redacted to: first 4 chars + ****
```

---

## Dependencies

| Type | Name | Required | Notes |
|---|---|---|---|
| Command | `/security-audit` | Recommended | Triggers this agent |
| File | `docs/SECURITY_REPORT.md` | Yes | Must exist (can be empty header) |
| External | `bandit` | Optional | `pip install bandit` — for Python static analysis |
| External | `pip-audit` or `safety` | Optional | `pip install pip-audit` — for CVE checks |
| External | `npm audit` | Optional | Built into npm — for JS dependency CVEs |

> **No script dependencies.** Self-contained — no hook scripts needed.
> Tools are optional — agent falls back to manual review if not installed.

---

## Import Checklist

When importing into a new project:

- [ ] `catalog/agents/security-auditor.md` → `.claude/agents/`
- [ ] `catalog/commands/security-audit.md` → `.claude/commands/`
- [ ] Create `docs/SECURITY_REPORT.md` with a header
- [ ] *(Optional)* `pip install bandit pip-audit` for Python projects
- [ ] *(Optional)* Ensure `npm audit` available for JS projects
