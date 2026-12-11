BeforeAll {
    Import-Module $PSScriptRoot/../*.psd1 -Force
}

Describe 'Day 1' {
    It 'Part 1 with small sample data' {
        $data = @("57", "57", "55", "57", "76", "78", "57", "45", "43", "78", "43", "76", "43", "78", "57", "45", "57", "76", "43", "43", "76")
        a2026-1 $data | Should -Be 186276
    }
    It 'Part 1 full solution' {
        a2026-1 | Should -Be 689672100
    }
    It 'Part 2 with small sample data' {
        $data = @("57", "57", "55", "57", "76", "78", "57", "45", "43", "78", "43", "76", "43", "78", "57", "45", "57", "76", "43", "43", "76")
        a2026-2 $data | Should -Be 193050
    }
    It 'Part 2 full solution' {
        a2026-2 | Should -Be 157068288
    }
}

Describe 'Day 2' {
    It 'Part 1' -TestCases @(
        @{ Text = 'roygbv'; Result = 11 }
        @{ Text = 'vbgyor'; Result = 30 }
        @{ Text = 'vvvvvv'; Result = 35 }
    ) {
        a2026-3 $Text | Should -Be $Result
    }

    It 'Part 2 with small sample data' -TestCases @(
        @{ Text = 'vrvbvg'; Result = 33 }
        @{ Text = 'rybryb'; Result = 32 }
        @{ Text = 'groovyyoyo'; Result = 55 }
        @{ Text = 'roygbvroygbvroygbv'; Result = 103 }
    ) {
        a2026-4 $Text | Should -Be $Result
    }

    It 'Part 2 full solution' {
        a2026-4 | Should -Be 5695
    }
}
