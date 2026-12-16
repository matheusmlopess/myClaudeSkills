# myClaudeSkills — Claude Code Skills Catalog

A **living catalog** of reusable Claude Code skills: agents, slash commands, hooks, and scripts.
Collected automatically from the public projects in `scripts/scan-allowlist.txt` and ready to import into any new project.

---

## How It Works

```
┌──────────────────────────────────────────────────────────────────────────┐
│                        myClaudeSkills Catalog                            │
│                                                                          │
│   ~/repo/implement.ai          ~/repo/wsl_setup      ~/repo/other...    │
│         │                            │                      │           │
│         └──────────────┬─────────────┘                      │           │
│                        ▼                                     │           │
│               scripts/scan-repos.sh  ◀───────────────────────           │
│                        │                                                 │
│                        ▼                                                 │
│   ┌────────────────────────────────────────────────────────┐            │
│   │  catalog/                                              │            │
│   │    agents/     ← all discovered agents                 │            │
│   │    commands/   ← all discovered commands               │            │
│   │    claude-md/  ← CLAUDE.md snapshots per repo          │            │
│   │    INDEX.md    ← auto-generated index                  │            │
│   │    DEPENDENCIES.md ← dependency map per agent          │            │
│   └────────────────────────────────────────────────────────┘            │
│                        │                                                 │
│                        ▼                                                 │
│                /import-skills <target>                                   │
│                        │                                                 │
│                        ▼                                                 │
│              ~/repo/new-project/.claude/                                 │
└──────────────────────────────────────────────────────────────────────────┘
```

---

## Quick Start

### On session open
Claude automatically scans the allowlisted public repos and refreshes the catalog. No action needed.

### Manually refresh the catalog
```
/scan-catalog
```

### Import skills into a new project
```
/import-skills /home/magooo/repo/my-new-project
```
Claude will show all available agents and commands, their **dependencies**, and copy your selection into the target project's `.claude/` folder.

### Check what dependencies an agent needs
```
bash scripts/check-deps.sh
```
Generates `catalog/DEPENDENCIES.md` — a full map of every agent and what it requires.

---

## Catalog Structure

```
catalog/
├── agents/                    ← Agent .md files (with # source: comment)
│   ├── project-documenter.md
│   ├── qa-test-writer.md
│   ├── security-auditor.md
│   ├── qa-security-orchestrator.md
│   └── README-*.md            ← Per-agent README with flow diagram
├── commands/                  ← Slash command .md files
│   ├── run-qa.md
│   ├── security-audit.md
│   ├── run-audit.md
│   ├── render-mermaid.md
│   └── diagram.md
├── claude-md/                 ← Full CLAUDE.md snapshots per repo
│   ├── implement.ai.md
│   └── wsl_setup.md
├── INDEX.md                   ← Auto-generated catalog index
└── DEPENDENCIES.md            ← Auto-generated dependency map
```

---

## Available Skills

### Agents

| Agent | Trigger | Output |
|---|---|---|
| `project-documenter` | "document changes" / file edit hook | `docs/DEVLOG.md` |
| `qa-test-writer` | `/run-qa` / "write tests" | `tests/`, `docs/QA_REPORT.md` |
| `security-auditor` | `/security-audit` / "audit security" | `docs/SECURITY_REPORT.md` |
| `qa-security-orchestrator` | `/run-audit` / "full audit" | `docs/AUDIT_REPORT.md` (PASS/FAIL) |
| `catalog-scanner` | session open / `/scan-catalog` | `catalog/INDEX.md` |

### Commands

| Command | Invokes | Purpose |
|---|---|---|
| `/run-qa [target]` | `qa-test-writer` | Write and run tests |
| `/security-audit [target]` | `security-auditor` | OWASP security scan |
| `/run-audit [target]` | `qa-security-orchestrator` | Full QA + security pipeline |
| `/scan-catalog` | `catalog-scanner` | Refresh this catalog |
| `/import-skills <path>` | — | Copy skills into another project |
| `/render-mermaid [target]` | — | Render Mermaid blocks to SVG |
| `/diagram <topic>` | — | Generate and save a diagram |

### Hook Scripts

| Script | Hook | Trigger | Purpose |
|---|---|---|---|
| `document-change.sh` | PostToolUse | Edit/Write/MultiEdit | Auto-generate DEVLOG entries |
| `render-mermaid.sh` | PostToolUse | Edit/Write/MultiEdit | Auto-render Mermaid to SVG |
| `track-commit.sh` | PostToolUse | Bash | Flag when commit happens |
| `audit-gate.sh` | Stop | Session end | Warn on CRITICAL findings |

### Catalog Maintenance Scripts

| Script | Usage | Purpose |
|---|---|---|
| `scripts/scan-repos.sh` | session open / `/scan-catalog` | Copy skills from the public repos in `scripts/scan-allowlist.txt` into `catalog/` (skips every repo GitHub does not confirm as public) |
| `scripts/check-self.sh` | session open / `/scan-catalog` | Detect in-repo changes to `.claude/` or `scripts/` not yet synced to `catalog/` |
| `scripts/check-self.sh --sync` | on prompt | Sync detected local changes into `catalog/` and re-run dep check |
| `scripts/check-deps.sh` | session open / `/scan-catalog` | Analyze all catalog agents for dependencies; generate `catalog/DEPENDENCIES.md` |

---

## Dependency System

Every agent has known dependencies. Before importing, `check-deps.sh` reveals what each agent requires so you can import everything it needs in one step.

See `catalog/DEPENDENCIES.md` for the full map.
See `catalog/agents/README-<agent>.md` for per-agent flow diagrams.

---

## Adding New Skills

1. Add your agent to any project's `.claude/agents/` folder
2. Run `/scan-catalog` — it will be picked up automatically
3. The dependency scanner will analyze it on the next run

---

## File Conventions

- All catalog files have a `# source: <reponame>` comment as line 1
- Conflicting filenames (same name, different repo) are prefixed: `reponame--filename.md`
- Never edit `catalog/` files directly — they are overwritten on next scan
