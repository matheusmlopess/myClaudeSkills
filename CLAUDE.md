# myClaudeSkills — Skills Catalog

This repo is a **living catalog** of reusable Claude Code skills: agents, slash commands, CLAUDE.md snippets, hooks, and scripts — collected from all projects under `~/repo/`.

## On Session Open

**Every time Claude Code is opened in this repo, immediately run:**

1. `bash scripts/scan-repos.sh` — collect skills from all repos under `~/repo/`
2. `bash scripts/check-deps.sh` — refresh the dependency map
3. Report: how many files were found, what's new, what was updated
4. Show the summary table from `catalog/INDEX.md`
5. If any agent has **missing or unresolved dependencies**, surface a warning

Do this automatically — do not wait for the user to ask. This keeps the catalog and dependency map fresh.

## Catalog Structure

```
catalog/
├── agents/        — Reusable Claude subagents (.md files with frontmatter)
├── commands/      — Slash commands (/command-name.md files)
├── claude-md/     — CLAUDE.md files from each project (full copies)
└── INDEX.md       — Auto-generated index of all cataloged skills
```

Each file has a `# source: <repo-name>` comment at the top indicating its origin.
If two repos share a filename, the copy is prefixed: `reponame--filename.md`.

## Importing Skills Into Another Project

Use `/import-skills <target-repo-path>` to interactively pick skills from the catalog and copy them into another project's `.claude/` folder.

## Available Commands

| Command | What it does |
|---|---|
| `/scan-catalog` | Re-scan all repos and update the catalog |
| `/import-skills <path>` | Import selected skills into a target project |

## Diagram Format Selection

When a response would benefit from a diagram, ask the user to choose:

```
Diagram needed. Which format?
[1] Mermaid — rich, renders to SVG automatically (default)
[2] ASCII box-drawing — Unicode, lightweight, terminal-friendly
[3] Graph-easy ASCII — simple +--+ style
```

- Default is Mermaid (option 1 / Enter)
- If user says "ascii" → use format 2; if "mermaid" → use format 1
- Always save diagrams: Mermaid → `diagrams/<topic>.mmd`, ASCII → `diagrams/<topic>-ascii.txt`

## Commit & Push Behavior

After completing any task that modified files, ask:
```
Files changed. Commit and push?  [y] Yes  [n] No  [c] Custom
```
Default is yes (Enter = y). Always include the Co-Authored-By trailer.

## Conventions

- Never edit files inside `catalog/` manually — managed by the scanner
- To add a new skill: add it to the source project's `.claude/` folder, then `/scan-catalog`
- `catalog/INDEX.md` is always auto-generated — do not edit directly
