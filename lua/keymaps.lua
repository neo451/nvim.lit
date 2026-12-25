local set = vim.keymap.set

-- local diy_search = require("qol.search")
-- set({ "n", "x" }, "<C-S-;>", diy_search.query_browser, { remap = true })

-----------------------------------------

set("i", "jj", "<esc>l")
set({ "n", "t" }, "<localleader>T", "<cmd>lua Snacks.terminal()<cr>")
set({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { desc = "Down", expr = true, silent = true })
set({ "n", "x" }, "<Down>", "v:count == 0 ? 'gj' : 'j'", { desc = "Down", expr = true, silent = true })
set({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { desc = "Up", expr = true, silent = true })
set({ "n", "x" }, "<Up>", "v:count == 0 ? 'gk' : 'k'", { desc = "Up", expr = true, silent = true })

-- mini version control!
set("n", "ycc", function()
   return "yy" .. vim.v.count1 .. "gcc']p"
end, { remap = true, expr = true })

-- -- LSP
-- set("n", "<leader>C", function()
--    vim.lsp.codelens.enable(not vim.lsp.codelens.is_enabled({ bufnr = 0 }), { bufnr = 0 })
--
--    vim.notify(vim.lsp.codelens.is_enabled() and "Code Lens Enabled" or "Code Lens Disabled")
-- end)
--
-- set("n", "<leader>H", function()
--    vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }), { bufnr = 0 })
--    vim.notify(vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }) and "Inlay Hint Enabled" or "Inlay Hint Disabled")
-- end)

-- Correct the last Rime commit, accept a link hint, or fix a spelling error.
set("i", "<C-l>", function()
   local blink = package.loaded["_blink"]
   if blink and blink.restore_rime() then
      return
   end
   if not require("obsidian.accept_inlay_hint").accept_previous_inlay_hint() then
      vim.api.nvim_feedkeys(vim.keycode("<Esc>[s1z=`]a"), "n", false)
   end
end, { desc = "Correct Rime, accept inlay hint, or fix spelling" })

-- Builtin completion: open the menu, then use <C-n>/<C-p> to move.
set("i", "<C-n>", function()
   if vim.fn.pumvisible() == 1 then
      return "<C-n>"
   end
   vim.lsp.completion.get()
   return ""
end, { expr = true, desc = "Completion: next item" })

set("i", "<C-p>", function()
   if vim.fn.pumvisible() == 1 then
      return "<C-p>"
   end
   vim.lsp.completion.get()
   return ""
end, { expr = true, desc = "Completion: previous item" })

-- Copy/paste with system clipboard
set({ "n", "x" }, "gY", '"+y$', { desc = "Copy to system clipboard" })
set({ "n", "x" }, "gy", '"+y', { desc = "Copy to system clipboard" })
set("n", "gp", '"+p', { desc = "Paste from system clipboard" })
-- - Paste in Visual with `P` to not copy selected text (`:h v_P`)
set("x", "gp", '"+P', { desc = "Paste from system clipboard" })

set("n", "<leader>U", "<cmd>Undotree<cr>", { desc = "Toggle UndoTree" })

set("n", "<End>", function()
   local file = vim.api.nvim_buf_get_name(0)
   if file == "" then
      vim.cmd("restart")
   else
      vim.cmd("restart edit " .. vim.fn.fnameescape(file))
   end
end)

--search within visual selection - this is magic
set("x", "/", "<Esc>/\\%V")

-- better J: keep cursor in place
set("n", "J", "mzJ`z:delmarks z<cr>")

-- https://github.com/mhinz/vim-galore#saner-behavior-of-n-and-n
set("x", "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next Search Result" })
set("o", "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next Search Result" })
set("x", "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev Search Result" })
set("o", "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev Search Result" })

--- marks
for i = 1, 9 do
   local mark_char = string.char(64 + i) -- A=65, B=66, etc.
   vim.keymap.set("n", "<leader>" .. i, function()
      local mark_pos = vim.api.nvim_get_mark(mark_char, {})
      if mark_pos[1] == 0 then
         vim.cmd("normal! gg")
         vim.cmd("mark " .. mark_char)
         vim.cmd("normal! ``") -- Jump back to where we were
      else
         vim.cmd("normal! `" .. mark_char) -- Jump to the bookmark
         vim.cmd('normal! `"') -- Jump to the last cursor position before leaving
      end
   end, { desc = "Toggle mark " .. mark_char })
end

-- Delete mark from current buffer
vim.keymap.set("n", "<leader>bd", function()
   for i = 1, 9 do
      local mark_char = string.char(64 + i)
      local mark_pos = vim.api.nvim_get_mark(mark_char, {})

      -- Check if mark is in current buffer
      if mark_pos[1] ~= 0 and vim.api.nvim_get_current_buf() == mark_pos[3] then
         vim.cmd("delmarks " .. mark_char)
      end
   end
end, { desc = "Delete mark" })

-- Add undo break-points
set("i", ",", ",<c-g>u")
set("i", ".", ".<c-g>u")
set("i", ";", ";<c-g>u")

-- better indenting
set("v", "<", "<gv")
set("v", ">", ">gv")

-- CmdAtom repeat examples: https://neovim.io/doc/user/repeat.html#action-repeat
local last ---@type vim.event.cmdatom.data?
vim.api.nvim_create_autocmd("CmdAtom", {
   callback = function(ev)
      -- Skip edits, and the "," mapping itself.
      local motion = ev.data.moved or ev.match == "motion"
      if motion and not (ev.data.changed or ev.data.lhs == ",") then
         last = ev.data
      end
   end,
})

set("n", ",", function()
   -- CmdAtom is deferred; schedule the replay, in case "," follows a motion.
   vim.schedule(function()
      if last then
         vim.api.nvim_feedkeys(last.keys or last.lhs, last.keys and "n" or "m", false)
      end
   end)
end, { desc = "Repeat last motion" })

local last_change ---@type vim.event.cmdatom.data?
vim.api.nvim_create_autocmd("CmdAtom", {
   callback = function(ev)
      local is_redo_or_undo = ev.data.changed and (ev.data.undoseq or 0) <= (vim.b[ev.buf].maxseq or 0)
      vim.b[ev.buf].maxseq = math.max(vim.b[ev.buf].maxseq or 0, ev.data.undoseq or 0)
      if ev.data.changed and not is_redo_or_undo and ev.data.lhs ~= "." then
         last_change = ev.data
      end
   end,
})
set("n", ".", function()
   -- Multicursors: degrade to builtin "." (cascades).
   local mc = vim.api.nvim_create_namespace("nvim.multicursor")
   if #vim.api.nvim_buf_get_extmarks(0, mc, 0, -1, { limit = 1 }) > 0 then
      vim.api.nvim_feedkeys(".", "n", false)
      return
   end
   -- CmdAtom is deferred; schedule the replay, in case "." follows an edit.
   vim.schedule(function()
      if last_change then
         vim.api.nvim_feedkeys(last_change.keys or last_change.lhs, last_change.keys and "n" or "m", false)
      end
   end)
end, { desc = "Repeat last edit" })

local nmap_leader = function(suffix, rhs, desc, opts)
   opts = opts or {}
   set("n", "<Leader>" .. suffix, rhs, vim.tbl_extend("keep", { desc = desc }, opts))
end

nmap_leader("<leader>x", function()
   local file = vim.fn.expand("%")
   local base = vim.fs.basename(file)
   if vim.startswith(base, "test_") then
      return "<cmd>lua MiniTest.run_file()<cr>"
   elseif vim.endswith(base, "_spec.lua") then
      local has_neotest, neotest = pcall(require, "neotest")
      if has_neotest then
         neotest.run.run(file)
         return "<cmd>Neotest output-panel<cr>"
      else
         return "<cmd>!busted %<cr>"
      end
   else
      return "<cmd>w<cr><cmd>so %<cr>"
   end
end, "", { expr = true })

nmap_leader("<leader>X", function()
   return "<cmd>lua MiniTest.run_at_location()<cr>"
end, "", { expr = true })

--- zen mode (no neck pain)
nmap_leader("<leader>z", "<cmd>NoNeckPain<cr>")

nmap_leader("oS", "<cmd>Obsidian search<cr>")
nmap_leader("os", "<cmd>Obsidian quick_switch<cr>")
nmap_leader("od", "<cmd>Obsidian dailies<cr>")
nmap_leader("on", "<cmd>Obsidian new<cr>")
nmap_leader("ou", "<cmd>Obsidian unique_note<cr>")
nmap_leader("ow", "<cmd>Obsidian workspace<cr>")
nmap_leader("om", "<cmd>Obsidian media_search<cr>")
nmap_leader("ns", function()
   require("obsidian.actions.insert_song").insert_song_hl()
end)
nmap_leader("nS", function()
   require("obsidian.actions.insert_song").insert_song_link()
end)

nmap_leader("O", "<cmd>Obsidian<cr>")
nmap_leader("oc", function()
   require("obsidian._actions").capture_to_daily()
end)

nmap_leader("go", function()
   MiniDiff.toggle_overlay(0)
end, "Toggle Minidiff Overlay")

nmap_leader("gg", function()
   Snacks.lazygit()
end, "Open Lazygit")

nmap_leader("gd", function()
   vim.cmd("CodeDiff main")
end, "Open Lazygit")

nmap_leader("gh", function()
   vim.cmd("Guh obsidian-nvim/obsidian.nvim")
end, "Open Lazygit")

nmap_leader("ba", "<Cmd>b#<CR>", "alternate")
set("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Prev Buffer" })
set("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next Buffer" })

nmap_leader("/", function()
   Snacks.picker.grep()
end, "Grep")

nmap_leader("ff", function()
   Snacks.picker.files()
end, "Find files")

nmap_leader("fc", function()
   Snacks.picker.files({
      cwd = vim.fn.stdpath("config"),
   })
end, "Find Config File")

nmap_leader(",", function()
   Snacks.picker.buffers()
end, "Buffers")

nmap_leader("N", function()
   Snacks.notifier.show_history()
end, "Notification History")

nmap_leader("un", function()
   Snacks.notifier.hide()
end, "Hide Notifications")

set("n", "<leader>fp", function()
   Snacks.picker.projects()
end, { desc = "Find Project" })

set("n", "<leader>fR", function()
   Snacks.picker.resume()
end, { desc = "Resume" })

-- NOTE: `:bro ol`
set("n", "<leader>fr", function()
   Snacks.picker.recent()
end, { desc = "Recent" })

set("n", "<leader>P", function()
   Snacks.picker({})
end, { desc = "All pickers" })

-- Create a new tab
set({ "n", "t" }, "<localleader>tn", "<Cmd>tabnew<CR>", { desc = "New [t]ab" })
set({ "n", "t" }, "<localleader>tx", "<Cmd>tabclose<CR>", { desc = "E[x]clude tab" })

-- Toggle showing the tabline
set({ "n", "t" }, "<localleader>tt", function()
   if vim.o.showtabline == 2 then
      vim.o.showtabline = 0
   else
      vim.o.showtabline = 2
   end
end, { desc = "Toggle [t]abs" })

-- Navigate tabs
set({ "n", "t" }, "]t", ":tabnext<CR>", { desc = "Next tab", silent = true })
set({ "n", "t" }, "[t", ":tabprevious<CR>", { desc = "Previous tab", silent = true })
