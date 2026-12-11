local MiniTest = require('mini.test')
local expect = MiniTest.expect
local truthy = MiniTest.new_expectation('truthy', function(x) return x end, function(x) return 'Value: ' .. vim.inspect(x) end)

local T = MiniTest.new_set()
local lib = require("inputs").lib
DAY_2_INPUT = require("inputs").from(2024, 2, true)
local DAY_2 = require("day_2")

-- Check documentation here: https://luafun.github.io/
require("luafun_global")

T["Input check"] = MiniTest.new_set()
T["Input check"]["Input should be an array of number arrays"] = function()
    expect.equality("table", type(DAY_2_INPUT))
    expect.equality("table", type(DAY_2_INPUT[1]))
    expect.equality("number", type(DAY_2_INPUT[1][1]))
end

T["Input check"]["Line one should match this exactly"] = function()
    expect.equality({ 8, 11, 14, 16, 15 }, DAY_2_INPUT[1])
end

T["Input check"]["Check types of every item"] = function()
    for i, line in ipairs(DAY_2_INPUT) do
        if type(line) ~= "table" or #line == 0 or type(line[1]) ~= "number" then
            -- print("Invalid format at line:", i, "Content:", line)
            print(string.format("Invalid input from line: %d, with content: %s, length: %d", i, line, #line))
        end
        expect.equality("table", type(line))
        truthy(#line > 0)
        expect.equality("number", type(line[1]))
    end
end

T["Day 2 examples"] = MiniTest.new_set()
local example = {
    { 7, 6, 4, 2, 1 },
    { 1, 2, 7, 8, 9 },
    { 9, 7, 6, 2, 1 },
    { 1, 3, 2, 4, 5 },
    { 8, 6, 4, 4, 1 },
    { 1, 3, 6, 7, 9 },
}

T["Day 2 examples"]["Pairs function works"] = function()
    expect.equality(lib.pairs(example[1]), {
        { 7, 6 },
        { 6, 4 },
        { 4, 2 },
        { 2, 1 },
    })
end

T["Day 2 examples"]["Example input should have safe count of 2"] = function()
    local safe_count = DAY_2.part_1(example)
    expect.equality(2, safe_count)
end

T["Day 2 examples"]["drop_table should create a table of tables with one item dropped"] = function()
    local dropped = DAY_2.drop_table(example[5])

    -- examples[5] = { 8, 6, 4, 4, 1 },
    local expected = {
        { 6, 4, 4, 1 },
        { 8, 4, 4, 1 },
        { 8, 6, 4, 1 },
        { 8, 6, 4, 1 },
        { 8, 6, 4, 4 },
    }
    expect.equality(expected, dropped)
end

T["Day 2 examples"]["Problem fixer should still return false case 1"] = function()
    local dropped = DAY_2.problem_fixer(example[2])
    expect.equality(false, dropped)
end

T["Day 2 examples"]["Problem fixer should still return false case 2"] = function()
    local dropped = DAY_2.problem_fixer(example[3])
    expect.equality(false, dropped)
end

T["Day 2 examples"]["Problem fixer should make this safe and return true case 1"] = function()
    local dropped = DAY_2.problem_fixer(example[4])
    expect.equality(true, dropped)
end

T["Day 2 examples"]["Problem fixer should make this safe and return true case 2"] = function()
    local dropped = DAY_2.problem_fixer(example[5])
    expect.equality(true, dropped)
end

T["Day 2 examples"]["Example input should have safe count of 4 after problem dampener"] = function()
    local safe_count = DAY_2.part_2(example)
    expect.equality(4, safe_count)
end

T["Solutions"] = MiniTest.new_set()
T["Solutions"]["Part 1 answer should be lower than 502"] = function()
    -- 502 was too high
    -- 473 was too high
    -- 296 was too low
    local answer = DAY_2.part_1(DAY_2_INPUT)
    truthy(answer < 502)
end

T["Solutions"]["Part 1 answer should be lower than 473"] = function()
    -- 473 was too high
    local answer = DAY_2.part_1(DAY_2_INPUT)
    truthy(answer < 473)
end

T["Solutions"]["Part 1 answer should be higher than 296"] = function()
    -- 296 was too low
    local answer = DAY_2.part_1(DAY_2_INPUT)
    truthy(answer > 296)
end

T["Solutions"]["Part 1"] = function()
    expect.equality(472, DAY_2.part_1(DAY_2_INPUT))
end

T["Solutions"]["Part 2 answer should be greater than parse 1 answer"] = function()
    truthy(DAY_2.part_2(DAY_2_INPUT) > DAY_2.part_1(DAY_2_INPUT))
end

T["Solutions"]["Part 2 answer should be lower than 559"] = function()
    truthy(DAY_2.part_2(DAY_2_INPUT) < 559)
end

T["Solutions"]["Part 2"] = function()
    expect.equality(520, DAY_2.part_2(DAY_2_INPUT))
end

return T
