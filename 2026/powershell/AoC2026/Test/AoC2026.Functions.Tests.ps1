BeforeAll {
    Import-Module $PSScriptRoot/../*.psd1 -Force
}

Describe 'Day 1' {
    It 'Part 1 with small sample data' {
        $data = @("57", "57", "55", "57", "76", "78", "57", "45", "43", "78", "43", "76", "43", "78", "57", "45", "57", "76", "43", "43", "76")
        $data | a2026-1 | Should -Be 186276
    }
}
