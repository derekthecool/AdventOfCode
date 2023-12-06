module Tests

open System
open Xunit

open Days.Answers

[<Fact>]
let ``Day 1 part 1`` () =
    Day1_1
    Assert.Equal(54573, Day1_1)

[<Fact>]
let ``Day 1 calibrationRecovery`` () =
    let input = [ "1abc2"; "pqr3stu8vwx"; "a1b2c3d4e5f"; "treb7uchet" ]
    let output = input |> Seq.map calibrationRecovery |> Seq.sum
    Assert.Equal(142, output)

[<Theory>]
[<InlineData("123456", 16)>]
[<InlineData("testlswwrskwrswr7", 77)>]
[<InlineData("klfivethreenine2qdpbp4eightwoqf", 52)>]
let ``Day 1 single line parse check`` input expectedOutput =
    let output = wordsToNumbers input |> fun n -> calibrationRecovery n
    Assert.Equal(expectedOutput, output)

[<Fact>]
let ``Day 1 part 2`` () =
    let input =
        [ "two1nine"
          "eightwothree"
          "abcone2threexyz"
          "xtwone3four"
          "4nineeightseven2"
          "zoneight234"
          "7pqrstsixteen" ]

    let output =
        input |> Seq.map wordsToNumbers |> Seq.map calibrationRecovery |> Seq.sum

    Assert.Equal(281, output)

// [<Theory>]
// // [<InlineData("Game 1: 3 blue, 4 red; 1 red, 2 green, 6 blue; 2 green")>]
// // [<InlineData("Game 2: 1 blue, 2 green; 3 green, 4 blue, 1 red; 1 green, 1 blue")>]
// // [<InlineData("Game 3: 8 green, 6 blue, 20 red; 5 blue, 4 red, 13 green; 5 green, 1 red")>]
// // [<InlineData("Game 4: 1 green, 3 red, 6 blue; 3 green, 6 red; 3 green, 15 blue, 14 red")>]
// [<InlineData("Game 5: 6 red, 1 blue, 3 green; 2 blue, 1 red, 2 green", 5, 7, 3, 5)>]
// let ``Day 2 parse game line`` input expectedGameId expectedRed expectedBlue expectedGreen =
//     let test = 1
//
//     let calculatedAnswer = parseDay2GameLine input
//
//     let expectedGame =
//         { GameId = expectedGameId
//           Red = expectedRed
//           Blue = expectedBlue
//           Green = expectedGreen }
//
//     Assert.Equal(calculatedAnswer, expectedGame)
