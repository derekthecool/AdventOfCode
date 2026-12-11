local MiniTest = require('mini.test')
local expect = MiniTest.expect

local T = MiniTest.new_set()

local example = { '3   4', '4   3', '2   5', '1   3', '3   9', '3   3' }

T['2024 day 1'] = MiniTest.new_set()

T['2024 day 1']['Make sure test rig works'] = function()
    expect.equality(1, 1)
end

T['2024 day 1']['Data file exists'] = function()
    expect.no_error(function()
        io.input(require('inputs').path(2024, 1))
    end)
end

T['2024 day 1']['Input helper can be sourced'] = function()
    expect.no_error(function()
        require('inputs')
    end)
end

T['2024 day 1']['Input helper returns a non-empty table'] = function()
    local day_1 = require('inputs').from(2024, 1)
    expect.equality(type(day_1), 'table')
end

T['2024 day 1']['Day 1 can be sourced'] = function()
    expect.no_error(function()
        require('day_1')
    end)
end

T['2024 day 1']['Day 1 line 1 input matches'] = function()
    expect.equality('41226   69190', require('inputs').from(2024, 1)[1])
end

T['2024 day 1']['Processing input returns 2 tables'] = function()
    local t1, t2 = require('day_1').parse(example)
    expect.equality(type(t1), 'table')
    expect.equality(type(t2), 'table')
    expect.equality(#t1, #example)
    expect.equality(#t2, #example)
end

T['2024 day 1']['Processing input returns 2 sorted tables'] = function()
    local t1, t2 = require('day_1').parse(example)
    expect.equality({ 1, 2, 3, 3, 3, 4 }, t1)
    expect.equality({ 3, 3, 3, 4, 5, 9 }, t2)
end

T['2024 day 1']['Caluculate the distance array for simple example'] = function()
    local t1, t2 = require('day_1').parse(example)
    local distance_array = require('day_1').distance(t1, t2)

    expect.equality({ 2, 1, 0, 1, 2, 5 }, distance_array)
end

T['2024 day 1']['Calculate the total distance for simple example'] = function()
    local t1, t2 = require('day_1').parse(example)
    local distance_array = require('day_1').distance(t1, t2)
    local total_distance = require('day_1').total_distance(distance_array)

    expect.equality(11, total_distance)
end

T['2024 day 1']['Day 1 part 1 solution'] = function()
    local day_1 = require('inputs').from(2024, 1)
    local t1, t2 = require('day_1').parse(day_1)
    local distance_array = require('day_1').distance(t1, t2)
    local total_distance = require('day_1').total_distance(distance_array)

    expect.equality(3574690, total_distance)
end

T['Day 1 part 2'] = MiniTest.new_set()

T['Day 1 part 2']['Example similarity score'] = function()
    local t1, t2 = require('day_1').parse(example)
    local similarity_array = require('day_1').similarity(t1, t2)
    expect.equality({ 0, 0, 9, 9, 9, 4 }, similarity_array)
end

T['Day 1 part 2']['Example total similarity score'] = function()
    local t1, t2 = require('day_1').parse(example)
    local similarity_array = require('day_1').similarity(t1, t2)
    local total_similarity = require('day_1').total_distance(similarity_array)
    expect.equality(31, total_similarity)
end

T['Day 1 part 2']['Part 2 solution'] = function()
    local total_similarity = require('day_1').part_2(require('inputs').from(2024, 1))
    expect.equality(22565391, total_similarity)
end

return T
