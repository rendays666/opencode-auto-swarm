#!/bin/sh
set -eu

REPO_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
CONFIG_DIR="${OPENCODE_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/opencode}"

echo "Installing OpenCode Auto-Swarm into: $CONFIG_DIR"
mkdir -p "$CONFIG_DIR/agents" "$CONFIG_DIR/commands" "$CONFIG_DIR/skills"

# Back up existing config once
if [ -f "$CONFIG_DIR/opencode.jsonc" ] && [ ! -f "$CONFIG_DIR/opencode.jsonc.bak" ]; then
  cp "$CONFIG_DIR/opencode.jsonc" "$CONFIG_DIR/opencode.jsonc.bak"
fi

# Keep the user's own AGENTS.md: back it up on first install only
AGENTS="$CONFIG_DIR/AGENTS.md"
if [ -f "$AGENTS" ] && [ ! -f "$AGENTS.bak" ] && ! grep -q '^# Global instructions — Auto-Swarm' "$AGENTS"; then
  cp "$AGENTS" "$AGENTS.bak"
  echo "Backed up your AGENTS.md to $AGENTS.bak"
fi
cp "$REPO_DIR/config/AGENTS.md" "$AGENTS"
cp "$REPO_DIR/config/agents/"*.md "$CONFIG_DIR/agents/"
cp "$REPO_DIR/config/commands/"*.md "$CONFIG_DIR/commands/"
rm -rf "$CONFIG_DIR/skills/auto-swarm"
cp -R "$REPO_DIR/config/skills/auto-swarm" "$CONFIG_DIR/skills/"

TARGET_CFG="$CONFIG_DIR/opencode.jsonc"

if command -v python3 >/dev/null 2>&1; then
  python3 - "$TARGET_CFG" "$REPO_DIR/config/opencode.jsonc" <<'PY'
import json
import os
import re
import sys

target, template = sys.argv[1], sys.argv[2]

def strip_jsonc(text: str) -> str:
    # Remove // and /* */ comments while preserving strings
    out = []
    i, n = 0, len(text)
    in_str = False
    esc = False
    while i < n:
        c = text[i]
        if in_str:
            out.append(c)
            if esc:
                esc = False
            elif c == '\\':
                esc = True
            elif c == '"':
                in_str = False
            i += 1
            continue
        if c == '"':
            in_str = True
            out.append(c)
            i += 1
        elif c == '/' and i + 1 < n and text[i + 1] == '/':
            i += 2
            while i < n and text[i] not in '\r\n':
                i += 1
        elif c == '/' and i + 1 < n and text[i + 1] == '*':
            i += 2
            while i + 1 < n and not (text[i] == '*' and text[i + 1] == '/'):
                i += 1
            i += 2
        else:
            out.append(c)
            i += 1
    cleaned = ''.join(out)
    # Allow trailing commas before } or ]
    cleaned = re.sub(r',(\s*[}\]])', r'\1', cleaned)
    return cleaned

with open(template, 'r', encoding='utf-8') as f:
    base = json.load(f)

current = {}
if os.path.exists(target):
    with open(target, 'r', encoding='utf-8') as f:
        raw = f.read().strip()
    if raw:
        try:
            current = json.loads(strip_jsonc(raw))
        except Exception as e:
            print(f"Warning: could not parse existing {target}: {e}", file=sys.stderr)
            sys.exit(2)

for key in ("model", "default_agent"):
    if key in base:
        current[key] = base[key]

exp = current.setdefault("experimental", {})
base_exp = base.get("experimental", {})
for key in ("todo", "subagent_depth"):
    if key in base_exp:
        exp[key] = base_exp[key]

with open(target, 'w', encoding='utf-8') as f:
    json.dump(current, f, indent=2, ensure_ascii=False)
    f.write('\n')
PY
  echo "Updated $TARGET_CFG"
else
  if [ ! -f "$TARGET_CFG" ]; then
    cp "$REPO_DIR/config/opencode.jsonc" "$TARGET_CFG"
    echo "Created $TARGET_CFG"
  else
    echo "python3 not found; $TARGET_CFG left unchanged."
    echo "Please set: default_agent=swarm-orchestrator, model=alibaba-token-plan/deepseek-v4.1-flash-1214, experimental.todo=true, experimental.subagent_depth=2"
  fi
fi

echo "Done. New sessions will default to swarm-orchestrator; AGENTS.md rules apply live."
