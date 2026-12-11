# Repository root is two levels up: <repo>/tools/AdventOfCode
$script:RepoRoot = (Resolve-Path -Path (Join-Path -Path $PSScriptRoot -ChildPath '../..')).Path
$script:DataRoot = Join-Path -Path $script:RepoRoot -ChildPath 'data'

# Identifies this tool to the Advent of Code servers; must be in product/version (comment) form
$script:UserAgent = 'AdventOfCodeTools/1.0 (+https://github.com/derekthecool/AdventOfCode)'

Get-ChildItem -Path (Join-Path -Path $PSScriptRoot -ChildPath 'Source') -Filter '*.ps1' | ForEach-Object {
    Write-Verbose "In $PSScriptRoot, sourcing file $_"
    . $_.FullName
}
