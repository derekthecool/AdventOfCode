/// The 2022 days are F# scripts that print their answers rather than library functions, so these
/// tests run each script with `dotnet fsi` and check it completes. They do not check answers.
module Tests

open System
open System.Diagnostics
open System.IO
open Xunit

/// <repo>/2022/fsharp, found from this source file's location (<repo>/2022/fsharp/Test)
let scriptDirectory =
    Path.GetFullPath(Path.Combine(__SOURCE_DIRECTORY__, ".."))

let repoRoot = Path.GetFullPath(Path.Combine(scriptDirectory, "..", ".."))

let runScript (day: int) =
    let script = Path.Combine(scriptDirectory, $"day{day}.fsx")

    let startInfo =
        ProcessStartInfo(
            "dotnet",
            $"fsi \"{script}\"",
            RedirectStandardOutput = true,
            RedirectStandardError = true,
            UseShellExecute = false
        )

    use proc = Process.Start startInfo
    // Read both streams concurrently so a full stderr buffer cannot block the script
    let stdout = proc.StandardOutput.ReadToEndAsync()
    let stderr = proc.StandardError.ReadToEndAsync()

    if not (proc.WaitForExit(int (TimeSpan.FromMinutes 3.0).TotalMilliseconds)) then
        proc.Kill true
        failwith $"day{day}.fsx did not finish within 3 minutes"

    proc.ExitCode, stdout.Result, stderr.Result

[<Theory>]
[<Trait("Category", "RealInput")>]
[<InlineData(1)>]
[<InlineData(2)>]
[<InlineData(3)>]
[<InlineData(4)>]
[<InlineData(5)>]
[<InlineData(6)>]
[<InlineData(7)>]
// TODO: (Derek Lomax) Fri 11 Dec 2026, day 8 is in progress and the script does not compile yet
[<InlineData(8, Skip = "TODO: day 8 in progress; day8.fsx does not compile yet")>]
let ``Day script runs to completion`` (day: int) =
    // Never let a test download (and commit) an input: require it to be in the data submodule
    let input = Path.Combine(repoRoot, "data", "inputs", "2022", $"{day}.txt")

    Assert.True(
        File.Exists input,
        $"Missing {input}. Run tools/Initialize-AdventOfCode.ps1 to set up the data submodule."
    )

    let exitCode, stdout, stderr = runScript day
    Assert.True((exitCode = 0), $"day{day}.fsx exited with {exitCode}:\n{stderr}")
    Assert.False(String.IsNullOrWhiteSpace stdout, $"day{day}.fsx printed nothing")
