# Agent: qa-test-writer

Writes comprehensive unit, edge-case, and integration tests for any source file or directory,
then runs them and appends a coverage report to `docs/QA_REPORT.md`.

---

## Flow Diagram

```
TRIGGER                    SKILLS                        EXPECTED RESULTS
───────────────────────────────────────────────────────────────────────────

┌──────────────────────┐   ┌──────────────────────────┐  ┌──────────────────────┐
│  /run-qa [target]    │   │                          │  │  tests/              │
│  "write tests"       │   │    qa-test-writer        │  │  └── test_auth.py    │
│  "add test coverage" │──▶│    model: sonnet          │  │  └── test_utils.py   │
│  "QA this"           │   │                          │  │                      │
│  "run tests"         │   │  1. Detect language &    │  │  docs/QA_REPORT.md   │
│                      │   │     test framework       │──▶                      │
│                      │   │  2. Analyze all funcs    │  │  ### 2026-03-27      │
│                      │   │  3. Plan test cases      │  │  Functions: 8/10     │
│                      │   │  4. Write test files     │  │  Tests: 24 written   │
│                      │   │  5. Run test suite       │  │  Passing: 23         │
│                      │   │  6. Report results       │  │  Failing: 1          │
│                      │   │                          │  │  Gaps: edge cases    │
│                      │   │  Tools: Read, Write,     │  │                      │
│                      │   │  Edit, Bash              │  └──────────────────────┘
└──────────────────────┘   └──────────────────────────┘

Example:
  User: "/run-qa src/auth.py"
  → Agent reads: auth.py (finds 5 functions)
  → Agent detects: Python project, pytest setup
  → Agent plans: 15 test cases (happy path + edge cases + errors)
  → Agent writes: tests/test_auth.py
  → Agent runs: pytest tests/test_auth.py
  → Agent appends: QA report entry (15/15 passing)
```

---

## Dependencies

| Type | Name | Required | Notes |
|---|---|---|---|
| Command | `/run-qa` | Recommended | Triggers this agent via command |
| File | `docs/QA_REPORT.md` | Yes | Must exist (can be empty header) |
| External | `pytest` | For Python projects | Installed in project env |
| External | `jest` / `vitest` | For JS/TS projects | In node_modules |
| Folder | `tests/` | Yes | Created automatically if missing |

> **No script dependencies.** This agent is self-contained — no hook scripts needed.

---

## Import Checklist

When importing into a new project, also copy:

- [ ] `catalog/agents/qa-test-writer.md` → `.claude/agents/`
- [ ] `catalog/commands/run-qa.md` → `.claude/commands/`
- [ ] Create `docs/QA_REPORT.md` with a header
- [ ] Ensure `pytest` or `jest` is available in the project
