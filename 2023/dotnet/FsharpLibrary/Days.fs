namespace Days

open Helpers.AdventDataFetcher

module Answers =
    open System
    open System.Text.RegularExpressions
    open System.Linq

    let calibrationRecovery input =
        Regex.Matches(input, @"\d")
        |> fun numbers ->
            (let intString = $"{numbers.FirstOrDefault()}{numbers.LastOrDefault()}"
             printfn "Trying to convert input: %A, to int: %A" input intString

             match Int32.TryParse(intString) with
             | true, num -> num
             | _ -> 0)

    let wordsToNumbers input =

        let regexMatchReplacerFunction (numberWordMatch: Match) =
            match numberWordMatch.ToString() with
            | "eightwo" -> "82"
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

        // Regex.Matches(input, @"([1-9]|one|two|three|four|five|six|seven|eight|nine)", regexMatchReplacerFunction)
        Regex.Matches(input, @"(eightwo|one|two|three|four|five|six|seven|eight|nine)")
        |> Seq.map (fun numberWords ->
            printfn "Found %s" (numberWords.Value)

            Regex.Replace(
                numberWords.Value,
                @"(eightwo|one|two|three|four|five|six|seven|eight|nine)",
                regexMatchReplacerFunction
            ))
        |> fun j -> String.concat "" j

    let Day1_1 =
        getInputData ((getFunctionInfo ()).get ())
        |> Seq.map calibrationRecovery
        |> Seq.sum
        |> fun output ->
            (printfn "Day 1 part 1 Output: %d" output
             output)

    let Day1_2 =
        getInputData ((getFunctionInfo ()).get ())
        |> Seq.map (fun input ->
            let output = wordsToNumbers input
            eprintfn "wordsToNumbers input: %A,\n wordsToNumbers output: %A" input output
            output)
        |> Seq.map (fun input ->
            let output = calibrationRecovery input
            eprintfn "calibrationRecovery input: %A,\n calibrationRecovery output: %A" input output
            output)
        |> Seq.sum
        |> fun output -> printfn "Day 1 part 2 Output: %A" output

    type Day2_GameSet = { Red: int; Blue: int; Green: int }

    type Day2_Game =
        { GameId: int
          Games: Day2_GameSet array }

    // [<InlineData("Game 5: 6 red, 1 blue, 3 green; 2 blue, 1 red, 2 green", 5, 7, 3, 5)>]
    let parseDay2GameLine input =
        let idMatch = Regex.Match(input, @"Game (\d+)")

        let gamesPortion = Regex.Replace(input, @"Game \d+:\s+", "")

        let parsedGames =
            gamesPortion.Split(";")
            |> Seq.map (fun game ->
                let mutable r = 0
                let mutable b = 0
                let mutable g = 0

                Regex.Matches(game, @"(\d+) (\w+)")
                |> Seq.iter (fun m ->
                    match m.Groups.[2].Value with
                    | "red" -> r <- r + (m.Groups.[1].Value |> int)
                    | "blue" -> b <- b + (m.Groups.[1].Value |> int)
                    | "green" -> g <- g + (m.Groups.[1].Value |> int)
                    | _ -> ())

                { Red = r; Blue = b; Green = g })
            |> Seq.toArray

        { GameId = (idMatch.Groups[1].Value |> int)
          Games = parsedGames }

    //   Red = r
    //   Blue = b
    //   Green = g }

    // let isDay2GameValid gameInput =


    // Count the sum of the game ids of the possible games
    let Day2_1 =
        let gameRule = { Red = 12; Blue = 14; Green = 13 }

        getInputData ((getFunctionInfo ()).get ())
        |> Seq.map parseDay2GameLine
        |> Seq.filter (fun gameList ->
            gameList.Games.All(fun game ->
                game.Red <= gameRule.Red
                && game.Blue <= gameRule.Blue
                && game.Green <= gameRule.Green))
        |> Seq.sumBy (fun item -> item.GameId)
        |> fun answer ->
            printfn "day 2 part 1 answer: %A" answer
            answer

    let findMinimumAmountFromList gameList =
        let minimumRed = gameList.Games.MaxBy(fun game -> game.Red) |> fun game -> game.Red

        let minimumBlue =
            gameList.Games.MaxBy(fun game -> game.Blue) |> fun game -> game.Blue

        let minimumGreen =
            gameList.Games.MaxBy(fun game -> game.Green) |> fun game -> game.Green

        { Red = minimumRed
          Blue = minimumBlue
          Green = minimumGreen }

    let findGamePower games =
        let output = games.Red * games.Blue * games.Green
        printfn "game power: %A" output
        output

    // Sum the minimum number of cubes needed to make each game possible
    let Day2_2 =
        let gameRule = { Red = 12; Blue = 14; Green = 13 }

        getInputData ((getFunctionInfo ()).get ())
        |> Seq.map parseDay2GameLine
        |> Seq.map findMinimumAmountFromList
        |> Seq.map findGamePower
        |> Seq.sum
        |> fun answer ->
            printfn "day 2 part 2 answer: %A" answer
            answer
