<#
Opt-in integration tests: these create real git repositories and run git, so this file is not
named *.Tests.ps1 and plain Invoke-Pester never discovers it.

Run them explicitly when changing the save flow:
    Invoke-Pester ./tools/AdventOfCode/Test/AdventOfCode.GitIntegration.ps1
#>
BeforeAll {
    Import-Module (Join-Path -Path $PSScriptRoot -ChildPath '..' -AdditionalChildPath 'AdventOfCode.psd1') -Force
}

Describe 'Saving into the data submodule with real git' {
    BeforeAll {
        # Real git: a bare "remote" for the data repo and a parent repo holding it as a submodule
        $env:GIT_AUTHOR_NAME = $env:GIT_COMMITTER_NAME = 'AoC Test'
        $env:GIT_AUTHOR_EMAIL = $env:GIT_COMMITTER_EMAIL = 'aoc-test@example.invalid'
        # Fewer git processes: no background maintenance and no submodule recursion in the test repos
        $env:GIT_CONFIG_COUNT = '3'
        $env:GIT_CONFIG_KEY_0 = 'maintenance.auto'; $env:GIT_CONFIG_VALUE_0 = 'false'
        $env:GIT_CONFIG_KEY_1 = 'gc.auto'; $env:GIT_CONFIG_VALUE_1 = '0'
        $env:GIT_CONFIG_KEY_2 = 'submodule.recurse'; $env:GIT_CONFIG_VALUE_2 = 'false'

        $script:remote = Join-Path $TestDrive 'remote.git'
        $script:parent = Join-Path $TestDrive 'parent'

        # `git submodule add` costs seconds on Windows; the code under test only needs a clone at
        # data/ with an origin, registered as a gitlink in the parent
        git init -q --bare -b master $remote
        git init -q -b master $parent
        $dataRepo = Join-Path $parent 'data'
        git clone -q $remote $dataRepo 2>$null
        [IO.File]::WriteAllText((Join-Path $dataRepo 'README.md'), "data`n")
        git -C $dataRepo add README.md
        git -C $dataRepo commit -q -m 'seed'
        git -C $dataRepo push -q -u origin master
        [IO.File]::WriteAllText((Join-Path $parent '.gitmodules'), "[submodule `"data`"]`n`tpath = data`n`turl = $($remote -replace '\\', '/')`n")
        git -C $parent -c advice.addEmbeddedRepo=false add .gitmodules data 2>$null
        git -C $parent commit -q -m 'add data submodule'

        # Leave the submodule detached, the way `git submodule update` does
        git -C $dataRepo checkout -q --detach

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
        'GIT_AUTHOR_NAME', 'GIT_COMMITTER_NAME', 'GIT_AUTHOR_EMAIL', 'GIT_COMMITTER_EMAIL', 'AdventOfCodeCookie',
        'GIT_CONFIG_COUNT', 'GIT_CONFIG_KEY_0', 'GIT_CONFIG_VALUE_0', 'GIT_CONFIG_KEY_1', 'GIT_CONFIG_VALUE_1', 'GIT_CONFIG_KEY_2', 'GIT_CONFIG_VALUE_2' |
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
        [IO.File]::WriteAllText((Join-Path $other 'inputs/2026/6.txt'), "from other machine`n")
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
