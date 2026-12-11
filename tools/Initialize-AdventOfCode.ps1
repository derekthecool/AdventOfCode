#!/usr/bin/env pwsh
<#
.SYNOPSIS
Set up (or repair) a clone of this repository: initialize the private data submodule and
put it on its master branch. Safe to run any time.

.DESCRIPTION
- Initializes/updates the data submodule (git@github.com:derekthecool/AdventOfCodeData).
- Switches the submodule from a detached HEAD to master and fast-forwards it, so files the
  fetcher commits there are never lost.
- Sets repository-local git config so pull/checkout keep the submodule in step and pushes
  never reference unpushed data commits, even on machines without the dotfiles' global config.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repoRoot = (Resolve-Path -Path (Join-Path -Path $PSScriptRoot -ChildPath '..')).Path
$dataRoot = Join-Path -Path $repoRoot -ChildPath 'data'

function Invoke-Git
{
    param([string]$Path, [string[]]$Arguments)
    & git -C $Path @Arguments
    if ($LASTEXITCODE -ne 0)
    {
        throw "git $($Arguments -join ' ') failed in $Path"
    }
}

Write-Host 'Configuring repository git settings for the data submodule'
Invoke-Git -Path $repoRoot -Arguments 'config', 'submodule.recurse', 'true'
Invoke-Git -Path $repoRoot -Arguments 'config', 'push.recurseSubmodules', 'on-demand'
Invoke-Git -Path $repoRoot -Arguments 'config', 'diff.submodule', 'log'

Write-Host 'Initializing data submodule'
Invoke-Git -Path $repoRoot -Arguments 'submodule', 'update', '--init', 'data'

$branch = & git -C $dataRoot symbolic-ref --quiet --short HEAD
if ($LASTEXITCODE -ne 0 -or $branch -ne 'master')
{
    Write-Host 'Attaching data submodule to master'
    Invoke-Git -Path $dataRoot -Arguments 'switch', 'master'
}

Invoke-Git -Path $dataRoot -Arguments 'pull', '--ff-only', '--quiet'
Write-Host "Data submodule ready at $dataRoot ($(& git -C $dataRoot log -1 --format='%h %s'))"
