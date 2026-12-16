Scan the allowlisted public repos and update the skills catalog, then refresh the dependency map.

Steps:
1. Run `bash scripts/check-self.sh --sync` — detect and sync any local changes to .claude/agents/ or .claude/commands/ into catalog/
2. Run `bash scripts/scan-repos.sh` — copy skills from the repos in `scripts/scan-allowlist.txt` that are public on GitHub. Never copy from other folders
3. Run `bash scripts/check-deps.sh` — regenerate catalog/DEPENDENCIES.md

After all three complete, report:
- Any local definition files that were synced to catalog/ (from check-self.sh)
- How many external files were added (new) vs updated (changed) vs skipped (unchanged)
- Any errors or unreachable paths
- The full updated catalog/INDEX.md table
- The dependency summary table from catalog/DEPENDENCIES.md
