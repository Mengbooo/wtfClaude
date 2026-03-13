# install.ps1 — Windows PowerShell installer for wtfClaude

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ClaudeDir = "$env:USERPROFILE\.claude"
$TargetClaudeMd = "$ClaudeDir\CLAUDE.md"
$TargetSettings = "$ClaudeDir\settings.json"

Write-Host "Installing wtfClaude config..."

# 确保 ~/.claude 目录存在
if (-not (Test-Path $ClaudeDir)) {
    New-Item -ItemType Directory -Path $ClaudeDir | Out-Null
}

# ── CLAUDE.md ──────────────────────────────────────────────
if (-not (Test-Path $TargetClaudeMd)) {
    Copy-Item "$ScriptDir\CLAUDE.md" $TargetClaudeMd
    Write-Host "✓ Created ~/.claude/CLAUDE.md"
} else {
    Write-Host ""
    Write-Host "~/.claude/CLAUDE.md already exists."
    Write-Host "Options:"
    Write-Host "  1) Overwrite with wtfClaude version"
    Write-Host "  2) Append wtfClaude content to existing file"
    Write-Host "  3) Skip"
    $choice = Read-Host "Choose [1/2/3]"
    switch ($choice) {
        "1" {
            Copy-Item "$ScriptDir\CLAUDE.md" $TargetClaudeMd -Force
            Write-Host "✓ Overwritten ~/.claude/CLAUDE.md"
        }
        "2" {
            Add-Content $TargetClaudeMd ""
            Add-Content $TargetClaudeMd "# ── wtfClaude ──"
            Get-Content "$ScriptDir\CLAUDE.md" | Add-Content $TargetClaudeMd
            Write-Host "✓ Appended to ~/.claude/CLAUDE.md"
        }
        default {
            Write-Host "  Skipped CLAUDE.md"
        }
    }
}

# ── settings.json ──────────────────────────────────────────
if (-not (Test-Path $TargetSettings)) {
    Copy-Item "$ScriptDir\.claude\settings.json" $TargetSettings
    Write-Host "✓ Created ~/.claude/settings.json"
} else {
    Write-Host ""
    Write-Host "~/.claude/settings.json already exists."
    Write-Host "Merging permissions (allow/deny) from wtfClaude..."

    $hasNode = $null -ne (Get-Command node -ErrorAction SilentlyContinue)
    $hasPython = $null -ne (Get-Command python -ErrorAction SilentlyContinue)

    if ($hasNode) {
        $mergeScript = @"
const fs = require('fs');
const target = JSON.parse(fs.readFileSync('$($TargetSettings.Replace('\','\\'))', 'utf8'));
const source = JSON.parse(fs.readFileSync('$($ScriptDir.Replace('\','\\'))\\.claude\\settings.json', 'utf8'));
const merge = (a = [], b = []) => [...new Set([...a, ...b])];
target.permissions = target.permissions || {};
target.permissions.allow = merge(target.permissions.allow, source.permissions && source.permissions.allow);
target.permissions.deny  = merge(target.permissions.deny,  source.permissions && source.permissions.deny);
fs.writeFileSync('$($TargetSettings.Replace('\','\\'))', JSON.stringify(target, null, 2) + '\n');
console.log('✓ Merged permissions into ~/.claude/settings.json');
"@
        $mergeScript | node
    } elseif ($hasPython) {
        $mergeScript = @"
import json
target_path = r'$TargetSettings'
source_path = r'$ScriptDir\.claude\settings.json'
with open(target_path) as f: target = json.load(f)
with open(source_path) as f: source = json.load(f)
def merge(a, b): return list(dict.fromkeys((a or []) + (b or [])))
target.setdefault('permissions', {})
target['permissions']['allow'] = merge(target['permissions'].get('allow'), source.get('permissions', {}).get('allow'))
target['permissions']['deny']  = merge(target['permissions'].get('deny'),  source.get('permissions', {}).get('deny'))
with open(target_path, 'w') as f: json.dump(target, f, indent=2)
print('Merged permissions into ~/.claude/settings.json')
"@
        $mergeScript | python
    } else {
        Write-Host "  ⚠ Neither node nor python found. Skipping settings.json merge."
        Write-Host "  Manually merge permissions from .claude\settings.json into ~/.claude/settings.json"
    }
}

# ── rules / skills / agents / commands（可选）──────────────
Write-Host ""
$installExtras = Read-Host "Also install rules/skills/agents/commands to ~/.claude? [y/N]"
if ($installExtras -match "^[Yy]$") {
    Copy-Item "$ScriptDir\.claude\rules"     $ClaudeDir -Recurse -Force
    Copy-Item "$ScriptDir\.claude\skills"    $ClaudeDir -Recurse -Force
    Copy-Item "$ScriptDir\.claude\agents"    $ClaudeDir -Recurse -Force
    Copy-Item "$ScriptDir\.claude\commands"  $ClaudeDir -Recurse -Force
    Write-Host "✓ Installed rules, skills, agents, commands to ~/.claude/"
}

Write-Host ""
Write-Host "Done. wtfClaude config is active for all Claude Code sessions."
