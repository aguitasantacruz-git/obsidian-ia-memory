<#
.SYNOPSIS
    Obsidian AI Memory — Windows Installer

.DESCRIPTION
    Sets up the universal persistent memory system for AI tools.
    Creates vault structure, templates, and starter files.
    Optionally initializes a Git repository.

.EXAMPLE
    .\install.ps1
    # Interactive install with defaults

    .\install.ps1 -VaultName "my-knowledge" -VaultPath "C:\Users\you\Documents"
    # Non-interactive install
#>

param(
    [string]$VaultName = "",
    [string]$VaultPath = "",
    [bool]$InitGit = $false,
    [string]$GitRemote = ""
)

$ErrorActionPreference = "Stop"

function Write-Step {
    param([string]$Msg, [string]$Type = "info")
    $colors = @{ info="Cyan"; ok="Green"; warn="Yellow"; err="Red" }
    $icons  = @{ info="  "; ok="✓ "; warn="⚠ "; err="✗ " }
    Write-Host "$($icons[$Type])$Msg" -ForegroundColor $colors[$Type]
}

function Write-Header {
    param([string]$Title)
    Write-Host ""
    Write-Host "─────────────────────────────────────────" -ForegroundColor DarkGray
    Write-Host "  $Title" -ForegroundColor White
    Write-Host "─────────────────────────────────────────" -ForegroundColor DarkGray
}

# ── Banner ─────────────────────────────────────────────────────────────────────
Clear-Host
Write-Host ""
Write-Host "  ╔═══════════════════════════════════════════╗" -ForegroundColor Magenta
Write-Host "  ║   Obsidian AI Memory — Installer v1.0    ║" -ForegroundColor Magenta
Write-Host "  ║   Universal Persistent Memory for AIs    ║" -ForegroundColor Magenta
Write-Host "  ╚═══════════════════════════════════════════╝" -ForegroundColor Magenta
Write-Host ""

# ── Ask for vault name ─────────────────────────────────────────────────────────
Write-Header "Step 1: Vault name"
Write-Host "  This is the folder name for your Obsidian vault." -ForegroundColor Gray

if (-not $VaultName) {
    $input = Read-Host "  Vault name [my-knowledge]"
    $VaultName = if ($input.Trim()) { $input.Trim() } else { "my-knowledge" }
}
Write-Step "Vault name: $VaultName" "ok"

# ── Ask for vault location ─────────────────────────────────────────────────────
Write-Header "Step 2: Installation path"
$defaultPath = "$env:USERPROFILE\Documents"
Write-Host "  Where should the vault be created?" -ForegroundColor Gray
Write-Host "  Default: $defaultPath" -ForegroundColor Gray

if (-not $VaultPath) {
    $input = Read-Host "  Path [$defaultPath]"
    $VaultPath = if ($input.Trim()) { $input.Trim() } else { $defaultPath }
}

$FullVaultPath = Join-Path $VaultPath $VaultName
Write-Step "Will install to: $FullVaultPath" "ok"

# ── Confirm ────────────────────────────────────────────────────────────────────
Write-Host ""
$confirm = Read-Host "  Continue? [Y/n]"
if ($confirm -match "^[Nn]") {
    Write-Step "Installation cancelled." "warn"
    exit 0
}

# ── Create structure ───────────────────────────────────────────────────────────
Write-Header "Step 3: Creating folder structure"

$folders = @(
    "",
    "_templates",
    "memory-ai",
    "projects",
    "sessions",
    "agents",
    "scripts"
)

foreach ($folder in $folders) {
    $path = if ($folder) { Join-Path $FullVaultPath $folder } else { $FullVaultPath }
    if (-not (Test-Path $path)) {
        New-Item -ItemType Directory -Force -Path $path | Out-Null
        Write-Step "Created: $folder" "ok"
    } else {
        Write-Step "Already exists: $folder" "warn"
    }
}

# ── Copy installer scripts ─────────────────────────────────────────────────────
$scriptSrc = $PSScriptRoot
if (Test-Path $scriptSrc) {
    $scripts = @("install.ps1", "install.sh", "sync.ps1")
    foreach ($s in $scripts) {
        $src = Join-Path $scriptSrc $s
        $dst = Join-Path $FullVaultPath "scripts" $s
        if ((Test-Path $src) -and (-not (Test-Path $dst))) {
            Copy-Item $src $dst
            Write-Step "Copied script: $s" "ok"
        }
    }
}

# ── Write core memory files ────────────────────────────────────────────────────
Write-Header "Step 4: Writing memory files"

# memory-ai/onboarding.md
$onboarding = @"
# AI Onboarding

This is the entry point for any AI working in this system.

## Mandatory reading (in order)
1. memory-ai/index.md
2. projects/project-index.md
3. The specific project file
4. Recent session notes for this project

## Mandatory writing (when done)
- Session note: sessions/YYYY-MM-DD-ai-project-name.md
- Update project file if state changed
- Sync vault: git pull --rebase && git push

## Golden rule
Obsidian is not the project — it's the operational map.
Projects live in their own folders or repos.
Obsidian holds the context needed to continue.
"@
Set-Content -Path (Join-Path $FullVaultPath "memory-ai\onboarding.md") -Value $onboarding -Encoding UTF8

# memory-ai/index.md
$index = @"
# Memory Index

This index connects all AI-assisted work across platforms.

## Active areas

| Area | File | Purpose |
|---|---|---|
| Projects | projects/project-index.md | Map of all active projects |
| Sessions | sessions/ | Chronological work logs |
| Protocol | memory-ai/protocol.md | Reading/writing rules |
| Devices | memory-ai/devices.md | Device list and paths |

## AI reading rules
1. Read this index
2. Read projects/project-index.md
3. Read the specific project file
4. Read recent related sessions
5. Only then act on files

## AI writing rules
1. Never store secrets, tokens, API keys, or .env content
2. Never paste full chat logs
3. Summarize decisions, paths, files, and next steps
4. Link to large files instead of duplicating them
5. Record uncertainty as pending, not as fact
"@
Set-Content -Path (Join-Path $FullVaultPath "memory-ai\index.md") -Value $index -Encoding UTF8

# memory-ai/protocol.md
$protocol = @"
# Memory Protocol

## Goal
Any AI can continue a previous work session by reading this vault,
even if the session happened on a different platform, device, or model.

## Minimum session record
Every important session must leave:
- Project name
- Objective
- Context received
- Actions taken
- Files created or modified
- Decisions made
- Final state
- Pending items
- Recommended next action

## Where to write

| Content type | Location |
|---|---|
| Session log | sessions/YYYY-MM-DD-ai-project-name.md |
| Project state | projects/YYYY-project-name.md |
| Project index | projects/project-index.md |
| Device list | memory-ai/devices.md |
| AI configs | agents/ |

## What NOT to write
- Secrets, tokens, passwords, API keys
- .env files
- Full chat histories
- Large binaries
- Personal data unless essential

## Source of truth priority
1. Remote Git repo (if configured)
2. Project files in Obsidian
3. Most recent session notes
4. External memory files
5. Local AI tool memory
"@
Set-Content -Path (Join-Path $FullVaultPath "memory-ai\protocol.md") -Value $protocol -Encoding UTF8

# memory-ai/devices.md
$devices = @"
# My Devices

Register each device you work from so AIs know which paths to use.

## Active devices

| Device name | OS | Vault path | Status | Last seen |
|---|---|---|---|---|
| My Computer | Windows | $FullVaultPath | Active | $(Get-Date -Format 'yyyy-MM-dd') |

## Rules
- Before working: git pull --rebase --autostash origin main
- After working: create session note + git commit + git push
- Never store secrets or .env in the vault
- Never sync .git folders via cloud storage (Google Drive, Dropbox)
"@
Set-Content -Path (Join-Path $FullVaultPath "memory-ai\devices.md") -Value $devices -Encoding UTF8

# memory-ai/external-sources.md
$external = @"
# External AI Memory Sources

Track memory files created by other tools so Obsidian stays as the master index.

## Detected files

| Platform | File path | Last modified | Recommended action |
|---|---|---|---|
| — | — | — | Add entries as you discover them |

## Import policy
- Reference external files if they are still alive in the original tool
- Copy to Obsidian only if they contain essential decisions or context
- Never import raw session JSON logs
- When copying, summarize and cite the original path
"@
Set-Content -Path (Join-Path $FullVaultPath "memory-ai\external-sources.md") -Value $external -Encoding UTF8

Write-Step "Memory files written" "ok"

# ── Projects index ─────────────────────────────────────────────────────────────
$projectIndex = @"
# Project Index

One row per active project. Create a dedicated file for each one.

## Projects

| Project | Local path | Status | Last session | Notes |
|---|---|---|---|---|
| Example project | /path/to/project | Active | sessions/... | Add your projects here |

## File naming convention
projects/YYYY-project-name.md

## Session naming convention
sessions/YYYY-MM-DD-ai-project-name.md
"@
Set-Content -Path (Join-Path $FullVaultPath "projects\project-index.md") -Value $projectIndex -Encoding UTF8
Write-Step "Project index written" "ok"

# ── Templates ──────────────────────────────────────────────────────────────────
$sessionTemplate = @"
---
date: YYYY-MM-DD
ai: [Claude Code / Codex / Claude / ChatGPT / ...]
project: project-name
device: device-name
---

# Session {DATE} — {PROJECT}

## Context received
- [What was asked]

## Actions taken
- [ ] Action 1
- [ ] Action 2

## Files created or modified
- path/to/file.ext

## Decisions made
- Decision 1: reason
- Decision 2: reason

## Final state
[Clear description of where things stand]

## Pending
- [ ] Task A
- [ ] Task B

## Recommended next action
[What the next person/AI should do to continue]
"@
Set-Content -Path (Join-Path $FullVaultPath "_templates\session.md") -Value $sessionTemplate -Encoding UTF8

$projectTemplate = @"
---
name: Project Name
status: Active / Completed / Paused
created: YYYY-MM-DD
---

# {PROJECT NAME}

## Objective
[Clear description of the goal]

## Paths by device
- My Computer (Windows): C:\path\to\project
- My Laptop (macOS): /Users/me/path/to/project

## Remote repository
- GitHub: https://github.com/...
- None

## Current state
[Executive summary of where we are]

## Related sessions
- sessions/YYYY-MM-DD-ai-project-name.md

## Deliverables
- [Description + path or link]

## Risks or blockers
- [Risk 1]

## State changes
- YYYY-MM-DD: Changed to [state]. Reason: ...
"@
Set-Content -Path (Join-Path $FullVaultPath "_templates\project.md") -Value $projectTemplate -Encoding UTF8
Write-Step "Templates written" "ok"

# ── .gitkeep ───────────────────────────────────────────────────────────────────
@("sessions", "agents") | ForEach-Object {
    $gk = Join-Path $FullVaultPath $_ ".gitkeep"
    if (-not (Test-Path $gk)) { New-Item -ItemType File -Path $gk -Force | Out-Null }
}

# ── .gitignore ─────────────────────────────────────────────────────────────────
$gitignore = @"
# Secrets — never commit these
.env
.env.*
*.key
*.pem
secrets/
credentials.json

# OS files
.DS_Store
Thumbs.db
desktop.ini

# Obsidian cache (optional — remove if you want to sync workspace state)
.obsidian/workspace.json
.obsidian/workspace-mobile.json
.obsidian/cache

# Build artifacts
node_modules/
__pycache__/
*.pyc
dist/
build/

# Large files
*.zip
*.tar.gz
*.mp4
*.mov
"@
Set-Content -Path (Join-Path $FullVaultPath ".gitignore") -Value $gitignore -Encoding UTF8
Write-Step ".gitignore written" "ok"

# ── CLAUDE Code memory template ────────────────────────────────────────────────
$memoryTemplate = @"
---
name: AI Memory System
description: Integration with Obsidian persistent memory
type: reference
---

# AI Memory System

Vault (source of truth): $FullVaultPath

## On session start
1. Read: memory-ai/onboarding.md
2. Read: memory-ai/index.md
3. Read: projects/project-index.md
4. Read: specific project file
5. Read: recent related sessions

## On session end
- Write: sessions/YYYY-MM-DD-ai-project-name.md
- Update project file if state changed
- Run: git pull --rebase && git push
"@
Set-Content -Path (Join-Path $FullVaultPath "CLAUDE-MEMORY-TEMPLATE.md") -Value $memoryTemplate -Encoding UTF8
Write-Step "Claude Code memory template written" "ok"

# ── First session note ─────────────────────────────────────────────────────────
$today = Get-Date -Format "yyyy-MM-dd"
$firstSession = @"
---
date: $today
ai: Installer
project: system-setup
device: $(hostname)
---

# Setup Session — Obsidian AI Memory

## Context received
Installed Obsidian AI Memory system from template.

## Actions taken
- [x] Folder structure created
- [x] Core memory files written
- [x] Templates created
- [x] .gitignore configured

## Installation details
- Vault name: $VaultName
- Vault path: $FullVaultPath
- Device: $(hostname)
- Date: $today

## Final state
System ready. Open Obsidian and load vault.

## Next actions
1. Open Obsidian → "Open folder as vault" → select $FullVaultPath
2. Copy CLAUDE-MEMORY-TEMPLATE.md to your Claude Code project memory
3. Register your devices in memory-ai/devices.md
4. Create your first project file in projects/
"@
Set-Content -Path (Join-Path $FullVaultPath "sessions\$today-setup.md") -Value $firstSession -Encoding UTF8
Write-Step "First session note written" "ok"

# ── Git init (optional) ────────────────────────────────────────────────────────
Write-Header "Step 5: Git (optional)"

$gitAvailable = $null -ne (Get-Command git -ErrorAction SilentlyContinue)

if (-not $InitGit) {
    if ($gitAvailable) {
        $ans = Read-Host "  Initialize a Git repository? [y/N]"
        $InitGit = $ans -match "^[Yy]"
    } else {
        Write-Step "Git not found — skipping Git setup" "warn"
    }
}

if ($InitGit -and $gitAvailable) {
    Push-Location $FullVaultPath

    if (-not (Test-Path ".git")) {
        git init | Out-Null
        Write-Step "Git initialized" "ok"
    }

    git add -A 2>$null | Out-Null
    git commit -m "Initial setup: Obsidian AI Memory v1.0" 2>$null | Out-Null
    Write-Step "Initial commit created" "ok"

    if (-not $GitRemote) {
        Write-Host ""
        Write-Host "  To sync across devices, add a remote:" -ForegroundColor Gray
        Write-Host "  Example: https://github.com/YOUR_USER/my-knowledge.git" -ForegroundColor Gray
        $ans = Read-Host "  Remote URL (leave blank to skip)"
        $GitRemote = $ans.Trim()
    }

    if ($GitRemote) {
        git remote add origin $GitRemote 2>$null | Out-Null
        git branch -M main 2>$null | Out-Null
        Write-Step "Remote added: $GitRemote" "ok"

        $push = Read-Host "  Push now? [y/N]"
        if ($push -match "^[Yy]") {
            git push -u origin main
            Write-Step "Pushed to remote" "ok"
        }
    }

    Pop-Location
}

# ── Done ───────────────────────────────────────────────────────────────────────
Write-Host ""
Write-Host "  ╔═══════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "  ║          Installation complete!           ║" -ForegroundColor Green
Write-Host "  ╚═══════════════════════════════════════════╝" -ForegroundColor Green
Write-Host ""
Write-Step "Vault location: $FullVaultPath" "ok"
Write-Host ""
Write-Host "  Next steps:" -ForegroundColor White
Write-Host "  1. Open Obsidian" -ForegroundColor Gray
Write-Host "  2. Click 'Open folder as vault'" -ForegroundColor Gray
Write-Host "  3. Select: $FullVaultPath" -ForegroundColor Gray
Write-Host "  4. Copy CLAUDE-MEMORY-TEMPLATE.md to your Claude Code project memory" -ForegroundColor Gray
Write-Host "  5. Say to any AI: 'Read the vault and tell me where we are'" -ForegroundColor Gray
Write-Host ""
