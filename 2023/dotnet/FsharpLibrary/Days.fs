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
            | "eighthree" -> "83"
            | "oneight" -> "18"
            | "threeight" -> "38"
            | "sevenine" -> "79"
            | "nineight" -> "98"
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

        Regex.Replace(
            input,
            @"(eightwo|eighthree|oneight|threeight|sevenine|nineight|one|two|three|four|five|six|seven|eight|nine)",
            regexMatchReplacerFunction
        )

    let wordsToNumbersSimple input =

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

    let scanLeftToRightAndRightToLeftForNumberWords input =
        let leftSideStarter =
            Regex.Match(input, @"(\d|one|two|three|four|five|six|seven|eight|nine)")
            |> fun m -> wordsToNumbersSimple m.Groups[1].Value

        let rightSideStarter =
            Regex.Match(input, @"(\d|one|two|three|four|five|six|seven|eight|nine)", RegexOptions.RightToLeft)
            |> fun m -> wordsToNumbersSimple m.Groups[1].Value

        printfn "left: %A, right: %A" leftSideStarter rightSideStarter
        let output = sprintf "%s%s" leftSideStarter rightSideStarter
        printfn "scanLeftToRightAndRightToLeftForNumberWords output: %A" output
        output


    let Day1_1 =
        getInputData ((getFunctionInfo ()).get ())
        |> Seq.map calibrationRecovery
        |> Seq.sum
        |> fun output ->
            (printfn "Day 1 part 1 answer: %d" output
             output)

    let Day1_2 =
        getInputData ((getFunctionInfo ()).get ())
        |> Seq.map scanLeftToRightAndRightToLeftForNumberWords
        |> Seq.map calibrationRecovery
        |> Seq.sum
        |> fun output ->
            printfn "Day 1 part 2 answer: %A" output
            output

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
        getInputData ((getFunctionInfo ()).get ())
        |> Seq.map parseDay2GameLine
        |> Seq.map findMinimumAmountFromList
        |> Seq.map findGamePower
        |> Seq.sum
        |> fun answer ->
            printfn "day 2 part 2 answer: %A" answer
            answer

    type MachinePartNumber =
        { Number: int
          Symbols: char array
          IsPartNumber: bool }

    let findNumbers (text: string array) =
        // let firstLine = text[0]
        // let secondLine = text[1]
        // let thirdLine = text[2]
        let firstLine, secondLine, thirdLine = text[0], text[1], text[2]

        Regex.Matches(secondLine, @"\d+")
        |> Seq.map (fun (regexMatch: Match) ->

            // // let length = regexMatch.Length
            // let length =
            //     match regexMatch.Length with
            //     | 0 -> 0
            //     | x when x >= x + 1 -> x
            //     | x -> x
            //     | _ -> 0
            //
            // // Find the safe index value to not go past string boundaries
            // let index =
            //     match regexMatch.Index with
            //     | 0 -> 0
            //     | x when x <= length -> x - 1
            //     | _ -> 0
            //
            let length = regexMatch.Length
            let index = max 0 (min regexMatch.Index (secondLine.Length - 1))

            let surroundingSymbols =
                [ firstLine.Substring(index, length)
                  thirdLine.Substring(index, length)
                  if index > 0 then secondLine.[index - 1].ToString() else ""
                  if index + length < secondLine.Length then
                      secondLine.[index + length].ToString()
                  else
                      "" ]
                |> Seq.collect id
                |> Seq.toArray
                |> Array.filter (fun x ->
                    match x with
                    | x when Char.IsDigit(x) -> false
                    | x when x = '.' -> false
                    | _ -> true)

            { Number = (regexMatch.Value |> int)
              Symbols = surroundingSymbols
              IsPartNumber = (surroundingSymbols.Length >= 1) })

    let Day3_1_SumPartNumbers input =
        input
        |> Seq.toArray
        |> Array.windowed 3
        |> Array.map findNumbers
        |> Seq.concat
        |> Seq.map (fun x ->
            printfn "%A" x
            x)
        |> Seq.sumBy (fun x -> x.Number)

    let Day3_1 =
        let functionInfo = (getFunctionInfo ()).get ()

        Day3_1_SumPartNumbers(getInputData functionInfo)
        // getInputData functionInfo
        // |> Seq.toArray
        // |> Array.windowed 3
        // |> Array.map findNumbers
        // |> Seq.iter (fun item -> printfn "%A" item)
        |> fun answer ->
            printfn "%s answer %A" (fst functionInfo) answer
            answer


    let Day3_inputTest =
        let input =
            [ "467..114.."
              "...*......"
              "..35..633."
              "......#..."
              "617*......"
              ".....+.58."
              "..592....."
              "......755."
              "...$.*...."
              ".664.598.." ]

        let output = Day3_1_SumPartNumbers input
        printfn "Output: %A, expected: %A" output 4361
// Assert.Equal(4361, output)
