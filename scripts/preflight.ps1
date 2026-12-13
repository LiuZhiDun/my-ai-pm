#!/usr/bin/env pwsh
# SPDX-License-Identifier: MIT
# Unified preflight (PowerShell mirror of scripts/preflight.sh).
# Requires PowerShell 5.1+ and bash on PATH (Git for Windows or WSL).
# Checks: gates, clean working tree, optional deployment sync (PREFLIGHT_SYNC_TARGET).
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Continue'

$scriptRoot = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
$root = Split-Path -Parent $scriptRoot
if ($root -like '\\*') {
    Write-Host 'FAIL: preflight.ps1 targets a native Windows checkout; for a WSL/UNC path run bash scripts/preflight.sh from that side'
    exit 2
}
Set-Location $root

$fail = 0
$bash = Get-Command bash -ErrorAction SilentlyContinue
$git = Get-Command git -ErrorAction SilentlyContinue

Write-Host '== gates =='
if (-not (Test-Path 'gates/all.sh')) {
    Write-Host 'SKIP: no gates/all.sh in this repository'
} elseif (-not $bash) {
    Write-Host 'FAIL: gates need bash (install Git for Windows or WSL, then rerun)'
    $fail = 1
} else {
    & bash 'gates/all.sh'
    if ($LASTEXITCODE -ne 0) { $fail = 1 }
}

Write-Host '== working tree =='
if (-not $git) {
    Write-Host 'FAIL: git not found on PATH'
    $fail = 1
} else {
    $dirty = git status --short 2>$null
    if ($dirty) {
        Write-Host 'FAIL: working tree not clean'
        $dirty
        $fail = 1
    } else {
        Write-Host 'OK'
    }
}

Write-Host '== deployment sync =='
$target = $env:PREFLIGHT_SYNC_TARGET
if (-not $target) {
    Write-Host 'SKIP: PREFLIGHT_SYNC_TARGET not set'
} elseif (-not (Test-Path -LiteralPath $target -PathType Container)) {
    Write-Host "SKIP: PREFLIGHT_SYNC_TARGET is not a directory: $target"
} elseif (-not $git) {
    Write-Host 'FAIL: git not found on PATH'
    $fail = 1
} else {
    $there = git -C $target rev-parse HEAD 2>$null
    if (-not $there) {
        Write-Host "SKIP: PREFLIGHT_SYNC_TARGET is not a git checkout: $target"
    } else {
        $here = (git rev-parse HEAD).Trim()
        $there = $there.Trim()
        if ($here -ne $there) {
            Write-Host 'FAIL: deployment copy out of sync'
            Write-Host "  repo:    $here"
            Write-Host "  target:  $there"
            $fail = 1
        } else {
            Write-Host "OK: $there"
        }
    }
}

Write-Host '== reminder =='
Write-Host 'If you changed runtime assets or host integration, reload/rebuild them before testing.'

if ($fail -eq 0) {
    Write-Host ''
    Write-Host 'OK preflight'
    exit 0
}
Write-Host ''
Write-Host 'FAIL preflight'
exit 1