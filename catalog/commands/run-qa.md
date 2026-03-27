# source: implement.ai
Run a full QA and test suite on the specified file or directory.

Target: $ARGUMENTS

Use the qa-test-writer agent to:
1. Read and analyze all source files in the target
2. Write comprehensive tests (unit, edge cases, error handling, integration where applicable)
3. Execute the tests and report results
4. Append a QA summary to docs/QA_REPORT.md

If no target is provided, run QA on the entire project source (excluding docs/, scripts/, and .claude/).

After the agent finishes, summarize:
- How many tests were written
- How many pass / fail
- Any gaps in coverage
- Next recommended QA actions
