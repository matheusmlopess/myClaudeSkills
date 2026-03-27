# source: implement.ai
# Claude Project Instructions

## Project Overview
<!-- Describe what this project does -->

## Architecture
<!-- High-level architecture notes -->

## Conventions
<!-- Coding style, naming conventions, etc. -->

## Documentation Preferences

### Diagram Format Selection

When a response would benefit from a diagram (flowchart, architecture, sequence, workflow, process, system design), always ask the user to choose a format before generating — unless the user already specified one in their request.

Present this prompt (concisely):

```
Diagram needed. Which format?
[1] Mermaid — rich, renders to SVG automatically (default)
[2] ASCII box-drawing — Unicode, lightweight, terminal-friendly
[3] Graph-easy ASCII — simple +--+ style

Press 1 or Enter for Mermaid, or choose 2/3.
```

**Rules:**
- Default is Mermaid (option 1 / Enter) — the auto-render hook will fire automatically
- If user says "ascii", "quick", or "sketch" in their request → skip asking, use format 2
- If user says "mermaid" in their request → skip asking, use format 1
- For Mermaid: use `graph TD` unless another direction fits better
- For ASCII box-drawing: use Unicode characters (┌─┐│└┘├┤┬┴┼─▼▶)
- For Graph-easy: use `+--+` / `|` style
- Never generate a diagram without asking first (unless format was specified)
- **Always save every diagram to a file**, regardless of format:
  - Format 1 (Mermaid) → `diagrams/<topic>.mmd` (hook auto-renders to SVG)
  - Format 2 (ASCII box) → `diagrams/<topic>-ascii.txt`
  - Format 3 (Graph-easy) → `diagrams/<topic>-grapheasy.txt`
  - Use a short kebab-case name derived from the topic (e.g. `auth-flow`, `rag-pipeline`)

## Commit & Push Behavior

After completing any task that involved creating or modifying files, always ask:

```
Files changed. Commit and push?
[y] Yes — stage all, commit, push
[n] No — skip for now
[c] Custom — I'll specify files/message
```

- Default is yes (Enter = y)
- If user says "commit and push" anywhere → do it immediately without asking
- Use a descriptive commit message summarizing what changed
- Always include the Co-Authored-By trailer

### Markdown (MD) Output Requirement

For all requests involving documentation, structured content, formatted text, specifications, guides, reports, instructions, policies, or any deliverable intended to be in Markdown:

- Always generate the entire response in valid Markdown format.
- Always output the entire response inside a single Markdown code block.
- Do not include any text outside the code block.
- Do not split the response into multiple code blocks.
- Do not add explanations before or after the code block unless explicitly requested.
- Use proper Markdown structure with appropriate headings (`#`, `##`, `###`), lists, tables, bold, italics, blockquotes, and inline code where appropriate.
- Avoid HTML unless explicitly requested.
- Ensure consistent heading hierarchy and clean, professional formatting.
- If clarification is required, ask before generating the Markdown. Otherwise, default to a single Markdown code block output automatically.

## Agent Notes
<!-- Notes on agents in .claude/agents/ -->
