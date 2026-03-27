# source: implement.ai
Scan the target file or directory for Mermaid diagram blocks and render each one to SVG.

Target: $ARGUMENTS

Steps:
1. Find all files containing ```mermaid blocks in the target (or whole project if no target given)
2. For each file, extract every Mermaid block
3. Save each block as a .mmd file and render to diagrams/<filename>-diagram-<index>.svg using mmdc
4. Report which diagrams were created, their paths, and any that failed to render

If a diagram fails, show the offending Mermaid syntax and the error so it can be fixed.

After rendering, list all SVG files now in the diagrams/ folder.
