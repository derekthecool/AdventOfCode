-- Make the day modules in this folder (2024/lua/*.lua) requirable
package.path = string.format('%s;%s/?.lua', package.path, vim.fn.getcwd())

-- Set up 'mini.test' only when calling headless Neovim (like with `make test`)
if #vim.api.nvim_list_uis() == 0 then
    vim.cmd('set rtp+=deps/mini.nvim')
    require('mini.test').setup()
end
