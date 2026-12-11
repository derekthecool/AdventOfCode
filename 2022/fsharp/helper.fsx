open System.Diagnostics
open System.IO
open System.Text.RegularExpressions

let print_advent_information day part =
    printfn "\n\nAdvent of code day %d, part %d results" day part

/// Repository root: this script lives in <repo>/2022/fsharp
let repoRoot = Path.GetFullPath(Path.Combine(__SOURCE_DIRECTORY__, "..", ".."))

/// Path to the cached puzzle input in the data submodule. When it is not cached yet the
/// repository's shared fetcher (tools/aoc.ps1) downloads it and prints the path.
let inputPath (year: int) (day: int) =
    let cached =
        Path.Combine(repoRoot, "data", "inputs", string year, $"{day}.txt")

    if File.Exists cached then
        cached
    else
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
        output.Split([| '\r'; '\n' |], System.StringSplitOptions.RemoveEmptyEntries)
        |> Array.last

/// Simple function to read a text file from the advent of code input. Simply
/// just call the function with the number day you want.
let getLinesFromFileByDayNumber (dayNumber: int) =
    File.ReadLines(inputPath 2022 dayNumber)
