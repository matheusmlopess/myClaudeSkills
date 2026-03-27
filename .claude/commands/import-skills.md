Import selected skills from the catalog into a target project, with full dependency resolution.

Target project path: $ARGUMENTS

Steps:

1. **Validate target** — Check that $ARGUMENTS is a valid directory. If missing or invalid, ask the user for the path.

2. **Load dependency map** — Read `catalog/DEPENDENCIES.md`. If it doesn't exist or is older than 1 hour, run `bash scripts/check-deps.sh` first to regenerate it.

3. **Show catalog with dependency info** — Read `catalog/INDEX.md` and present skills grouped by type, with dependency counts:
   ```
   AGENTS available:
   [1] project-documenter        — Maintains DEVLOG.md from git diffs       (1 dep)
   [2] qa-test-writer             — Writes tests and QA reports              (3 deps)
   [3] security-auditor           — OWASP security audit                     (4 deps)
   [4] qa-security-orchestrator   — Combined QA+security pipeline            (10 deps)

   COMMANDS available:
   [5] /run-qa                    — Run full QA test suite
   [6] /security-audit            — Run security audit
   [7] /run-audit                 — Combined QA + security audit
   [8] /render-mermaid            — Render Mermaid diagrams to SVG
   [9] /diagram                   — Generate and save a diagram

   CLAUDE.md SNIPPETS available:
   [10] implement.ai.md           — Full CLAUDE.md from implement.ai
   ```

4. **Ask the user** which items to import (by number, comma-separated, or "all").

5. **Resolve dependencies** — For each selected agent, read its entry in `catalog/DEPENDENCIES.md` and `catalog/agents/README-<agent>.md` to build a complete dependency list. Then show:

   ```
   ┌──────────────────────────────────────────────────────────┐
   │  Import Plan for: qa-security-orchestrator               │
   ├──────────────────────────────────────────────────────────┤
   │  AGENTS (3):                                             │
   │    ✓ qa-security-orchestrator.md                         │
   │    ✓ qa-test-writer.md          (required dependency)    │
   │    ✓ security-auditor.md        (required dependency)    │
   │                                                          │
   │  COMMANDS (3):                                           │
   │    ✓ run-audit.md                                        │
   │    ✓ run-qa.md                  (required dependency)    │
   │    ✓ security-audit.md          (required dependency)    │
   │                                                          │
   │  SCRIPTS (2):                                            │
   │    ✓ scripts/track-commit.sh                             │
   │    ✓ scripts/audit-gate.sh                               │
   │                                                          │
   │  DOCS FOLDERS TO CREATE (4):                             │
   │    + docs/QA_REPORT.md                                   │
   │    + docs/SECURITY_REPORT.md                             │
   │    + docs/AUDIT_REPORT.md                                │
   │    + docs/.audit-meta.json                               │
   │                                                          │
   │  EXTERNAL TOOLS NEEDED:                                  │
   │    ⚠ bandit         → pip install bandit                 │
   │    ⚠ pip-audit      → pip install pip-audit              │
   │    ⚠ pytest         → pip install pytest                 │
   │                                                          │
   │  HOOKS (.claude/settings.json):                          │
   │    + PostToolUse (Bash) → track-commit.sh                │
   │    + Stop               → audit-gate.sh                  │
   └──────────────────────────────────────────────────────────┘
   Proceed with this import? [y/n]
   ```

6. **Execute import** on confirmation:
   - Create `<target>/.claude/agents/` and `<target>/.claude/commands/` if missing
   - Copy agent files → strip `# source:` line before writing
   - Copy command files → strip `# source:` line before writing
   - Copy script files → update `PROJECT_ROOT` path to the target directory
   - Create empty doc files with headers (never overwrite existing)
   - Create or merge `.claude/settings.json` hooks (merge if file already exists)

7. **Confirm** — Show a summary of every file written and its destination path.

Rules:
- Never overwrite an existing file without asking first
- Always strip the `# source:` comment when writing to target (it's catalog metadata)
- When copying scripts, replace the PROJECT_ROOT path: `sed "s|/home/magooo/repo/myClaudeSkills|<target>|g"`
- If the target already has a `.claude/settings.json`, merge hooks rather than replace
- Always include all transitive dependencies — do not leave the user with a broken partial import
