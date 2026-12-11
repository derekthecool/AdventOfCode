# Puzzle inputs come from the repository's shared fetcher (tools/AdventOfCode), not the dotfiles module
Import-Module (Join-Path -Path $PSScriptRoot -ChildPath '../../../tools/AdventOfCode') -Force

Get-ChildItem $PSScriptRoot/Source -Recurse -Filter '*.ps1' | ForEach-Object {
    Write-Verbose "In $PSScriptRoot, sourcing file $_"
    . $_.FullName
}
