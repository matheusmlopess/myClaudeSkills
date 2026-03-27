# source: implement.ai
Run a full combined QA + security audit on the target scope.

Target: $ARGUMENTS

Use the qa-security-orchestrator agent to:
1. Run the full test suite and write tests for any untested code
2. Perform OWASP Top 10 security review + dependency CVE scan + secret detection
3. Aggregate results into docs/AUDIT_REPORT.md with a PASS/FAIL gate
4. Update docs/.audit-meta.json with audit state (used by the session-end gate)

If no target is provided, audit the entire project source.

After the agent finishes, report:
- Overall result: PASS or FAIL
- If FAIL: list every CRITICAL finding and every failing test
- If PASS with warnings: list HIGH findings and coverage gaps
- Remind the user to resolve CRITICAL findings before pushing
