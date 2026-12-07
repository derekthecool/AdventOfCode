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
