# Agent Dependency Map

_Generated: 2026-03-27 13:27_

Use this map to know exactly what to copy when importing an agent into a new project.

---

## `project-documenter`

> Use this agent to document recent project changes, summarize work sessions, and maintain DEVLOG.md. Invoke when asked to "document changes", "log this", or "update the devlog".

**Model:** `haiku`

**Claude Tools:** `Read, Bash`

### External tools

- `git` — standard git

### Required files / folders

- `docs/DEVLOG.md` — must exist in target project

📖 See [README-project-documenter.md](agents/README-project-documenter.md) for full import checklist.

---

## `qa-security-orchestrator`

> Use this agent to run a full combined QA + security audit. Invoke when asked to "run full audit", "audit the project", "check quality and security", or via /run-audit. Produces a single gated AUDIT_REPORT.md and blocks on CRITICAL findings.

**Model:** `sonnet`

**Claude Tools:** `Read, Write, Edit, Bash`

### Commands needed

- `/run-audit` ✓ in catalog → `catalog/commands/run-audit.md`

### External tools

- `bandit` — `pip install bandit`
- `pip-audit` — `pip install pip-audit`
- `safety` — `pip install safety`
- `npm` — Node.js / npm
- `pytest` — `pip install pytest`
- `jest` — `npm install --save-dev jest`
- `vitest` — `npm install --save-dev vitest`
- `claude` CLI — Claude Code must be installed
- `git` — standard git

### Required files / folders

- `docs/.audit-meta.json` — must exist in target project
- `docs/AUDIT_REPORT.md` — must exist in target project
- `docs/QA_REPORT.md` — must exist in target project
- `docs/SECURITY_REPORT.md` — must exist in target project
- `tests/` — must exist in target project

📖 See [README-qa-security-orchestrator.md](agents/README-qa-security-orchestrator.md) for full import checklist.

---

## `qa-test-writer`

> Use this agent to write unit tests, integration tests, and perform full QA review on source files. Invoke when asked to "write tests", "add test coverage", "QA this", "run tests", or "review code quality".

**Model:** `sonnet`

**Claude Tools:** `Read, Write, Edit, Bash`

### External tools

- `pytest` — `pip install pytest`
- `jest` — `npm install --save-dev jest`
- `vitest` — `npm install --save-dev vitest`

### Required files / folders

- `docs/QA_REPORT.md` — must exist in target project
- `tests/` — must exist in target project

📖 See [README-qa-test-writer.md](agents/README-qa-test-writer.md) for full import checklist.

---

## `security-auditor`

> Use this agent to perform security audits on source code. Invoke when asked to "audit security", "check for vulnerabilities", "security review", "scan for issues", or "check dependencies".

**Model:** `sonnet`

**Claude Tools:** `Read, Bash, Write`

### External tools

- `bandit` — `pip install bandit`
- `pip-audit` — `pip install pip-audit`
- `safety` — `pip install safety`
- `npm` — Node.js / npm

### Required files / folders

- `docs/SECURITY_REPORT.md` — must exist in target project

📖 See [README-security-auditor.md](agents/README-security-auditor.md) for full import checklist.

---

## Dependency Summary Table

| Agent | Commands | Scripts | Agents | Ext Tools | Self-contained |
|---|---|---|---|---|---|
| `project-documenter` | 0 | 0 | 0 | 1 | ✗ (1 deps) |
| `qa-security-orchestrator` | 1 | 0 | 0 | 9 | ✗ (10 deps) |
| `qa-test-writer` | 0 | 0 | 0 | 3 | ✗ (3 deps) |
| `security-auditor` | 0 | 0 | 0 | 4 | ✗ (4 deps) |
