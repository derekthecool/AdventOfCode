@{
    RootModule        = 'AdventOfCode.psm1'
    ModuleVersion     = '1.0.0'
    GUID              = '3f6c1a52-8d4e-4b7a-9c21-5e0d7b4a2f18'
    Author            = 'Derek Lomax'
    Description       = 'Fetch and cache Advent of Code inputs and puzzle descriptions in the private data submodule.'
    PowerShellVersion = '7.0'
    FunctionsToExport = @(
        'Get-AdventOfCodeData'
        'Get-AdventOfCodeInputPath'
        'Get-AdventOfCodePuzzle'
        'ConvertFrom-AdventOfCodePage'
    )
    AliasesToExport   = @('aoc')
    CmdletsToExport   = @()
    VariablesToExport = @()
}
