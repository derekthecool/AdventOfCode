namespace Days

open Helpers.AdventDataFetcher

module Answers =
    open System.Text.RegularExpressions

    let calibrationRecovery input =
        Regex.Matches(input, @"\d")
        |> Seq.toArray
        |> fun numbers -> ($"{numbers[0]}{numbers[numbers.Length - 1]}" |> int)

    let wordsToNumbers input =

        let regexMatchReplacerFunction (numberWordMatch: Match) =
            match numberWordMatch.ToString() with
            | "one" -> "1"
            | "two" -> "2"
            | "three" -> "3"
            | "four" -> "4"
            | "five" -> "5"
            | "six" -> "6"
            | "seven" -> "7"
            | "eight" -> "8"
            | "nine" -> "9"
            | _ -> "0"

        Regex.Replace(input, @"(one|two|three|four|five|six|seven|eight|nine)", regexMatchReplacerFunction)

    let Day1_1 =
        getInputData ((getFunctionInfo ()).get ())
        |> Seq.map calibrationRecovery
        |> Seq.sum
        |> fun output -> printfn "Day 1 part 1 Output: %A" output

    let Day1_2 =
        getInputData ((getFunctionInfo ()).get ())
        |> Seq.map (fun input -> 
            let output = wordsToNumbers input
            eprintfn "input: %A,\n output: %A\n\n" input output
            output
        )
        |> Seq.map (fun input ->
            let output = calibrationRecovery input
            eprintfn "input: %A,\n output: %A\n\n" input output
            output
        )
        |> Seq.sum
        |> fun output -> printfn "Day 1 part 2 Output: %A" output

    let Day2 =
        let tracer = (getFunctionInfo ()).get ()
        printfn "tracer: %A" tracer
