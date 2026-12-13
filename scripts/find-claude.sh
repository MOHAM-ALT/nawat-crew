# Sourced: sets CLAUDE to the claude program. Who installed only the VS Code extension has it inside the extension, not on PATH.
CLAUDE=${CLAUDE:-$(command -v claude || true)}
if [ -z "$CLAUDE" ]; then
  for editor in .vscode .vscode-insiders .cursor .windsurf .vscode-server; do
    for f in $(ls -dt "$HOME/$editor"/extensions/anthropic.claude-code-*/resources/native-binary/claude* 2>/dev/null); do
      [ -x "$f" ] && { CLAUDE=$f; break 2; }
    done
  done
fi
[ -n "$CLAUDE" ] || { echo "NO CLAUDE PROGRAM: use the Agent tool with the same agent name instead, or install Claude Code (https://claude.com/claude-code)"; exit 3; }
