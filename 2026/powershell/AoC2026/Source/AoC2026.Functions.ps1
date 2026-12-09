function a2026-1
{
    [CmdletBinding()]
    param(
        [Parameter(ValueFromPipeline)]
        $Data = (Get-AdventOfCodeData -Year 2026 -Day 1)
    )

    $Data |
        Group-Object -NoElement |
        Sort-Object Count |
        Select-Object -Last 3 -ExpandProperty Name |
        Sort-Object -Desc |
        ForEach-Object -Begin { $Product = 1 } -Process { $Product *= $_ } -End { $Product }
}

function a2026-2
{
    [CmdletBinding()]
    param(
        [Parameter(ValueFromPipeline)]
        $Data = (Get-AdventOfCodeData -Year 2026 -Day 1)
    )

    $Data |
        Group-Object -NoElement |
        Sort-Object Count |
        Select-Object -First 3 -ExpandProperty Name |
        Sort-Object -Desc |
        ForEach-Object -Begin { $Product = 1 } -Process { $Product *= $_ } -End { $Product }
}

function a2026-3
{
    [CmdletBinding()]
    param(
        [Parameter(ValueFromPipeline)]
        $Data = (Get-AdventOfCodeData -Year 2026 -Day 2)
    )

    $text = 'roygbv' * 999
    $Data |
        ForEach-Object ToCharArray |
        ForEach-Object { $Index = 0 } { $Index = $text.IndexOf($_, $Index + 1) } { $Index }
}

function a2026-4
{

    [CmdletBinding()]
    param(
        [Parameter(ValueFromPipeline)]
        $Data = (Get-AdventOfCodeData -Year 2026 -Day 2)
    )

    # To sort the way points in the optimal distance we need to sort in a way like this
    # normal: roygbv
    # sorted: rvobyg
    #         r -> first stays first
    #         v -> last next
    #         o -> back to start of string
    #         b -> back to the end of the string
    #         y -> back to the start again
    #         g -> last char in the string remaining
    $SortedRoygbv = 'rvobyg'

    $Data |
        ForEach-Object ToCharArray |
        Sort-Object { $SortedRoygbv.IndexOf($_) } |
        Join-String -Separator '' |
        a2026-3
}
