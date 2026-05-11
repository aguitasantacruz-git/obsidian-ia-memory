<#
.SYNOPSIS
    Obsidian AI Memory — Git Sync Helper

.EXAMPLE
    .\sync.ps1 pull
    .\sync.ps1 push "Session: worked on project X"
    .\sync.ps1 status
#>

param(
    [string]$Action = "status",
    [string]$Message = "Session update"
)

$VaultPath = Split-Path $PSScriptRoot -Parent

function ok   { param($m) Write-Host "✓ $m" -ForegroundColor Green }
function warn { param($m) Write-Host "⚠ $m" -ForegroundColor Yellow }
function err  { param($m) Write-Host "✗ $m" -ForegroundColor Red }

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    err "Git not installed."; exit 1
}

Push-Location $VaultPath

switch ($Action) {
    "pull" {
        Write-Host "Pulling latest changes..." -ForegroundColor Cyan
        $result = git pull --rebase --autostash origin main 2>&1
        if ($LASTEXITCODE -eq 0) { ok "Pull complete" } else { warn "Pull issue: $result" }
    }
    "push" {
        Write-Host "Saving session..." -ForegroundColor Cyan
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
    default {
        Write-Host "Usage: .\sync.ps1 [pull|push|status] ['message']"
    }
}

Pop-Location
