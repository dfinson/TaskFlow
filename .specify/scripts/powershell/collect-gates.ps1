#!/usr/bin/env pwsh

# Aggregate the panel-of-judges gate verdicts for one review iteration.
#
# Reads every `*-review.md` file written by the gate-emitting critic seats into the given
# iteration artifacts directory, extracts each file's mechanical `## GATE: PASS | BLOCKED` line,
# prints a per-seat table, and EXITS with a code that reflects the aggregate under the
# constitution's unanimity rule:
#
#   PASS  (exit 0)  iff EVERY gate-emitting seat reported PASS
#   BLOCKED (exit 1) if ANY seat reported BLOCKED
#   ERROR (exit 2)  if no gate files were found, or a file had no parseable GATE line
#                   (a missing/unparseable gate is treated as BLOCKING, never as PASS)
#
# The gate decision is this script's exit code, not a human/agent judgment call.
#
# Usage: ./collect-gates.ps1 -ArtifactsDir <path> [-Json]
#
# OPTIONS:
#   -ArtifactsDir <path>  Iteration artifacts dir (e.g. <worktree>/.speckit-review/iteration-1)
#   -Json                 Emit the per-seat result as JSON instead of a text table
#   -Help, -h             Show this help

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$ArtifactsDir,
    [switch]$Json,
    [switch]$Help
)

$ErrorActionPreference = 'Stop'

if ($Help) {
    Write-Output "Usage: ./collect-gates.ps1 -ArtifactsDir <path> [-Json]"
    Write-Output "Exit codes: 0 = PASS (unanimous), 1 = BLOCKED (any seat), 2 = ERROR (no/unparseable gates)."
    exit 0
}

if (-not (Test-Path -LiteralPath $ArtifactsDir -PathType Container)) {
    [Console]::Error.WriteLine("ERROR: Artifacts directory not found: $ArtifactsDir")
    exit 2
}

# Discover the seat verdict files. The advisory Pass-2 file (nitcracker-review.md) is NOT a gate
# seat and MUST be excluded from the aggregate.
$reviewFiles = Get-ChildItem -LiteralPath $ArtifactsDir -Filter '*-review.md' -File |
    Where-Object { $_.Name -ne 'nitcracker-review.md' } |
    Sort-Object Name

if ($reviewFiles.Count -eq 0) {
    [Console]::Error.WriteLine("ERROR: No gate-seat *-review.md files found in $ArtifactsDir (expected at least one).")
    exit 2
}

$results = @()
$anyBlocked = $false
$anyUnparseable = $false

foreach ($file in $reviewFiles) {
    $seat = ($file.BaseName -replace '-review$', '')
    # Match the mechanical gate line the critic agents emit: `## GATE: PASS` or `## GATE: BLOCKED`.
    # The seat template line literally reads `## GATE: PASS | BLOCKED`; a real verdict replaces it
    # with one of the two, so we look for a line whose GATE resolves to exactly PASS or BLOCKED.
    $gateLine = Select-String -LiteralPath $file.FullName -Pattern '^\s*##\s*GATE:\s*(PASS|BLOCKED)\s*$' -CaseSensitive |
        Select-Object -First 1

    if ($null -eq $gateLine) {
        $verdict = 'UNPARSEABLE'
        $anyUnparseable = $true
    }
    else {
        $verdict = $gateLine.Matches[0].Groups[1].Value.ToUpperInvariant()
        if ($verdict -eq 'BLOCKED') { $anyBlocked = $true }
    }

    $results += [pscustomobject]@{
        Seat    = $seat
        Verdict = $verdict
        File    = $file.FullName
    }
}

# Aggregate: unanimity. Any BLOCKED or any UNPARSEABLE => not a clean PASS.
if ($anyBlocked) {
    $aggregate = 'BLOCKED'
    $exitCode = 1
}
elseif ($anyUnparseable) {
    $aggregate = 'ERROR'
    $exitCode = 2
}
else {
    $aggregate = 'PASS'
    $exitCode = 0
}

if ($Json) {
    [pscustomobject]@{
        artifactsDir = $ArtifactsDir
        aggregate    = $aggregate
        seats        = $results
    } | ConvertTo-Json -Depth 5
}
else {
    Write-Output ""
    Write-Output "Panel gate verdicts ($ArtifactsDir):"
    Write-Output ""
    Write-Output ("| {0,-20} | {1,-11} |" -f 'Seat', 'Verdict')
    Write-Output ("| {0} | {1} |" -f ('-' * 20), ('-' * 11))
    foreach ($r in $results) {
        Write-Output ("| {0,-20} | {1,-11} |" -f $r.Seat, $r.Verdict)
    }
    Write-Output ""
    Write-Output "AGGREGATE: $aggregate (unanimity rule — PASS iff every seat PASSed)"
}

exit $exitCode
