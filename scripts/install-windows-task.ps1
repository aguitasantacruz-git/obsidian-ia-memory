<#
.SYNOPSIS
    Obsidian AI Memory — Windows Task Scheduler auto-sync installer

.DESCRIPTION
    Registers a scheduled task that runs sync.ps1 every N minutes (default 5)
    to keep the vault in sync across devices automatically.

.PARAMETER VaultPath
    Path to the vault. Defaults to the repo root (one level up from this script).

.PARAMETER Minutes
    Sync interval in minutes. Default: 5.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File install-windows-task.ps1
    powershell -ExecutionPolicy Bypass -File install-windows-task.ps1 -Minutes 10
#>

param(
    [string]$VaultPath = (Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)),
    [int]$Minutes = 5
)

$scriptPath = Join-Path $VaultPath 'scripts\sync.ps1'
if (-not (Test-Path -LiteralPath $scriptPath)) {
    throw "Sync script not found: $scriptPath"
}

$taskName = 'Obsidian AI Memory Auto Sync'
$action = New-ScheduledTaskAction -Execute 'powershell.exe' `
    -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$scriptPath`" auto"
$trigger = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(1) `
    -RepetitionInterval (New-TimeSpan -Minutes $Minutes)
$principal = New-ScheduledTaskPrincipal -UserId $env:USERNAME `
    -LogonType Interactive -RunLevel Limited
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries `
    -DontStopIfGoingOnBatteries -StartWhenAvailable -MultipleInstances IgnoreNew

Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger `
    -Principal $principal -Settings $settings -Force | Out-Null

Write-Host "Installed scheduled task '$taskName' running every $Minutes minutes." -ForegroundColor Green
Write-Host "Logs: %LOCALAPPDATA%\ObsidianAIMemory\logs\" -ForegroundColor Cyan
