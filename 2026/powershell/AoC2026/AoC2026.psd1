@{
    RootModule        = 'AoC2026.psm1'
    ModuleVersion     = '0.1.0'
    GUID              = 'b487ce97-5b2c-458b-89fb-03ef48742026'
    Author            = 'Derek Lomax'
    Description       = ''
    PrivateData       = @{
        PSData = @{
            Tags = @('aoc')
        }
    }
    VariablesToExport = ''

    # For best lazy load performance CmdletsToExport, AliasesToExport, and FunctionsToExport.
    # must be explicitly set! Never use * because the module will not load if that item is called.

    CmdletsToExport   = @()
    AliasesToExport   = @()
    FunctionsToExport = @(
        '*'
    )
}
