BeforeAll {
    Import-Module (Join-Path -Path $PSScriptRoot -ChildPath '..' -AdditionalChildPath 'AdventOfCode.psd1') -Force

    $script:page = @'
<html><body><main>
<article class="day-desc"><h2>--- Day 3: Example ---</h2><p>Part one text.</p></article>
<p>Your puzzle answer was <code>1</code>.</p>
<article class="day-desc"><h2 id="part2">--- Part Two ---</h2><p>Part two text.</p></article>
</main></body></html>
'@
    $script:partOnePage = '<main><article class="day-desc"><p>Only part one.</p></article></main>'

    # Unit tests never run git: any real call fails the test. Git behaviour is covered by mocking
    # Invoke-AdventOfCodeGit; real repositories are exercised only by AdventOfCode.GitIntegration.ps1.
    Mock -ModuleName AdventOfCode git { throw "Unit tests must not run git (git $($args -join ' '))" }

    # Point the module at a throwaway repo root with an "initialized" data folder
    function script:Use-FakeDataRoot
    {
        $root = Join-Path -Path $TestDrive -ChildPath ([guid]::NewGuid())
        $data = Join-Path -Path $root -ChildPath 'data'
        $null = New-Item -ItemType Directory -Force -Path $data
        $null = New-Item -ItemType File -Path (Join-Path -Path $data -ChildPath '.git')
        InModuleScope AdventOfCode -Parameters @{ Root = $root; Data = $data } {
            param($Root, $Data)
            $script:RepoRoot = $Root
            $script:DataRoot = $Data
        }
        $data
    }
}

Describe 'Module surface' {
    It 'exports <_>' -ForEach 'Get-AdventOfCodeData', 'Get-AdventOfCodeInputPath', 'Get-AdventOfCodePuzzle' {
        Get-Command -Module AdventOfCode -Name $_ | Should -Not -BeNullOrEmpty
    }

    It 'exports the aoc alias for Get-AdventOfCodeData' {
        (Get-Alias -Name aoc).ResolvedCommandName | Should -Be 'Get-AdventOfCodeData'
    }

    It 'resolves the data root inside the repository by default' {
        Import-Module (Join-Path -Path $PSScriptRoot -ChildPath '..' -AdditionalChildPath 'AdventOfCode.psd1') -Force
        $expected = Join-Path -Path (Resolve-Path -Path (Join-Path -Path $PSScriptRoot -ChildPath '../../..')).Path -ChildPath 'data'
        InModuleScope AdventOfCode { $script:DataRoot } | Should -Be $expected
    }
}

Describe 'Get-AdventOfCodeData' {
    BeforeEach {
        $script:data = Use-FakeDataRoot
        $env:AdventOfCodeCookie = 'test-cookie'
        Mock -ModuleName AdventOfCode Invoke-WebRequest { [pscustomobject]@{ Content = "1`n2`n3`n" } }
    }

    AfterEach {
        Remove-Item Env:\AdventOfCodeCookie -ErrorAction SilentlyContinue
    }

    It 'downloads, caches and returns the input lines' {
        Get-AdventOfCodeData -Year 2026 -Day 3 -NoCommit | Should -Be @('1', '2', '3')
        Join-Path $data 'inputs/2026/3.txt' | Should -Exist
        Should -Invoke -ModuleName AdventOfCode Invoke-WebRequest -Times 1 -Exactly -ParameterFilter {
            $Uri -eq 'https://adventofcode.com/2026/day/3/input' -and $Headers.Cookie -eq 'session=test-cookie' -and $UserAgent
        }
    }

    It 'uses a User-Agent that .NET accepts' {
        $agent = InModuleScope AdventOfCode { $script:UserAgent }
        { [System.Net.Http.HttpRequestMessage]::new().Headers.UserAgent.ParseAdd($agent) } | Should -Not -Throw
    }

    It 'writes the downloaded content byte for byte' {
        $path = Get-AdventOfCodeInputPath -Year 2026 -Day 3 -NoCommit
        [IO.File]::ReadAllText($path) | Should -BeExactly "1`n2`n3`n"
    }

    It 'uses the cached file without a request' {
        $null = New-Item -ItemType Directory -Force -Path (Join-Path $data 'inputs/2026')
        Set-Content -Path (Join-Path $data 'inputs/2026/3.txt') -Value 'cached'
        Get-AdventOfCodeData -Year 2026 -Day 3 -NoCommit | Should -Be 'cached'
        Should -Invoke -ModuleName AdventOfCode Invoke-WebRequest -Times 0 -Exactly
    }

    It 'downloads again with -Force' {
        $null = New-Item -ItemType Directory -Force -Path (Join-Path $data 'inputs/2026')
        Set-Content -Path (Join-Path $data 'inputs/2026/3.txt') -Value 'cached'
        Get-AdventOfCodeData -Year 2026 -Day 3 -Force -NoCommit | Should -Be @('1', '2', '3')
    }

    It 'fails when the cookie is missing' {
        Remove-Item Env:\AdventOfCodeCookie
        { Get-AdventOfCodeData -Year 2026 -Day 3 -NoCommit } | Should -Throw '*AdventOfCodeCookie*'
    }

    It 'tells you to initialize when the data submodule is empty' {
        Remove-Item -Path (Join-Path $data '.git')
        { Get-AdventOfCodeData -Year 2026 -Day 3 -NoCommit } | Should -Throw '*Initialize-AdventOfCode.ps1*'
    }

    It 'commits through the save helpers unless -NoCommit' {
        Mock -ModuleName AdventOfCode Sync-AdventOfCodeDataRepository { }
        Mock -ModuleName AdventOfCode Save-AdventOfCodeDataChange { }
        $null = Get-AdventOfCodeData -Year 2026 -Day 4
        Should -Invoke -ModuleName AdventOfCode Sync-AdventOfCodeDataRepository -Times 1 -Exactly
        Should -Invoke -ModuleName AdventOfCode Save-AdventOfCodeDataChange -Times 1 -Exactly -ParameterFilter {
            $Message -eq 'feat: add 2026 day 4 input'
        }
    }
}

Describe 'ConvertFrom-AdventOfCodePage' {
    It 'keeps only the puzzle articles' {
        $result = ConvertFrom-AdventOfCodePage -Html $page
        ([regex]::Matches($result, '<article')).Count | Should -Be 2
        $result | Should -Not -Match 'Your puzzle answer'
    }

    It 'returns an empty string when there are no articles' {
        ConvertFrom-AdventOfCodePage -Html '<html></html>' | Should -BeNullOrEmpty
    }
}

Describe 'Get-AdventOfCodePuzzle' {
    BeforeEach {
        $script:data = Use-FakeDataRoot
        $env:AdventOfCodeCookie = 'test-cookie'
        Mock -ModuleName AdventOfCode Invoke-WebRequest { [pscustomobject]@{ Content = $page } }
        # Behave as if pandoc is not installed unless a test says otherwise
        Mock -ModuleName AdventOfCode Get-Command { } -ParameterFilter { $Name -eq 'pandoc' }
        Mock -ModuleName AdventOfCode Write-Warning { }
    }

    AfterEach {
        Remove-Item Env:\AdventOfCodeCookie -ErrorAction SilentlyContinue
    }

    It 'saves the HTML and warns when pandoc is missing' {
        $path = Get-AdventOfCodePuzzle -Year 2026 -Day 3 -NoCommit
        $path | Should -Be (Join-Path $data 'puzzles/2026/3.html')
        $path | Should -Exist
        Should -Invoke -ModuleName AdventOfCode Write-Warning -Times 1 -ParameterFilter { $Message -like '*pandoc*' }
    }

    It 'does not download again once both parts are cached' {
        $null = Get-AdventOfCodePuzzle -Year 2026 -Day 3 -NoCommit
        $null = Get-AdventOfCodePuzzle -Year 2026 -Day 3 -NoCommit
        Should -Invoke -ModuleName AdventOfCode Invoke-WebRequest -Times 1 -Exactly
    }

    It 'downloads again while only part 1 is cached' {
        $null = New-Item -ItemType Directory -Force -Path (Join-Path $data 'puzzles/2026')
        Set-Content -Path (Join-Path $data 'puzzles/2026/3.html') -Value $partOnePage
        $path = Get-AdventOfCodePuzzle -Year 2026 -Day 3 -NoCommit
        Should -Invoke -ModuleName AdventOfCode Invoke-WebRequest -Times 1 -Exactly
        ([regex]::Matches((Get-Content $path -Raw), '<article')).Count | Should -Be 2
    }

    It 'fails when the page has no puzzle description' {
        Mock -ModuleName AdventOfCode Invoke-WebRequest { [pscustomobject]@{ Content = '<html></html>' } }
        { Get-AdventOfCodePuzzle -Year 2026 -Day 3 -NoCommit } | Should -Throw '*No puzzle description*'
    }

    It 'converts to markdown with pandoc when available' -Skip:(-not (Get-Command pandoc -ErrorAction SilentlyContinue)) {
        Mock -ModuleName AdventOfCode Get-Command { Microsoft.PowerShell.Core\Get-Command pandoc -CommandType Application | Select-Object -First 1 } -ParameterFilter { $Name -eq 'pandoc' }
        $path = Get-AdventOfCodePuzzle -Year 2026 -Day 3 -NoCommit
        $path | Should -Be (Join-Path $data 'puzzles/2026/3.md')
        Get-Content $path -Raw | Should -Match 'Part Two'
    }

    It 'converts and commits markdown for an already downloaded description' -Skip:(-not (Get-Command pandoc -ErrorAction SilentlyContinue)) {
        Mock -ModuleName AdventOfCode Get-Command { Microsoft.PowerShell.Core\Get-Command pandoc -CommandType Application | Select-Object -First 1 } -ParameterFilter { $Name -eq 'pandoc' }
        Mock -ModuleName AdventOfCode Sync-AdventOfCodeDataRepository { }
        Mock -ModuleName AdventOfCode Save-AdventOfCodeDataChange { }
        $null = New-Item -ItemType Directory -Force -Path (Join-Path $data 'puzzles/2026')
        Set-Content -Path (Join-Path $data 'puzzles/2026/3.html') -Value (ConvertFrom-AdventOfCodePage -Html $page)

        $null = Get-AdventOfCodePuzzle -Year 2026 -Day 3

        Should -Invoke -ModuleName AdventOfCode Invoke-WebRequest -Times 0 -Exactly
        Should -Invoke -ModuleName AdventOfCode Save-AdventOfCodeDataChange -Times 1 -Exactly -ParameterFilter {
            $Path.Count -eq 1 -and $Path[0] -like '*3.md'
        }
    }
}

Describe 'Git steps for the data submodule' {
    BeforeEach {
        $script:data = Use-FakeDataRoot
        # Exit codes the mocked git returns, keyed by subcommand (default 0)
        $script:gitExit = @{}
        Mock -ModuleName AdventOfCode Invoke-AdventOfCodeGit {
            $exit = if ($gitExit.ContainsKey($Arguments[0])) { $gitExit[$Arguments[0]] } else { 0 }
            $output = if ($Arguments[0] -eq 'symbolic-ref' -and $exit -eq 0) { @('master') } else { @() }
            [pscustomobject]@{ ExitCode = $exit; Output = @($output) }
        }
        Mock -ModuleName AdventOfCode Write-Warning { }
    }

    Context 'Sync-AdventOfCodeDataRepository' {
        It 'switches a detached submodule to master, then fetches and fast-forwards' {
            $gitExit['symbolic-ref'] = 1
            InModuleScope AdventOfCode { Sync-AdventOfCodeDataRepository }
            Should -Invoke -ModuleName AdventOfCode Invoke-AdventOfCodeGit -Times 1 -Exactly -ParameterFilter { $Arguments -join ' ' -eq 'switch master' }
            Should -Invoke -ModuleName AdventOfCode Invoke-AdventOfCodeGit -Times 1 -Exactly -ParameterFilter { $Arguments -join ' ' -eq 'fetch --quiet origin' }
            Should -Invoke -ModuleName AdventOfCode Invoke-AdventOfCodeGit -Times 1 -Exactly -ParameterFilter { $Arguments -join ' ' -eq 'merge --quiet --ff-only origin/master' }
        }

        It 'does not switch when already on master' {
            InModuleScope AdventOfCode { Sync-AdventOfCodeDataRepository }
            Should -Invoke -ModuleName AdventOfCode Invoke-AdventOfCodeGit -Times 0 -ParameterFilter { $Arguments[0] -eq 'switch' }
        }

        It 'never uses git pull' {
            InModuleScope AdventOfCode { Sync-AdventOfCodeDataRepository }
            Should -Invoke -ModuleName AdventOfCode Invoke-AdventOfCodeGit -Times 0 -ParameterFilter { $Arguments[0] -eq 'pull' }
        }

        It 'throws when it cannot switch to master' {
            $gitExit['symbolic-ref'] = 1
            $gitExit['switch'] = 1
            { InModuleScope AdventOfCode { Sync-AdventOfCodeDataRepository } } | Should -Throw '*switch*master*'
        }

        It 'warns and skips the merge when offline' {
            $gitExit['fetch'] = 1
            InModuleScope AdventOfCode { Sync-AdventOfCodeDataRepository }
            Should -Invoke -ModuleName AdventOfCode Write-Warning -Times 1 -ParameterFilter { $Message -like '*fetch*' }
            Should -Invoke -ModuleName AdventOfCode Invoke-AdventOfCodeGit -Times 0 -ParameterFilter { $Arguments[0] -eq 'merge' }
        }
    }

    Context 'Save-AdventOfCodeDataChange' {
        It 'commits, pushes and stages the pointer in the parent repo' {
            $gitExit['diff'] = 1   # something is staged
            InModuleScope AdventOfCode { Save-AdventOfCodeDataChange -Path 'inputs/2026/5.txt' -Message 'feat: add 2026 day 5 input' }
            Should -Invoke -ModuleName AdventOfCode Invoke-AdventOfCodeGit -Times 1 -Exactly -ParameterFilter { $Arguments -join ' ' -eq 'add -- inputs/2026/5.txt' }
            Should -Invoke -ModuleName AdventOfCode Invoke-AdventOfCodeGit -Times 1 -Exactly -ParameterFilter { $Arguments -join ' ' -eq 'commit --quiet -m feat: add 2026 day 5 input' }
            Should -Invoke -ModuleName AdventOfCode Invoke-AdventOfCodeGit -Times 1 -Exactly -ParameterFilter { $Arguments -join ' ' -eq 'push --quiet' }
            Should -Invoke -ModuleName AdventOfCode Invoke-AdventOfCodeGit -Times 1 -Exactly -ParameterFilter {
                $Arguments -join ' ' -eq 'add -- data' -and $Path -eq (InModuleScope AdventOfCode { $script:RepoRoot })
            }
        }

        It 'does nothing more when the file was already committed' {
            InModuleScope AdventOfCode { Save-AdventOfCodeDataChange -Path 'inputs/2026/5.txt' -Message 'm' }
            Should -Invoke -ModuleName AdventOfCode Invoke-AdventOfCodeGit -Times 0 -ParameterFilter { $Arguments[0] -in 'commit', 'push' }
        }

        It 'warns but still stages the pointer when the push fails' {
            $gitExit['diff'] = 1
            $gitExit['push'] = 1
            InModuleScope AdventOfCode { Save-AdventOfCodeDataChange -Path 'inputs/2026/5.txt' -Message 'm' }
            Should -Invoke -ModuleName AdventOfCode Write-Warning -Times 1 -ParameterFilter { $Message -like '*push*' }
            Should -Invoke -ModuleName AdventOfCode Invoke-AdventOfCodeGit -Times 1 -Exactly -ParameterFilter { $Arguments -join ' ' -eq 'add -- data' }
        }

        It 'throws when the commit fails' {
            $gitExit['diff'] = 1
            $gitExit['commit'] = 1
            { InModuleScope AdventOfCode { Save-AdventOfCodeDataChange -Path 'inputs/2026/5.txt' -Message 'm' } } | Should -Throw '*commit*'
        }
    }

    Context 'Get-AdventOfCodeInputPath' {
        BeforeEach {
            $env:AdventOfCodeCookie = 'test-cookie'
            Mock -ModuleName AdventOfCode Invoke-WebRequest { [pscustomobject]@{ Content = "42`n" } }
        }

        AfterEach {
            Remove-Item Env:\AdventOfCodeCookie -ErrorAction SilentlyContinue
        }

        It 'uses an input another machine already pushed instead of downloading it' {
            # The fetch/merge "brings in" the file
            Mock -ModuleName AdventOfCode Sync-AdventOfCodeDataRepository {
                $file = Join-Path $data 'inputs/2026/6.txt'
                $null = New-Item -ItemType Directory -Force -Path (Split-Path $file)
                Set-Content -Path $file -Value 'from other machine'
            }
            Get-AdventOfCodeData -Year 2026 -Day 6 | Should -Be 'from other machine'
            Should -Invoke -ModuleName AdventOfCode Invoke-WebRequest -Times 0 -Exactly
        }
    }
}