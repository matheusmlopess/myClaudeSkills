#!/bin/bash
# check-deps.sh — Scans catalog agents and maps their dependencies
# Generates catalog/DEPENDENCIES.md
# Usage: bash scripts/check-deps.sh

set -euo pipefail

CATALOG="/home/magooo/repo/myClaudeSkills/catalog"
AGENTS_DIR="$CATALOG/agents"
COMMANDS_DIR="$CATALOG/commands"
SCRIPTS_DIR="/home/magooo/repo/myClaudeSkills/scripts"
OUTPUT="$CATALOG/DEPENDENCIES.md"

# Known external tools to detect
EXTERNAL_TOOLS="bandit pip-audit safety npm pytest jest vitest mmdc claude gh git python3"

# Known scripts in the repo
KNOWN_SCRIPTS="document-change.sh render-mermaid.sh track-commit.sh audit-gate.sh scan-repos.sh check-deps.sh"

echo "Scanning agent dependencies..."

{
  echo "# Agent Dependency Map"
  echo ""
  echo "_Generated: $(date '+%Y-%m-%d %H:%M')_"
  echo ""
  echo "Use this map to know exactly what to copy when importing an agent into a new project."
  echo ""
  echo "---"
  echo ""

  for agent_file in "$AGENTS_DIR"/*.md; do
    # Skip README files
    [[ "$(basename "$agent_file")" == README-* ]] && continue
    [ -f "$agent_file" ] || continue

    agent_name=$(basename "$agent_file" .md)
    echo "Processing: $agent_name" >&2

    echo "## \`$agent_name\`"
    echo ""

    # Extract description from frontmatter
    desc=$(grep -m1 "^description:" "$agent_file" | sed 's/description: *//' | sed 's/^"//;s/"$//' || echo "")
    [ -n "$desc" ] && echo "> $desc" && echo ""

    # Extract model
    model=$(grep -m1 "^model:" "$agent_file" | sed 's/model: *//' || echo "unknown")
    echo "**Model:** \`$model\`"
    echo ""

    # Extract tools from frontmatter
    tools=$(grep -m1 "^tools:" "$agent_file" | sed 's/tools: *//' || echo "")
    if [ -n "$tools" ]; then
      echo "**Claude Tools:** \`$tools\`"
      echo ""
    fi

    # Detect referenced commands — only match known catalog commands
    referenced_commands=""
    for cmd_file in "$COMMANDS_DIR"/*.md; do
      [ -f "$cmd_file" ] || continue
      cmd_name=$(basename "$cmd_file" .md)
      if grep -q "/$cmd_name" "$agent_file" 2>/dev/null; then
        referenced_commands="$referenced_commands /$cmd_name"
      fi
    done

    # Detect referenced scripts (.sh files)
    referenced_scripts=""
    for script in $KNOWN_SCRIPTS; do
      if grep -q "$script" "$agent_file" 2>/dev/null; then
        referenced_scripts="$referenced_scripts $script"
      fi
    done

    # Detect referenced agents (other agent names)
    referenced_agents=""
    for other_agent_file in "$AGENTS_DIR"/*.md; do
      [[ "$(basename "$other_agent_file")" == README-* ]] && continue
      other_name=$(basename "$other_agent_file" .md)
      [ "$other_name" = "$agent_name" ] && continue
      if grep -q "$other_name" "$agent_file" 2>/dev/null; then
        referenced_agents="$referenced_agents $other_name"
      fi
    done

    # Detect external tool dependencies
    detected_tools=""
    for tool in $EXTERNAL_TOOLS; do
      if grep -q "\b$tool\b" "$agent_file" 2>/dev/null; then
        detected_tools="$detected_tools $tool"
      fi
    done

    # Detect required output files / docs
    required_files=$(grep -oE 'docs/[A-Z_]+\.md|docs/\.[a-z-]+\.json|tests/' "$agent_file" 2>/dev/null | sort -u || true)

    # Output dependency table
    has_deps=false

    if [ -n "$referenced_commands" ]; then
      has_deps=true
      echo "### Commands needed"
      echo ""
      for cmd in $referenced_commands; do
        cmd_file="$COMMANDS_DIR/${cmd#/}.md"
        if [ -f "$cmd_file" ]; then
          echo "- \`$cmd\` ✓ in catalog → \`catalog/commands/${cmd#/}.md\`"
        else
          echo "- \`$cmd\` ⚠ not found in catalog"
        fi
      done
      echo ""
    fi

    if [ -n "$referenced_agents" ]; then
      has_deps=true
      echo "### Agent dependencies"
      echo ""
      for dep_agent in $referenced_agents; do
        dep_file="$AGENTS_DIR/${dep_agent}.md"
        if [ -f "$dep_file" ]; then
          echo "- \`$dep_agent\` ✓ in catalog → \`catalog/agents/${dep_agent}.md\`"
        else
          echo "- \`$dep_agent\` ⚠ not found in catalog"
        fi
      done
      echo ""
    fi

    if [ -n "$referenced_scripts" ]; then
      has_deps=true
      echo "### Scripts needed"
      echo ""
      for script in $referenced_scripts; do
        script_path="$SCRIPTS_DIR/$script"
        if [ -f "$script_path" ]; then
          echo "- \`$script\` ✓ → \`scripts/$script\`"
        else
          echo "- \`$script\` ⚠ not found in scripts/"
        fi
      done
      echo ""
    fi

    if [ -n "$detected_tools" ]; then
      has_deps=true
      echo "### External tools"
      echo ""
      for tool in $detected_tools; do
        case "$tool" in
          bandit)       echo "- \`bandit\` — \`pip install bandit\`" ;;
          pip-audit)    echo "- \`pip-audit\` — \`pip install pip-audit\`" ;;
          safety)       echo "- \`safety\` — \`pip install safety\`" ;;
          pytest)       echo "- \`pytest\` — \`pip install pytest\`" ;;
          jest)         echo "- \`jest\` — \`npm install --save-dev jest\`" ;;
          vitest)       echo "- \`vitest\` — \`npm install --save-dev vitest\`" ;;
          mmdc)         echo "- \`mmdc\` — \`npm install -g @mermaid-js/mermaid-cli\`" ;;
          claude)       echo "- \`claude\` CLI — Claude Code must be installed" ;;
          npm)          echo "- \`npm\` — Node.js / npm" ;;
          git)          echo "- \`git\` — standard git" ;;
          python3)      echo "- \`python3\` — Python 3.x" ;;
          gh)           echo "- \`gh\` — \`brew install gh\` / GitHub CLI" ;;
          *)            echo "- \`$tool\`" ;;
        esac
      done
      echo ""
    fi

    if [ -n "$required_files" ]; then
      has_deps=true
      echo "### Required files / folders"
      echo ""
      for f in $required_files; do
        echo "- \`$f\` — must exist in target project"
      done
      echo ""
    fi

    if [ "$has_deps" = false ]; then
      echo "_No external dependencies detected — self-contained agent._"
      echo ""
    fi

    # Import checklist
    readme_file="$AGENTS_DIR/README-${agent_name}.md"
    if [ -f "$readme_file" ]; then
      echo "📖 See [README-${agent_name}.md](agents/README-${agent_name}.md) for full import checklist."
    fi

    echo ""
    echo "---"
    echo ""
  done

  echo "## Dependency Summary Table"
  echo ""
  echo "| Agent | Commands | Scripts | Agents | Ext Tools | Self-contained |"
  echo "|---|---|---|---|---|---|"

  for agent_file in "$AGENTS_DIR"/*.md; do
    [[ "$(basename "$agent_file")" == README-* ]] && continue
    [ -f "$agent_file" ] || continue
    agent_name=$(basename "$agent_file" .md)

    cmd_count=0
    for cmd_file in "$COMMANDS_DIR"/*.md; do
      [ -f "$cmd_file" ] || continue
      cmd_name=$(basename "$cmd_file" .md)
      grep -q "/$cmd_name" "$agent_file" 2>/dev/null && cmd_count=$((cmd_count + 1)) || true
    done
    script_count=0
    for script in $KNOWN_SCRIPTS; do
      grep -q "$script" "$agent_file" 2>/dev/null && script_count=$((script_count + 1)) || true
    done
    agent_dep_count=0
    for other_agent_file in "$AGENTS_DIR"/*.md; do
      [[ "$(basename "$other_agent_file")" == README-* ]] && continue
      other_name=$(basename "$other_agent_file" .md)
      [ "$other_name" = "$agent_name" ] && continue
      grep -q "$other_name" "$agent_file" 2>/dev/null && agent_dep_count=$((agent_dep_count + 1)) || true
    done
    tool_count=0
    for tool in $EXTERNAL_TOOLS; do
      grep -q "\b$tool\b" "$agent_file" 2>/dev/null && tool_count=$((tool_count + 1)) || true
    done

    total=$((cmd_count + script_count + agent_dep_count + tool_count))
    self_contained="✓"
    [ "$total" -gt 0 ] && self_contained="✗ ($total deps)"

    echo "| \`$agent_name\` | $cmd_count | $script_count | $agent_dep_count | $tool_count | $self_contained |"
  done

} > "$OUTPUT"

echo "✓ Dependency map written to: $OUTPUT"
echo ""
count=$(grep -c "^## \`" "$OUTPUT" || true)
echo "  Agents analyzed: $count"
