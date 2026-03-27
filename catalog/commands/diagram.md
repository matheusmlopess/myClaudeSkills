# source: implement.ai
Generate a diagram for the given topic or concept and save it to a file.

Topic: $ARGUMENTS

Step 1 — Ask the user which format they want:

```
Diagram needed. Which format?
[1] Mermaid — rich, renders to SVG automatically (default)
[2] ASCII box-drawing — Unicode, lightweight, terminal-friendly
[3] Graph-easy ASCII — simple +--+ style

Press 1 or Enter for Mermaid, or choose 2/3.
```

Step 2 — Wait for the user's response.

Step 3 — Derive a short kebab-case filename from the topic (e.g. "auth flow" → "auth-flow").

Step 4 — Generate the diagram and save to file:
- Format 1 (Mermaid): write to `diagrams/<name>.mmd` — the render hook produces the SVG automatically
- Format 2 (ASCII box): write to `diagrams/<name>-ascii.txt` using Unicode box characters (┌─┐│└┘▼▶├┤┬┴)
- Format 3 (Graph-easy): write to `diagrams/<name>-grapheasy.txt` using +--+ / | style

Step 5 — Display the diagram inline (even for saved formats) so the user can see it immediately.

Step 6 — Confirm the file was saved and its path.

If the user already specified "mermaid" or "ascii" in their request, skip Step 1 and go straight to Step 3.
