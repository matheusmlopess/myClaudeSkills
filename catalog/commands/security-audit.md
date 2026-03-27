# source: implement.ai
Run a full security audit on the specified file or directory.

Target: $ARGUMENTS

Use the security-auditor agent to:
1. Read and enumerate all source files in the target
2. Run available static analysis tools (bandit, pip-audit, npm audit)
3. Manually review for OWASP Top 10 vulnerabilities, hardcoded secrets, and insecure patterns
4. Check all dependencies for known CVEs
5. Write a full findings report to docs/SECURITY_REPORT.md

If no target is provided, audit the entire project.

After the agent finishes, summarize:
- Total findings by severity (Critical / High / Medium / Low / Info)
- Top 3 most urgent issues to fix
- Whether any hardcoded secrets or vulnerable dependencies were found
