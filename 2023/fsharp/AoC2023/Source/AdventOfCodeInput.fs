namespace Helpers

/// Puzzle input from the repository's private data submodule (data/inputs/<year>/<day>.txt).
/// Missing inputs are downloaded by the shared fetcher, tools/aoc.ps1, which prints the file path.
module AdventOfCodeInput =
    open System
    open System.Diagnostics
    open System.IO

    /// Repository root: this file lives in <repo>/2023/fsharp/AoC2023/Source
    let repoRoot =
        Path.GetFullPath(Path.Combine(__SOURCE_DIRECTORY__, "..", "..", "..", ".."))

    let private fetch (year: int) (day: int) =
        let fetcher = Path.Combine(repoRoot, "tools", "aoc.ps1")

        let startInfo =
            ProcessStartInfo(
                "pwsh",
                $"-NoProfile -File \"{fetcher}\" -Year {year} -Day {day}",
                RedirectStandardOutput = true,
                UseShellExecute = false
            )

        use proc = Process.Start startInfo
        let output = proc.StandardOutput.ReadToEnd()
        proc.WaitForExit()

        if proc.ExitCode <> 0 then
            failwith $"tools/aoc.ps1 failed for {year} day {day}"

        // The fetcher prints the file path as its last line
        output.Split([| '\r'; '\n' |], StringSplitOptions.RemoveEmptyEntries) |> Array.last

    /// Path to the cached input, fetching it first when it is not cached yet
    let path (year: int) (day: int) =
        let cached = Path.Combine(repoRoot, "data", "inputs", string year, $"{day}.txt")
        if File.Exists cached then cached else fetch year day

    /// Lines of the puzzle input for a year and day
    let lines (year: int) (day: int) = File.ReadLines(path year day)
