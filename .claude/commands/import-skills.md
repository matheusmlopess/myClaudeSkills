Import selected skills from the catalog into a target project.

Target project path: $ARGUMENTS

Steps:

1. **Validate target** — Check that $ARGUMENTS is a valid directory. If missing or invalid, ask the user for the path.

2. **Show catalog** — Read catalog/INDEX.md and present the available skills grouped by type:
   ```
   AGENTS available:
   [1] project-documenter   — Maintains DEVLOG.md from git diffs  (implement.ai)
   [2] qa-test-writer        — Writes tests and QA reports          (implement.ai)
   [3] security-auditor      — OWASP security audit                 (implement.ai)
   [4] qa-security-orchestrator — Combined QA+security pipeline     (implement.ai)

   COMMANDS available:
   [5] /run-qa               — Run full QA test suite               (implement.ai)
   [6] /security-audit       — Run security audit                   (implement.ai)
   [7] /run-audit            — Combined QA + security audit         (implement.ai)
   [8] /render-mermaid       — Render Mermaid diagrams to SVG       (implement.ai)
   [9] /diagram              — Generate and save a diagram          (implement.ai)

   CLAUDE.md SNIPPETS available:
   [10] implement.ai.md      — Full CLAUDE.md from implement.ai
   ```

3. **Ask the user** which items to import (by number, comma-separated, or "all").

4. **Create target dirs** if they don't exist:
   - `<target>/.claude/agents/`
   - `<target>/.claude/commands/`

5. **Copy selected files**:
   - Agents → `<target>/.claude/agents/<filename>.md` (strip the `# source:` comment line)
   - Commands → `<target>/.claude/commands/<filename>.md` (strip the `# source:` comment line)
   - CLAUDE.md snippets → show the content and ask if user wants to append to or replace existing `<target>/CLAUDE.md`

6. **If settings.json hooks are needed** — Ask if the user wants to also copy the hooks setup:
   - Copy `scripts/` folder to target
   - Create `.claude/settings.json` with hook paths updated to the target directory

7. **Confirm** — List all files written and their destination paths.

Rules:
- Never overwrite an existing file without asking first
- Strip the `# source:` comment when writing to the target (it's catalog metadata, not needed in projects)
- If the target already has a `.claude/settings.json`, merge hooks rather than overwrite
