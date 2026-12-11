#!/usr/bin/env pwsh
<#
.SYNOPSIS
Language-neutral entry point: make sure an Advent of Code file is cached, then print its path.

.EXAMPLE
pwsh -NoProfile -File tools/aoc.ps1 -Year 2026 -Day 3
Prints the path to data/inputs/2026/3.txt, downloading it first if needed.

.EXAMPLE
pwsh -NoProfile -File tools/aoc.ps1 -Year 2026 -Day 3 -Puzzle
Prints the path to the saved puzzle description.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [int]$Year,

    [Parameter(Mandatory)]
    [int]$Day,

    # Fetch the puzzle description instead of the input
    [switch]$Puzzle,

    [switch]$Force,

    [switch]$NoCommit
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path -Path $PSScriptRoot -ChildPath 'AdventOfCode') -Force

$common = @{ Year = $Year; Day = $Day; Force = $Force; NoCommit = $NoCommit }
if ($Puzzle)
{
    Get-AdventOfCodePuzzle @common
}
else
{
    Get-AdventOfCodeInputPath @common
}
