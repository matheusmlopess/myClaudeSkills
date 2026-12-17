# Agent: catalog-scanner

Scans the public repos in `scripts/scan-allowlist.txt` and maintains the `myClaudeSkills` catalog —
copying agents, commands, and CLAUDE.md files with source attribution and generating INDEX.md.

---

## Flow Diagram

```
TRIGGER                    SKILLS                        EXPECTED RESULTS
───────────────────────────────────────────────────────────────────────────

┌──────────────────────┐   ┌──────────────────────────┐  ┌──────────────────────┐
│  Session open        │   │                          │  │  catalog/            │
│  (auto via CLAUDE.md)│   │    catalog-scanner       │  │  ├── agents/         │
│                      │──▶│    model: haiku           │  │  │   ├── proj-doc.md │
│  /scan-catalog       │   │                          │  │  │   └── qa-test.md  │
│  "update catalog"    │   │  1. Read the allowlist   │  │  ├── commands/       │
│  "refresh skills"    │   │  2. For each repo:       │  │  │   └── run-qa.md   │
│  "scan repos"        │   │     • .claude/agents/    │──▶  ├── claude-md/      │
│                      │   │     • .claude/commands/  │  │  │   └── impl.ai.md  │
│                      │   │     • CLAUDE.md          │  │  └── INDEX.md        │
│                      │   │  3. Prepend source tag   │  │                      │
│                      │   │  4. Handle conflicts     │  │  Summary:            │
│                      │   │  5. Generate INDEX.md    │  │  Repos: 4            │
│                      │   │                          │  │  Added: 2            │
│                      │   │  Tools: Read, Write,     │  │  Updated: 1          │
│                      │   │  Bash                    │  │  Skipped: 8          │
└──────────────────────┘   └──────────────────────────┘  └──────────────────────┘

Example:
  Public project my-api added to the allowlist, with 2 agents:
  → /scan-catalog triggered
  → Agent finds: my-api/.claude/agents/rate-limiter.md
  → Agent copies: catalog/agents/rate-limiter.md (with # source: my-api)
  → Agent updates: catalog/INDEX.md
  → Report: "Added 1 new agent from my-api"
```

---

## Dependencies

| Type | Name | Required | Notes |
|---|---|---|---|
| Script | `scripts/scan-repos.sh` | Alternative trigger | Shell version of same logic |
| File | `catalog/INDEX.md` | Auto-created | Regenerated every run |
| File | `catalog/DEPENDENCIES.md` | Auto-created | After check-deps.sh runs |

> **This agent is specific to myClaudeSkills** — it should NOT be imported into other projects.
> It only makes sense in the catalog repo itself.

---

## Import Note

**Do not import this agent into other projects.**
It is the catalog management agent — it only functions within `myClaudeSkills`.
