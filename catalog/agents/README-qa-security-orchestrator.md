# Agent: qa-security-orchestrator

Runs a full combined QA + security pipeline with a binary PASS/FAIL gate.
Blocks on any CRITICAL security finding or failing test.

---

## Flow Diagram

```
TRIGGER                    SKILLS                        EXPECTED RESULTS
───────────────────────────────────────────────────────────────────────────

┌──────────────────────┐   ┌──────────────────────────────────────────┐
│  /run-audit [target] │   │                                          │
│  "run full audit"    │   │        qa-security-orchestrator          │
│  "audit the project" │──▶│        model: sonnet                     │
│  "check quality and  │   │                                          │
│   security"          │   │  ┌─────────────────────────────────────┐ │
└──────────────────────┘   │  │ PHASE 1 — QA & Test Coverage        │ │
                           │  │                                     │ │
                           │  │  • Discover source files            │ │
                           │  │  • Run existing test suite          │ │
                           │  │  • Gap analysis (untested funcs)    │ │
                           │  │  • Write missing tests              │ │
                           │  │  • Re-run full suite                │ │
                           │  │  → Appends to docs/QA_REPORT.md     │ │
                           │  └─────────────────────────────────────┘ │
                           │                  │                        │
                           │                  ▼                        │
                           │  ┌─────────────────────────────────────┐ │
                           │  │ PHASE 2 — Security Audit            │ │
                           │  │                                     │ │
                           │  │  • Enumerate all files + .env*      │ │
                           │  │  • Run bandit / pip-audit / npm     │ │
                           │  │  • Secret scan (grep patterns)      │ │
                           │  │  • OWASP Top 10 manual review       │ │
                           │  │  • CVE dependency check             │ │
                           │  │  → Appends to docs/SECURITY_REPORT  │ │
                           │  └─────────────────────────────────────┘ │
                           │                  │                        │
                           │                  ▼                        │
                           │  ┌─────────────────────────────────────┐ │
                           │  │ PHASE 3 — Gate Decision             │ │
                           │  │                                     │ │
                           │  │  FAIL if: CRITICAL finding OR       │ │
                           │  │          test suite failure         │ │
                           │  │  WARN if: HIGH finding OR           │ │
                           │  │          coverage < 70%             │ │
                           │  └─────────────────────────────────────┘ │
                           │                                          │
                           │  Tools: Read, Write, Edit, Bash          │
                           └──────────────────────────────────────────┘
                                              │
                                              ▼
              ┌───────────────────────────────────────────────────────┐
              │                 EXPECTED RESULTS                      │
              │                                                       │
              │  docs/AUDIT_REPORT.md                                 │
              │  ┌────────────────────────────────────────────────┐   │
              │  │ ### 2026-03-27 — Full Audit: src/              │   │
              │  │ ## RESULT: PASS                                │   │
              │  │ QA: 24 tests | 24 passing | 85% coverage       │   │
              │  │ Security: 0 Critical | 1 High | 2 Medium        │   │
              │  │ Gate: [PASS] No critical issues                 │   │
              │  └────────────────────────────────────────────────┘   │
              │                                                       │
              │  docs/QA_REPORT.md     ← QA details                  │
              │  docs/SECURITY_REPORT.md ← Security findings          │
              │  docs/.audit-meta.json ← Machine-readable state       │
              └───────────────────────────────────────────────────────┘
```

---

## Dependencies

| Type | Name | Required | Notes |
|---|---|---|---|
| Command | `/run-audit` | Recommended | Triggers this agent |
| Script | `scripts/track-commit.sh` | For full pipeline | Sets `.audit-needed` flag |
| Script | `scripts/audit-gate.sh` | For session-end gate | Warns on CRITICAL at stop |
| Hook | PostToolUse (Bash) | For track-commit | In `.claude/settings.json` |
| Hook | Stop | For audit-gate | In `.claude/settings.json` |
| File | `docs/QA_REPORT.md` | Yes | Must exist |
| File | `docs/SECURITY_REPORT.md` | Yes | Must exist |
| File | `docs/AUDIT_REPORT.md` | Yes | Must exist |
| File | `docs/.audit-meta.json` | Auto-created | Written by this agent |
| External | `bandit` | Optional | Python static analysis |
| External | `pip-audit` | Optional | Python CVE check |
| External | `npm audit` | Optional | JS CVE check |
| External | `pytest` / `jest` | For test phase | Project test runner |

> **This agent has the most dependencies** — it orchestrates QA + Security + Gate.
> Minimum viable import: agent file + command + the 3 docs/ files.

---

## Import Checklist

When importing into a new project:

- [ ] `catalog/agents/qa-security-orchestrator.md` → `.claude/agents/`
- [ ] `catalog/agents/qa-test-writer.md` → `.claude/agents/` *(QA phase)*
- [ ] `catalog/agents/security-auditor.md` → `.claude/agents/` *(Security phase)*
- [ ] `catalog/commands/run-audit.md` → `.claude/commands/`
- [ ] `catalog/commands/run-qa.md` → `.claude/commands/`
- [ ] `catalog/commands/security-audit.md` → `.claude/commands/`
- [ ] `scripts/track-commit.sh` → `scripts/`
- [ ] `scripts/audit-gate.sh` → `scripts/`
- [ ] Hook entries in `.claude/settings.json`
- [ ] Create `docs/QA_REPORT.md`, `docs/SECURITY_REPORT.md`, `docs/AUDIT_REPORT.md`
- [ ] Update `PROJECT_ROOT` paths in the scripts
- [ ] *(Optional)* `pip install bandit pip-audit`
