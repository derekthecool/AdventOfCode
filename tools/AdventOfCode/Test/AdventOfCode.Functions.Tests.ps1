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

Describe 'Saving into the data submodule' {
    BeforeAll {
        # Real git: a bare "remote" for the data repo and a parent repo holding it as a submodule
        $env:GIT_AUTHOR_NAME = $env:GIT_COMMITTER_NAME = 'AoC Test'
        $env:GIT_AUTHOR_EMAIL = $env:GIT_COMMITTER_EMAIL = 'aoc-test@example.invalid'

        $script:remote = Join-Path $TestDrive 'remote.git'
        $seed = Join-Path $TestDrive 'seed'
        $script:parent = Join-Path $TestDrive 'parent'

        git init -q --bare -b master $remote
        git init -q -b master $seed
        Set-Content (Join-Path $seed 'README.md') 'data'
        git -C $seed add README.md
        git -C $seed commit -q -m 'seed'
        git -C $seed push -q $remote master

        git init -q -b master $parent
        git -C $parent -c protocol.file.allow=always submodule add -q -b master $remote data 2>$null
        git -C $parent commit -q -m 'add data submodule'

        # Leave the submodule detached, the way `git submodule update` does
        git -C (Join-Path $parent 'data') checkout -q --detach

        InModuleScope AdventOfCode -Parameters @{ Root = $parent } {
            param($Root)
            $script:RepoRoot = $Root
            $script:DataRoot = Join-Path $Root 'data'
        }

        $env:AdventOfCodeCookie = 'test-cookie'
        Mock -ModuleName AdventOfCode Invoke-WebRequest { [pscustomobject]@{ Content = "42`n" } }
        $script:path = Get-AdventOfCodeInputPath -Year 2026 -Day 5
    }

    AfterAll {
        'GIT_AUTHOR_NAME', 'GIT_COMMITTER_NAME', 'GIT_AUTHOR_EMAIL', 'GIT_COMMITTER_EMAIL', 'AdventOfCodeCookie' |
            ForEach-Object { Remove-Item "Env:\$_" -ErrorAction SilentlyContinue }
    }

    It 'moves the submodule from a detached HEAD onto master' {
        git -C (Join-Path $parent 'data') symbolic-ref --short HEAD | Should -Be 'master'
    }

    It 'commits the new input in the data repo' {
        git -C (Join-Path $parent 'data') log -1 --format=%s | Should -Be 'feat: add 2026 day 5 input'
    }

    It 'pushes the commit to the data remote' {
        git -C $remote log -1 --format=%s master | Should -Be 'feat: add 2026 day 5 input'
    }

    It 'stages the new submodule pointer in the parent repo' {
        git -C $parent diff --cached --name-only | Should -Contain 'data'
    }

    It 'uses an input another machine already pushed instead of downloading it' {
        $other = Join-Path $TestDrive 'other-machine'
        git clone -q $remote $other
        $null = New-Item -ItemType Directory -Force -Path (Join-Path $other 'inputs/2026')
        Set-Content -Path (Join-Path $other 'inputs/2026/6.txt') -Value 'from other machine'
        git -C $other add inputs
        git -C $other commit -q -m 'other machine input'
        git -C $other push -q

        Get-AdventOfCodeData -Year 2026 -Day 6 | Should -Be 'from other machine'
        Should -Invoke -ModuleName AdventOfCode Invoke-WebRequest -Times 0 -Exactly
    }

    It 'does not commit again when the file is already saved' {
        $before = git -C $remote rev-parse master
        $null = Get-AdventOfCodeInputPath -Year 2026 -Day 5 -Force
        git -C $remote rev-parse master | Should -Be $before
    }
}
