-- From ~/.config/nvim: nvim --headless -u NONE --cmd 'packadd mini.nvim' \
--   -c "lua require('mini.test').setup(); MiniTest.run_file('tests/test_date_frontmatter.lua')"
local test = require("mini.test")
local child = test.new_child_neovim()
local eq = test.expect.equality
local cases = test.new_set({
   hooks = {
      pre_case = function()
         child.restart({
            "-u",
            "NONE",
            "--cmd",
            "set rtp+=" .. vim.fn.getcwd(),
            "--cmd",
            "set rtp+=" .. vim.fn.expand("~/Plugins/calendar.nvim"),
         })
         child.lua([[
            vim.opt.rtp:append(vim.fn.expand('~/Plugins/obsidian.nvim'))
            test_vault = vim.fn.tempname()
            vim.fn.mkdir(test_vault .. '/.obsidian', 'p')
            vim.fn.writefile({'{"types":{"date":"date", "due":"date"}}'}, test_vault .. '/.obsidian/types.json')
            vim.fn.writefile({}, test_vault .. '/test.md')
            require('obsidian').setup({ workspaces = {{ path = test_vault }}, footer = {enabled = false},
               resolvers = {date = require('obsidian.calendar_date')} })
            vim.cmd('filetype on')
            vim.cmd.edit(test_vault .. '/test.md')
            function note(lines, row)
               vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
               vim.api.nvim_win_set_cursor(0, { row or 2, 0 })
            end
         ]])
      end,
      post_case = function()
         child.lua("vim.fn.delete(test_vault, 'rf')")
      end,
      post_once = child.stop,
   },
})

local function popup(is_open)
   eq(child.lua_get("#vim.api.nvim_list_wins()"), is_open and 2 or 1)
end

cases["typing does not open the picker; smart action opens it"] = function()
   child.lua([[note({ '---', '', '---' })]])
   child.type_keys("i", "date: ")
   popup(false)
   child.type_keys("<Esc>", "<CR>")
   popup(true)
   child.type_keys("<CR>")
   popup(false)
   eq(child.lua_get("vim.api.nvim_get_current_line()"), "date: " .. os.date("%Y-%m-%d"))
   eq(child.lua_get("vim.api.nvim_get_mode().mode"), "n")
end

cases["an existing date seeds selection; only the scalar is replaced"] = function()
   child.lua([=[note({ '---', [[due:   "2024-02-29"  # Keep me]], '---' })]=])
   child.type_keys("f:", "8l", "<CR>")
   popup(true)
   child.type_keys("<C-n>", "<CR>")
   eq(child.lua_get("vim.api.nvim_get_current_line()"), [[due:   "2024-03-01"  # Keep me]])
   popup(false)
end

cases["dismissal leaves date unchanged"] = function()
   child.lua([[note({ '---', 'date: ', '---' })]])
   child.type_keys("<CR>")
   popup(true)
   child.type_keys("<Esc>")
   popup(false)
   eq(child.lua_get("vim.api.nvim_get_current_line()"), "date: ")
end

cases["accepting on a bare key adds the YAML separator"] = function()
   child.lua([[note({ '---', 'date:', '---' })]])
   child.type_keys("<CR>")
   popup(true)
   child.type_keys("<CR>")
   eq(child.lua_get("vim.api.nvim_get_current_line()"), "date: " .. os.date("%Y-%m-%d"))
end

cases["does not fire in body text, nested keys, lists, or non-Obsidian buffers"] = function()
   child.lua([[note({ '---', 'nested:', '  date: ', 'date: [2024-02-29]', '---', 'date: ' })]])
   for _, keys in ipairs({ "3GA", "4G0f:li", "6GA" }) do
      child.type_keys(keys)
      popup(false)
      child.type_keys("<Esc>")
   end
   child.lua([[vim.b.obsidian_buffer = nil; note({ '---', 'date: ', '---' })]])
   child.type_keys("A")
   popup(false)
end

return cases
