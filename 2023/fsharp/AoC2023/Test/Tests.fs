module Tests

open System
open Xunit

open Days.Answers

[<Fact>]
[<Trait("Category", "RealInput")>]
let ``Day 1 part 1`` () = Assert.Equal(54573, Day1_1 ())

[<Fact>]
let ``Day 1 calibrationRecovery`` () =
    let input = [ "1abc2"; "pqr3stu8vwx"; "a1b2c3d4e5f"; "treb7uchet" ]
    let output = input |> Seq.map calibrationRecovery |> Seq.sum
    Assert.Equal(142, output)

[<Theory>]
[<InlineData("123456", 16)>]
[<InlineData("testlswwrskwrswr7", 77)>]
[<InlineData("klfivethreenine2qdpbp4eightwoqf", 52)>]
[<InlineData("12346oneight", 18)>]
[<InlineData("52346threeight", 58)>]
[<InlineData("9696sevenine", 99)>]
[<InlineData("eighthree", 83)>]
[<InlineData("11111nineight", 18)>]
let ``Day 1 single line parse check for wordsToNumbers`` input expectedOutput =
    let output = wordsToNumbers input |> fun n -> calibrationRecovery n
    Assert.Equal(expectedOutput, output)

[<Theory>]
[<InlineData("123456", 16)>]
[<InlineData("testlswwrskwrswr7", 77)>]
[<InlineData("klfivethreenine2qdpbp4eightwoqf", 52)>]
[<InlineData("12346oneight", 18)>]
[<InlineData("52346threeight", 58)>]
[<InlineData("9696sevenine", 99)>]
[<InlineData("eighthree", 83)>]
[<InlineData("11111nineight", 18)>]
let ``Day 1 single line parse check for scanLeftToRightAndRightToLeftForNumberWords`` input expectedOutput =
    let output =
        scanLeftToRightAndRightToLeftForNumberWords input
        |> fun n -> calibrationRecovery n

    Assert.Equal(expectedOutput, output)

[<Fact>]
let ``Day 1 part 2 testing`` () =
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

[<Fact>]
[<Trait("Category", "RealInput")>]
let ``Day 1 part 2`` () = Assert.Equal(54591, Day1_2 ())

[<Fact>]
[<Trait("Category", "RealInput")>]
let ``Day 2 part 1`` () = Assert.Equal(2683, Day2_1 ())

[<Fact>]
let ``Day 2 find minimum game cubes needed`` () =
    let input =
        [ "Game 1: 3 blue, 4 red; 1 red, 2 green, 6 blue; 2 green"
          "Game 2: 1 blue, 2 green; 3 green, 4 blue, 1 red; 1 green, 1 blue"
          "Game 3: 8 green, 6 blue, 20 red; 5 blue, 4 red, 13 green; 5 green, 1 red"
          "Game 4: 1 green, 3 red, 6 blue; 3 green, 6 red; 3 green, 15 blue, 14 red"
          "Game 5: 6 red, 1 blue, 3 green; 2 blue, 1 red, 2 green" ]

    let output =
        input
        |> Seq.map parseDay2GameLine
        |> Seq.map findMinimumAmountFromList
        |> Seq.map findGamePower
        |> Seq.sum

    Assert.Equal(2286, output)

[<Fact>]
[<Trait("Category", "RealInput")>]
let ``Day 2 part 2`` () = Assert.Equal(49710, Day2_2 ())

// [<Fact>]
// let ``Parse numbers from machine list`` () =
//     let input = [|
//         " ...........441.................367................296........................................567..47.....45.................947............."
//         "...606..........888.....................508..........*892................+..=138.381..967...............*....%......926...........218......."
//         "....*......116..*..............747............-....................777..460..........*.......549......127...595.......*..290........*.968..."
//     |]

// TODO: (Derek Lomax) Fri 11 Dec 2026, day 3 part 1 is in progress; remove Skip once it passes
[<Fact(Skip = "TODO: day 3 part 1 in progress")>]
let ``Day 3 part 1 sum part numbers`` () =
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
    Assert.Equal(4361, output)
