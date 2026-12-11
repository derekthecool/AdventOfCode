#load "helper.fsx"
open Helper
open System
open System.IO

let lines = File.ReadAllLines(inputPath 2022 1)

print_advent_information 1 1

String.Join(" ", lines).Split("  ")
|> Seq.map (fun text -> text.Split() |> Seq.map int |> Seq.sum)
|> Seq.max
|> printfn "The total calories of the elf with the most food is: %d"

print_advent_information 1 2

String.Join(" ", lines).Split("  ")
|> Seq.map (fun text -> text.Split() |> Seq.map int |> Seq.sum)
|> Seq.sortDescending
|> Seq.take 3
|> Seq.sum
|> printfn "The total sum of the calories of the top 3 elves is: %d"
