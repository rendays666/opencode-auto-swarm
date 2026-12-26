#!/bin/sh
set -eu

CONFIG_DIR="${OPENCODE_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/opencode}"
AGENTS="$CONFIG_DIR/AGENTS.md"

# Touch AGENTS.md only if it is still ours
if [ -f "$AGENTS" ] && grep -q '^# Global instructions — Auto-Swarm' "$AGENTS"; then
  if [ -f "$AGENTS.bak" ]; then
    mv "$AGENTS.bak" "$AGENTS"
  else
    rm -f "$AGENTS"
  fi
fi

for f in orchestrator fast strong code reviewer; do
  rm -f "$CONFIG_DIR/agents/swarm-$f.md"
done
rm -f "$CONFIG_DIR/commands/swarm.md"
rm -rf "$CONFIG_DIR/skills/auto-swarm"
echo "Auto-Swarm removed. Check $CONFIG_DIR/opencode.jsonc (backup: opencode.jsonc.bak)."
