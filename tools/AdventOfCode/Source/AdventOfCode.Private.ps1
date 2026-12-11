# Private helpers for the AdventOfCode module. Not exported.

function Assert-AdventOfCodeDataReady
{
    [CmdletBinding()]
    param()

    # An initialized submodule has a .git file (or folder) at its root
    if (-not (Test-Path -Path (Join-Path -Path $script:DataRoot -ChildPath '.git')))
    {
        $initScript = Join-Path -Path $script:RepoRoot -ChildPath 'tools' -AdditionalChildPath 'Initialize-AdventOfCode.ps1'
        throw "The data submodule at '$script:DataRoot' is not initialized. Run: pwsh -File '$initScript'"
    }
}

function Invoke-AdventOfCodeGit
{
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Path,

        [Parameter(Mandatory)]
        [string[]]$Arguments
    )

    # Keep git chatter off the success stream so callers (and tools/aoc.ps1) only output what they return.
    # Skip the background `git maintenance run --auto` that commit/merge/fetch start: every extra git
    # process is slow on machines with endpoint protection, and the data repo is tiny.
    $output = & git -C $Path -c maintenance.auto=false -c gc.auto=0 @Arguments 2>&1
    $exitCode = $LASTEXITCODE
    $output | ForEach-Object { Write-Verbose "git $($Arguments -join ' '): $_" }
    [pscustomobject]@{
        ExitCode = $exitCode
        Output   = @($output | ForEach-Object { "$_" })
    }
}

function Sync-AdventOfCodeDataRepository
{
    <#
    .SYNOPSIS
    Put the data submodule on its master branch and fast-forward it, before new files are written.
    #>
    [CmdletBinding()]
    param()

    $branch = Invoke-AdventOfCodeGit -Path $script:DataRoot -Arguments 'symbolic-ref', '--quiet', '--short', 'HEAD'
    if ($branch.ExitCode -ne 0 -or $branch.Output[0] -ne 'master')
    {
        # Submodule updates leave a detached HEAD; commits made there are easy to lose
        Write-Verbose "Switching data submodule to master"
        $switch = Invoke-AdventOfCodeGit -Path $script:DataRoot -Arguments 'switch', 'master'
        if ($switch.ExitCode -ne 0)
        {
            throw "Could not switch '$script:DataRoot' to master: $($switch.Output -join ' ')"
        }
    }

    # fetch + merge rather than pull: with submodule.recurse set, pull also runs the
    # `git submodule update` shell script, which costs seconds on Windows
    $fetch = Invoke-AdventOfCodeGit -Path $script:DataRoot -Arguments 'fetch', '--quiet', 'origin'
    if ($fetch.ExitCode -ne 0)
    {
        Write-Warning "Could not fetch the data submodule (offline?): $($fetch.Output -join ' ')"
        return
    }

    $merge = Invoke-AdventOfCodeGit -Path $script:DataRoot -Arguments 'merge', '--quiet', '--ff-only', 'origin/master'
    if ($merge.ExitCode -ne 0)
    {
        Write-Warning "Could not fast-forward the data submodule: $($merge.Output -join ' ')"
    }
}

function Save-AdventOfCodeDataChange
{
    <#
    .SYNOPSIS
    Commit and push new files in the data submodule, then stage the updated submodule pointer in the parent repo.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string[]]$Path,

        [Parameter(Mandatory)]
        [string]$Message
    )

    $add = Invoke-AdventOfCodeGit -Path $script:DataRoot -Arguments (@('add', '--') + $Path)
    if ($add.ExitCode -ne 0)
    {
        throw "git add failed in '$script:DataRoot': $($add.Output -join ' ')"
    }

    # Nothing staged means the file was already committed
    $staged = Invoke-AdventOfCodeGit -Path $script:DataRoot -Arguments 'diff', '--cached', '--quiet'
    if ($staged.ExitCode -eq 0)
    {
        Write-Verbose "No data changes to commit"
        return
    }

    $commit = Invoke-AdventOfCodeGit -Path $script:DataRoot -Arguments 'commit', '--quiet', '-m', $Message
    if ($commit.ExitCode -ne 0)
    {
        throw "git commit failed in '$script:DataRoot': $($commit.Output -join ' ')"
    }

    $push = Invoke-AdventOfCodeGit -Path $script:DataRoot -Arguments 'push', '--quiet'
    if ($push.ExitCode -ne 0)
    {
        Write-Warning "Committed but could not push the data submodule; push it later: $($push.Output -join ' ')"
    }

    $null = Invoke-AdventOfCodeGit -Path $script:RepoRoot -Arguments 'add', '--', (Split-Path -Path $script:DataRoot -Leaf)
}

function Invoke-AdventOfCodeRequest
{
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Uri
    )

    $cookie = $env:AdventOfCodeCookie
    if (-not $cookie)
    {
        throw 'AdventOfCodeCookie environment variable is missing.'
    }

    $headers = @{ Cookie = "session=$cookie" }

    Write-Verbose "Requesting $Uri"
    (Invoke-WebRequest -Uri $Uri -Headers $headers -UserAgent $script:UserAgent -ErrorAction Stop).Content
}

function Write-AdventOfCodeFile
{
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Path,

        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string]$Content
    )

    $directory = Split-Path -Path $Path -Parent
    if (-not (Test-Path -Path $directory))
    {
        Write-Verbose "Creating directory: $directory"
        $null = New-Item -ItemType Directory -Force -Path $directory
    }

    # Write exactly what the server sent: no BOM, no line-ending conversion
    [System.IO.File]::WriteAllText($Path, $Content, [System.Text.UTF8Encoding]::new($false))
}
