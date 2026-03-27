Scan all repos under ~/repo/ and update the skills catalog.

Use the catalog-scanner agent to:
1. Discover all .claude/agents/, .claude/commands/, and CLAUDE.md files across every repo under /home/magooo/repo/ (excluding myClaudeSkills itself)
2. Copy each file into the appropriate catalog/ subfolder with a # source: comment
3. Handle filename conflicts by prefixing with the repo name
4. Regenerate catalog/INDEX.md

After the scan, report:
- How many repos were scanned
- How many files were added (new) vs updated (changed) vs skipped (unchanged)
- Any errors or unreachable paths
- The full updated catalog/INDEX.md table
