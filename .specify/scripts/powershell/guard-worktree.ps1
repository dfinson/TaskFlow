#!/usr/bin/env pwsh

# Mechanical worktree/branch guard for the `before_implement` hook.
#
# Turns the constitution's write-agent worktree/branch mandate (constitution.md, "Worktree and
# branch policy") from prose into an enforced precondition: an implementation agent MUST create a
# fresh worktree + branch scoped to one task node before writing code, and MUST NOT write on the
# integration branch or in the primary checkout.
#
# Exit codes:
#   0  OK    — HEAD is a dedicated task branch inside a `.claude/worktrees/` worktree
#   1  BLOCK — on `main`/`master`, or in the primary checkout (not a dedicated worktree)
#   2  ERROR — not a git repository / git unavailable
#
# Usage: ./guard-worktree.ps1 [-Json]

[CmdletBinding()]
param(
    [switch]$Json
)

$ErrorActionPreference = 'Stop'

function Emit($status, $exitCode, $branch, $worktree, $reason) {
    if ($Json) {
        [pscustomobject]@{
            status   = $status
            branch   = $branch
            worktree = $worktree
            reason   = $reason
        } | ConvertTo-Json
    }
    else {
        Write-Output "guard-worktree: $status"
        Write-Output "  branch:   $branch"
        Write-Output "  worktree: $worktree"
        Write-Output "  reason:   $reason"
    }
    exit $exitCode
}

try {
    $insideGit = (git rev-parse --is-inside-work-tree 2>$null)
}
catch {
    $insideGit = $null
}
if ($insideGit -ne 'true') {
    Emit 'ERROR' 2 '(unknown)' '(unknown)' 'Not inside a git work tree, or git is unavailable.'
}

$branch = (git rev-parse --abbrev-ref HEAD 2>$null)
$worktreeRoot = (git rev-parse --show-toplevel 2>$null)

if ($branch -in @('main', 'master')) {
    Emit 'BLOCK' 1 $branch $worktreeRoot `
        "Refusing to implement on the integration branch '$branch'. Create a dedicated task worktree + branch first."
}

# A dedicated write worktree lives under `.claude/worktrees/`. The primary checkout does not.
$normalized = ($worktreeRoot -replace '\\', '/')
if ($normalized -notmatch '/\.claude/worktrees/[^/]+/?$') {
    Emit 'BLOCK' 1 $branch $worktreeRoot `
        "Refusing to implement outside a dedicated worktree (worktree root is not under .claude/worktrees/). Create one scoped to this task node first."
}

Emit 'OK' 0 $branch $worktreeRoot 'On a dedicated task branch inside a .claude/worktrees/ worktree.'
