# Advent Of Code

My advent of code work throughs.

## Organization

This repo is sorted first by year and then by language:

```
2022/fsharp/                 F# scripts (dotnet fsi dayN.fsx)
2023/fsharp/AoC2023/         F# library (Source/) and xunit tests (Test/)
2024/lua/                    Lua days, mini.test tests in tests/ (make test)
2026/powershell/AoC2026/     PowerShell module (Source/) and Pester tests (Test/)
tools/                       shared input fetcher used by every language
data/                        private submodule with inputs and puzzle text
```

## Inputs and puzzle text

[Advent of Code asks](https://adventofcode.com/about) that puzzle inputs and puzzle text not be
republished, so they live in a private repository mounted as the `data/` submodule:

- `data/inputs/<year>/<day>.txt`
- `data/puzzles/<year>/<day>.md` (or `.html` when pandoc is not installed)

Every language gets its input through the same fetcher, which reads the cached file or downloads
it (needs the `AdventOfCodeCookie` environment variable), then commits and pushes it to the data
repository and stages the updated submodule pointer here:

```powershell
Import-Module ./tools/AdventOfCode
aoc -Year 2026 -Day 3                               # input lines
Get-AdventOfCodePuzzle -Year 2026 -Day 3            # path to the puzzle description

pwsh -NoProfile -File tools/aoc.ps1 -Year 2026 -Day 3            # any language: prints the input path
pwsh -NoProfile -File tools/aoc.ps1 -Year 2026 -Day 3 -Puzzle    # prints the puzzle path
```

## Setup on a new machine

```powershell
git clone --recurse-submodules git@github.com:derekthecool/AdventOfCode.git
pwsh -File AdventOfCode/tools/Initialize-AdventOfCode.ps1
```

`Initialize-AdventOfCode.ps1` is safe to run any time: it initializes `data/`, attaches it to
`master` and sets the git options that keep the submodule in step on pull and push. With my
dotfiles, `Get-AdventOfCodeConfiguration` does both steps.

## Running tests

From the repository root:

```powershell
Invoke-Pester                      # PowerShell: 2026 and the tools/ fetcher (never runs git)
dotnet test                        # F#: 2022 scripts and 2023 (AdventOfCode.sln)
make -C 2024/lua test              # Lua: 2024 with mini.test in headless Neovim
```

- 2022 days are scripts that print their answers, so their tests only check that each
  `dayN.fsx` runs to completion; run one directly with `dotnet fsi 2022/fsharp/day1.fsx`.
- Tests that need the real input are tagged `RealInput`; Pester skips them when `data/` is not
  initialized, and the F# tests fail with a hint to run `tools/Initialize-AdventOfCode.ps1`.
  Tests never download inputs.
- The save flow against real git repositories is opt-in:
  `Invoke-Pester ./tools/AdventOfCode/Test/AdventOfCode.GitIntegration.ps1`
