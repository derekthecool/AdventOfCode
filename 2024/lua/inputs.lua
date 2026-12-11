local M = {}

-- Repository root, found from this file's location: <repo>/2024/lua/inputs.lua
local this_dir = debug.getinfo(1, "S").source:sub(2):gsub("\\", "/"):match("(.*)/")
local repo_root = this_dir .. "/../.."

--- Path to the cached puzzle input in the data submodule, downloading it with the
--- repository's shared fetcher (tools/aoc.ps1) when it is not cached yet.
M.path = function(year, day)
    local file = string.format("%s/data/inputs/%d/%d.txt", repo_root, year, day)
    local handle = io.open(file, "r")
    if handle then
        handle:close()
        return file
    end

    local command = string.format('pwsh -NoProfile -File "%s/tools/aoc.ps1" -Year %d -Day %d', repo_root, year, day)
    local process = assert(io.popen(command, "r"))
    local output = process:read("a")
    local ok = process:close()
    -- The fetcher prints the file path as its last line
    local fetched = output:match("([^\r\n]+)%s*$")
    if not ok or not fetched then
        error(string.format("tools/aoc.ps1 failed for %d day %d:\n%s", year, day, output))
    end
    return fetched
end

M.from = function(year, day, as_number_arrays, as_raw_text)
    print(year, day, as_number_arrays)
    local file = M.path(year, day)
    print(file)
    io.input(file)

    if as_raw_text then
        return io.read("a")
    end

    local output = {}

    for line in io.lines() do
        if as_number_arrays then
            -- Add line as a number array
            local number_array = {}
            for num in line:gmatch("%d+") do
                table.insert(number_array, tonumber(num))
            end
            table.insert(output, number_array)
        else
            -- Add line as a string
            table.insert(output, line)
        end
    end

    return output
end

M.lib = {
    ---This function takes a table and splits it into pairs
    ---@param t table
    ---@return table
    pairs = function(t)
        local output = {}
        for i = 1, #t - 1 do
            table.insert(output, { t[i], t[i + 1] })
        end
        return output
    end,
}

return M
