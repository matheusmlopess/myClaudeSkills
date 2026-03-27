Scan all repos under ~/repo/ and update the skills catalog, then refresh the dependency map.

Steps:
1. Run `bash scripts/scan-repos.sh` to discover and copy all skills from every repo under /home/magooo/repo/ (excluding myClaudeSkills itself)
2. Run `bash scripts/check-deps.sh` to regenerate catalog/DEPENDENCIES.md

After both scripts complete, report:
- How many repos were scanned
- How many files were added (new) vs updated (changed) vs skipped (unchanged)
- Any errors or unreachable paths
- The full updated catalog/INDEX.md table
- The updated dependency summary table from catalog/DEPENDENCIES.md
