#Requires -Version 7
<#
.SYNOPSIS
    Follow an offload run's log and print only the lines worth a notification.

.DESCRIPTION
    Run it under Claude's Monitor tool while `offload` writes its output to a file:

        Monitor  pwsh -NoProfile -File scripts/follow-run.ps1 -LogPath <log>

    **This is a script rather than an inline `pwsh -Command "..."` on purpose.** Monitor runs
    its command through bash, and bash expands `$_` inside double quotes before PowerShell
    sees it. An inline `Where-Object { $_ -match ... }` then filters on bash's leftover
    argument and matches nothing, so the follower stays silent for the whole run. That happened
    on two runs, a night of the last trip and 2026-11-28, and only the rig watcher reported them.

    The log MUST exist before this starts: `Get-Content -Wait` on a missing path exits at once,
    quietly, and the follower looks armed while dead. This script refuses instead.
#>
param(
    [Parameter(Mandatory)][string]$LogPath
)

if (-not (Test-Path -LiteralPath $LogPath)) {
    Write-Output "Error: no log at $LogPath. Create it before starting the follower."
    exit 1
}

# Every terminal state the report can reach, plus the milestones and anything that looks wrong.
# A filter that matched only success would stay silent through a failure.
$pattern = 'LANDED|SAFE TO STORE|UNPLUG FIRST|STILL MOUNTED|NOT SAFE|matched|tagged|RELEASED|' +
    'ejected|declined|DESTINATION MISSING|ONLY ONE CARD|NO GPX|Body|error|refus|fail|panicked'

# The report prints box drawing and middle dots; without this they reach Monitor as mojibake.
[Console]::OutputEncoding = [Text.Encoding]::UTF8

Write-Output "Following $LogPath"
Get-Content -LiteralPath $LogPath -Wait |
    Where-Object { $_ -match $pattern } |
    ForEach-Object {
        Write-Output $_.Trim()
        [Console]::Out.Flush()
    }
