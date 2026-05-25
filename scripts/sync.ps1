<#
.SYNOPSIS
    Obsidian AI Memory — Git Sync Helper (Windows)

.EXAMPLE
    .\sync.ps1 pull
    .\sync.ps1 push "Session: worked on project X"
    .\sync.ps1 status
    .\sync.ps1 auto              # commit+pull+push, hostname-tagged (for scheduled tasks)
#>

param(
    [string]$Action = "status",
    [string]$Message = "Session update"
)

$VaultPath = Split-Path $PSScriptRoot -Parent
$Device = $env:COMPUTERNAME
$LogDir = Join-Path $env:LOCALAPPDATA "ObsidianAIMemory\logs"
if (-not (Test-Path $LogDir)) { New-Item -ItemType Directory -Path $LogDir -Force | Out-Null }
$LogFile = Join-Path $LogDir "sync-$Device.log"

function ok   { param($m) Write-Host "✓ $m" -ForegroundColor Green;  Add-Content $LogFile "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] OK: $m" }
function warn { param($m) Write-Host "⚠ $m" -ForegroundColor Yellow; Add-Content $LogFile "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] WARN: $m" }
function err  { param($m) Write-Host "✗ $m" -ForegroundColor Red;    Add-Content $LogFile "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] ERR: $m" }
function info { param($m) Write-Host "→ $m" -ForegroundColor Cyan }

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    err "Git not installed."; exit 1
}

Push-Location $VaultPath

switch ($Action) {
    "pull" {
        info "Pulling latest changes..."
        $result = git pull --rebase --autostash origin main 2>&1
        if ($LASTEXITCODE -eq 0) { ok "Pull complete" } else { warn "Pull issue: $result" }
    }
    "push" {
        info "Saving session..."
        git add -A | Out-Null
        $date = Get-Date -Format "yyyy-MM-dd HH:mm"
        git commit -m "$Message [$date]" 2>$null | Out-Null
        if ($LASTEXITCODE -eq 0) {
            git push origin main 2>$null | Out-Null
            if ($LASTEXITCODE -eq 0) { ok "Session saved and pushed" }
            else { warn "Committed locally but push failed — no remote?" }
        } else {
            warn "Nothing to commit"
        }
    }
    "status" {
        git status --short
        Write-Host ""
        git log --oneline -5
    }
    "auto" {
        info "Auto sync on $Device..."
        git add -A | Out-Null
        $staged = git diff --cached --name-only
        if ($staged) {
            $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
            git commit -m "docs: auto sync ai memory $Device $stamp" 2>&1 | Out-Null
        }
        $pullResult = git pull --rebase --autostash origin main 2>&1
        if ($LASTEXITCODE -eq 0) {
            $pushResult = git push origin main 2>&1
            if ($LASTEXITCODE -eq 0) { ok "Auto sync complete" }
            else { warn "Push failed: $pushResult" }
        } else {
            warn "Pull failed, sync aborted: $pullResult"
        }
    }
    default {
        Write-Host "Usage: .\sync.ps1 [pull|push|status|auto] ['message']"
    }
}

Pop-Location
