#!/usr/bin/env bash

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
TARGET_CLAUDE_MD="$CLAUDE_DIR/CLAUDE.md"
TARGET_SETTINGS="$CLAUDE_DIR/settings.json"

echo "Installing wtfClaude config..."

# 确保 ~/.claude 目录存在
mkdir -p "$CLAUDE_DIR"

# 检查 JSON 合并工具
HAS_NODE=false
HAS_PYTHON=false
command -v node &>/dev/null && HAS_NODE=true
command -v python3 &>/dev/null && HAS_PYTHON=true

# ── CLAUDE.md ──────────────────────────────────────────────
if [ ! -f "$TARGET_CLAUDE_MD" ]; then
  cp "$SCRIPT_DIR/CLAUDE.md" "$TARGET_CLAUDE_MD"
  echo "✓ Created ~/.claude/CLAUDE.md"
else
  echo ""
  echo "~/.claude/CLAUDE.md already exists."
  echo "Options:"
  echo "  1) Overwrite with wtfClaude version"
  echo "  2) Append wtfClaude content to existing file"
  echo "  3) Skip"
  read -rp "Choose [1/2/3]: " choice
  case "$choice" in
    1)
      cp "$SCRIPT_DIR/CLAUDE.md" "$TARGET_CLAUDE_MD"
      echo "✓ Overwritten ~/.claude/CLAUDE.md"
      ;;
    2)
      echo "" >> "$TARGET_CLAUDE_MD"
      echo "# ── wtfClaude ──" >> "$TARGET_CLAUDE_MD"
      cat "$SCRIPT_DIR/CLAUDE.md" >> "$TARGET_CLAUDE_MD"
      echo "✓ Appended to ~/.claude/CLAUDE.md"
      ;;
    *)
      echo "  Skipped CLAUDE.md"
      ;;
  esac
fi

# ── settings.json ──────────────────────────────────────────
if [ ! -f "$TARGET_SETTINGS" ]; then
  # 没有现有配置，直接写入（不含 env）
  cp "$SCRIPT_DIR/.claude/settings.json" "$TARGET_SETTINGS"
  echo "✓ Created ~/.claude/settings.json"
else
  echo ""
  echo "~/.claude/settings.json already exists."
  echo "Merging permissions (allow/deny) from wtfClaude..."

  if $HAS_NODE; then
    SCRIPT_DIR="$SCRIPT_DIR" node - <<'EOF'
const fs = require('fs');
const targetPath = process.env.HOME + '/.claude/settings.json';
const sourcePath = process.env.SCRIPT_DIR + '/.claude/settings.json';
const target = JSON.parse(fs.readFileSync(targetPath, 'utf8'));
const source = JSON.parse(fs.readFileSync(sourcePath, 'utf8'));
const merge = (a = [], b = []) => [...new Set([...a, ...b])];
target.permissions = target.permissions || {};
target.permissions.allow = merge(target.permissions.allow, source.permissions?.allow);
target.permissions.deny  = merge(target.permissions.deny,  source.permissions?.deny);
fs.writeFileSync(targetPath, JSON.stringify(target, null, 2) + '\n');
console.log('✓ Merged permissions into ~/.claude/settings.json');
EOF
  elif $HAS_PYTHON; then
    SCRIPT_DIR="$SCRIPT_DIR" python3 - <<'EOF'
import json, os
target_path = os.path.expanduser('~/.claude/settings.json')
source_path = os.environ['SCRIPT_DIR'] + '/.claude/settings.json'
with open(target_path) as f: target = json.load(f)
with open(source_path) as f: source = json.load(f)
def merge(a, b): return list(dict.fromkeys((a or []) + (b or [])))
target.setdefault('permissions', {})
target['permissions']['allow'] = merge(target['permissions'].get('allow'), source.get('permissions', {}).get('allow'))
target['permissions']['deny']  = merge(target['permissions'].get('deny'),  source.get('permissions', {}).get('deny'))
with open(target_path, 'w') as f: json.dump(target, f, indent=2)
print('✓ Merged permissions into ~/.claude/settings.json')
EOF
  else
    echo "  ⚠ Neither node nor python3 found. Skipping settings.json merge."
    echo "  Manually merge permissions from .claude/settings.json into ~/.claude/settings.json"
  fi
fi

# ── rules / skills / agents（可选，复制到 ~/.claude）────────
echo ""
read -rp "Also install rules/skills/agents to ~/.claude? [y/N]: " install_extras
if [[ "$install_extras" =~ ^[Yy]$ ]]; then
  cp -r "$SCRIPT_DIR/.claude/rules"  "$CLAUDE_DIR/"
  cp -r "$SCRIPT_DIR/.claude/skills" "$CLAUDE_DIR/"
  cp -r "$SCRIPT_DIR/.claude/agents" "$CLAUDE_DIR/"
  echo "✓ Installed rules, skills, agents to ~/.claude/"
fi

echo ""
echo "Done. wtfClaude config is active for all Claude Code sessions."
