function Get-AdventOfCodeInputPath
{
    <#
    .SYNOPSIS
    Return the path of the cached puzzle input, downloading it into the data submodule first if needed.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [ValidateRange(2015, 2100)]
        [int]$Year,

        [Parameter(Mandatory)]
        [ValidateRange(1, 25)]
        [int]$Day,

        # Download again even when a cached copy exists
        [switch]$Force,

        # Do not commit/push the new file in the data submodule
        [switch]$NoCommit
    )

    Assert-AdventOfCodeDataReady

    $path = Join-Path -Path $script:DataRoot -ChildPath 'inputs' -AdditionalChildPath "$Year", "$Day.txt"

    if ((Test-Path -Path $path) -and -not $Force)
    {
        Write-Verbose "Using cached input: $path"
        return $path
    }

    if (-not $NoCommit)
    {
        Sync-AdventOfCodeDataRepository

        # Another machine may already have saved it
        if ((Test-Path -Path $path) -and -not $Force)
        {
            Write-Verbose "Using cached input after pulling the data submodule: $path"
            return $path
        }
    }

    $content = Invoke-AdventOfCodeRequest -Uri "https://adventofcode.com/$Year/day/$Day/input"
    Write-AdventOfCodeFile -Path $path -Content $content
    Write-Verbose "Saved input to: $path"

    if (-not $NoCommit)
    {
        Save-AdventOfCodeDataChange -Path $path -Message "feat: add $Year day $Day input"
    }

    $path
}

function Get-AdventOfCodeData
{
    <#
    .SYNOPSIS
    Return the puzzle input lines for a year and day, downloading and caching them in the data submodule.
    #>
    [CmdletBinding()]
    [Alias('aoc')]
    param(
        [Parameter(Mandatory)]
        [ValidateRange(2015, 2100)]
        [int]$Year,

        [Parameter(Mandatory)]
        [ValidateRange(1, 25)]
        [int]$Day,

        [switch]$Force,

        [switch]$NoCommit
    )

    Get-Content -Path (Get-AdventOfCodeInputPath -Year $Year -Day $Day -Force:$Force -NoCommit:$NoCommit)
}

function Get-AdventOfCodePuzzle
{
    <#
    .SYNOPSIS
    Save the puzzle description for a year and day into the data submodule and return its path.

    .DESCRIPTION
    Keeps the raw <article> HTML as <day>.html and, when pandoc is installed, converts it to <day>.md
    (the returned path). Part 2 only appears once part 1 is solved, so a cached copy holding only
    part 1 is downloaded again.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [ValidateRange(2015, 2100)]
        [int]$Year,

        [Parameter(Mandatory)]
        [ValidateRange(1, 25)]
        [int]$Day,

        [switch]$Force,

        [switch]$NoCommit
    )

    Assert-AdventOfCodeDataReady

    $directory = Join-Path -Path $script:DataRoot -ChildPath 'puzzles' -AdditionalChildPath "$Year"
    $htmlPath = Join-Path -Path $directory -ChildPath "$Day.html"
    $markdownPath = Join-Path -Path $directory -ChildPath "$Day.md"
    $pandoc = Get-Command -Name pandoc -CommandType Application -ErrorAction SilentlyContinue |
        Select-Object -First 1

    $getCachedParts = {
        if (Test-Path -Path $htmlPath) { Get-AdventOfCodeArticleCount -Html "$(Get-Content -Path $htmlPath -Raw)" } else { 0 }
    }
    $needsDownload = $Force -or (& $getCachedParts) -lt 2
    $needsMarkdown = { $pandoc -and ($needsDownload -or -not (Test-Path -Path $markdownPath)) }

    if (($needsDownload -or (& $needsMarkdown)) -and -not $NoCommit)
    {
        Sync-AdventOfCodeDataRepository
        # Another machine may already have saved both parts
        $needsDownload = $Force -or (& $getCachedParts) -lt 2
    }

    if ($needsDownload)
    {
        $page = Invoke-AdventOfCodeRequest -Uri "https://adventofcode.com/$Year/day/$Day"
        $articles = ConvertFrom-AdventOfCodePage -Html $page
        if (-not $articles)
        {
            throw "No puzzle description found at https://adventofcode.com/$Year/day/$Day"
        }

        Write-AdventOfCodeFile -Path $htmlPath -Content $articles
        Write-Verbose "Saved $(Get-AdventOfCodeArticleCount -Html $articles) part(s) to: $htmlPath"
    }

    $saved = @()
    if ($needsDownload) { $saved += $htmlPath }
    if (& $needsMarkdown)
    {
        & $pandoc.Source --from html --to gfm --wrap none --output $markdownPath $htmlPath
        if ($LASTEXITCODE -ne 0)
        {
            throw "pandoc failed to convert $htmlPath"
        }
        $saved += $markdownPath
    }
    elseif (-not $pandoc)
    {
        Write-Warning ('pandoc not found; saved HTML only. Install it with: ' +
            $(if ($IsWindows) { 'winget install JohnMacFarlane.Pandoc' } elseif ($IsMacOS) { 'brew install pandoc' } else { 'your package manager (e.g. pacman -S pandoc)' }))
    }

    if ($saved -and -not $NoCommit)
    {
        Save-AdventOfCodeDataChange -Path $saved -Message "feat: add $Year day $Day puzzle description"
    }

    if ($pandoc) { $markdownPath } else { $htmlPath }
}

function ConvertFrom-AdventOfCodePage
{
    <#
    .SYNOPSIS
    Extract the puzzle description <article> blocks from an Advent of Code day page.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string]$Html
    )

    $found = [regex]::Matches($Html, '(?s)<article class="day-desc">.*?</article>')
    ($found | ForEach-Object Value) -join "`n"
}

function Get-AdventOfCodeArticleCount
{
    [CmdletBinding()]
    [OutputType([int])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string]$Html
    )

    [regex]::Matches($Html, '<article class="day-desc">').Count
}
