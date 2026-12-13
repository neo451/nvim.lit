vim.loader.enable()

-- Local development plugin: add it during init so Neovim sources its
-- plugin/ directory before opening command-line files.
-- vim.opt.rtp:append("~/Plugins/obsidian-bases.nvim/")

vim.pack.add({
   "https://github.com/lumen-oss/lz.n",
   "https://github.com/folke/snacks.nvim",
   "https://github.com/rafamadriz/friendly-snippets",
   "https://github.com/archie-judd/blink-cmp-words",
   {
      src = "https://github.com/saghen/blink.cmp",
      version = vim.version.range("1.*"),
   },
   "https://github.com/nvim-mini/mini.nvim",
   -- "https://github.com/stevearc/quicker.nvim",
   "https://github.com/catppuccin/nvim",

   -- git
   "https://github.com/justinmk/guh.nvim",
   "https://github.com/esmuellert/codediff.nvim",

   -- files
   "https://github.com/stevearc/oil.nvim",
   -- "https://github.com/MagicDuck/grug-far.nvim",
   -- "https://github.com/igorlfs/nvim-lsp-file-operations",
   --

   -- -- writing
   "https://github.com/MeanderingProgrammer/render-markdown.nvim",
   "https://github.com/YousefHadder/markdown-plus.nvim",
   -- "https://github.com/dhruvasagar/vim-table-mode",
   -- "https://github.com/OXY2DEV/markview.nvim",
   -- "https://github.com/jmbuhr/otter.nvim",
   -- "https://github.com/quarto-dev/quarto-nvim",
   -- "https://github.com/jalvesaq/zotcite",

   -- -- language
   -- "https://github.com/atusy/budoux.lua",
   -- "https://github.com/Imngzx/jisho.nvim",
   --
   -- -- ui
   "https://github.com/shortcuts/no-neck-pain.nvim",
   -- "https://github.com/rachartier/tiny-code-action.nvim",
   --
   "https://github.com/stevearc/conform.nvim",
   --
   -- treesitter
   {
      src = "https://github.com/nvim-treesitter/nvim-treesitter",
      version = "main",
   },

   -- lib
   -- "https://github.com/ibhagwan/fzf-lua",
   -- "https://github.com/nvzone/volt",
   -- "https://github.com/nvzone/menu",
   -- "https://github.com/monok-robeto/nvim.sfx_player",
   -- "https://github.com/nvim-lua/plenary.nvim",
   -- "https://github.com/nvim-telescope/telescope.nvim",
}, { load = false })

-- vim.pack.get() may yield while resolving package metadata; cache these paths
-- at startup instead of calling it from an LSP config during FileType handling.
vim.g.emmylua_pack_library = vim.tbl_map(function(plugin)
   return plugin.path
end, vim.pack.get())

require("_mini")
require("_treesitter")

-- List bookmarks
local function list_bookmarks()
   local snacks = require("snacks")
   return snacks.picker.marks({ filter_marks = "A-I" })
end
vim.keymap.set("n", "<leader>bb", list_bookmarks, { desc = "List bookmarks" })

require("snacks").setup({
   notifier = { enabled = true, timeout = 3000 },
   input = { enabled = true },
   -- statuscolumn = { enabled = true },
   picker = {
      marks = {
         transform = function(item)
            if item.label and item.label:match("^[A-I]$") and item then
               item.label = "" .. string.byte(item.label) - string.byte("A") + 1 .. ""
               return item
            end
            return false
         end,
      },
   },
})

require("lz.n").load({
   {
      "obsidian.nvim",
      ft = { "markdown", "obsidian-base" },
      cmd = "Obsidian",
      after = function()
         vim.cmd.packadd("volt")
         vim.cmd.packadd("menu")
         pcall(function()
            vim.opt.runtimepath:prepend(vim.fn.expand("~/Plugins/obsidian-tui.nvim"))
            require("obsidian-tui").setup({
               reveal = function()
                  require("oil").open()
               end,
            })
         end)
         require("_obsidian")
      end,
   },
   {
      "oil.nvim",
      after = function()
         require("oil").setup({
            skip_confirm_for_simple_edits = true,
            win_options = {
               signcolumn = "yes:2",
            },
            view_options = {
               show_hidden = true,
            },
         })
         vim.keymap.set("n", "-", "<cmd>Oil<cr>")

         vim.keymap.set("n", "_", function()
            local dir = tostring(Obsidian.workspace.root):gsub(" ", "\\ ")
            return "<cmd>Oil " .. dir .. "<cr>"
         end, { expr = true })
      end,
   },
   {
      "conform.nvim",
      after = function()
         ---@diagnostic disable-next-line: param-type-mismatch
         require("conform").setup({
            formatters_by_ft = {
               lua = { "stylua" },
               markdown = { "prettier" },
               nix = { "alejandra" },
            },
            format_on_save = {
               -- These options will be passed to conform.format()
               timeout_ms = 500,
               lsp_format = "fallback",
            },
         })
      end,
   },
   {
      "blink.cmp",
      event = "InsertEnter",
      after = function()
         require("_blink")
      end,
   },
   --    {
   --       "tiny-code-action.nvim",
   --       after = function()
   --          require("tiny-code-action").setup({
   --             picker = "snacks",
   --          })
   --       end,
   --    },
   --    {
   --       "quicker.nvim",
   --       ft = "qf",
   --       after = function()
   --          require("quicker").setup({
   --             keys = {
   --                {
   --                   ">",
   --                   function()
   --                      require("quicker").expand({ before = 2, after = 2, add_to_existing = true })
   --                   end,
   --                   desc = "Expand quickfix context",
   --                },
   --                {
   --                   "<",
   --                   function()
   --                      require("quicker").collapse()
   --                   end,
   --                   desc = "Collapse quickfix context",
   --                },
   --             },
   --          })
   --       end,
   --    },
   --    {
   --       "jisho",
   --       cmd = "Jisho",
   --       after = function()
   --          require("jisho").setup()
   --
   --          -- Setup keymaps
   --          vim.keymap.set("n", "<leader>tj", function()
   --             require("jisho").search()
   --          end, { desc = "Jisho (Word under cursor)" })
   --          vim.keymap.set("v", "<leader>tj", function()
   --             local start_pos = vim.fn.getpos("v")
   --             local end_pos = vim.fn.getpos(".")
   --             local lines = vim.fn.getregion(start_pos, end_pos)
   --             vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", true)
   --             require("jisho").search(table.concat(lines, " "))
   --          end, { desc = "Jisho (Selection)" })
   --       end,
   --    },
   {
      "codediff.nvim",
      after = function()
         require("codediff").setup({})
      end,
   },
})

vim.cmd("packadd nvim.undotree")
vim.cmd("packadd nvim.difftool")
vim.cmd("packadd nohlsearch")
vim.cmd("packadd cfilter")

-- require("lsp-file-operations").setup({})

require("options")

-- require("experiments")

-- vim.api.nvim_create_autocmd("BufEnter", {
--    pattern = "guh://*",
--    callback = function(ev)
--       vim.lsp.start(vim.lsp.config.guh_ls, { bufnr = ev.buf })
--    end,
--    desc = "Attach Guh code-action LSP to guh:// buffers",
-- })

require("autocmds")
require("keymaps")

-- vim.opt.statusline = "%!v:lua.require'ui.statusline'.render()"

require("vim._core.ui2").enable({
   msg = {
      targets = "msg",
   },
})

vim.cmd.colorscheme("catppuccin")

-- require("_feed")
--
---- plugin/marks.lua

-- [=[0123456789()[]{}.<>^'"]=] ..
local mark_names = vim.split("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz", "")

local au = vim.api.nvim_create_augroup("mark_signs", { clear = true })
local ns = vim.api.nvim_create_namespace("mark_signs")

local iter_marks = function(buf, cb)
   local line_count = vim.api.nvim_buf_line_count(buf)
   for _, name in ipairs(mark_names) do
      local lnum = vim.api.nvim_buf_get_mark(buf, name)[1]
      if lnum > 0 and lnum <= line_count then
         cb(name, lnum)
      end
   end
end

vim.api.nvim_create_autocmd("MarkSet", {
   group = au,
   desc = "Remove overlapping letter marks on the same line",
   callback = function(e)
      local new_name, new_line = e.data.name, e.data.line
      if not new_name:match("%a") or new_line == 0 then
         return
      end
      iter_marks(e.buf, function(name, lnum)
         if name:match("%a") and new_line == lnum and new_name ~= name then
            vim.cmd.delmark(name)
         end
      end)
   end,
})

-- NOTE: After neovim#39218 (NVIM 0.12.2+), `MarkSet` also fires on deletion,
-- so the event can be changed to `{ "BufRead", "MarkSet" }`.
-- WARN: `MarkSet` currently only supports `[a-zA-Z]` marks.
vim.api.nvim_create_autocmd({ "BufEnter", "CursorHold" }, {
   group = au,
   desc = "Frequently update mark signs",
   callback = function(e)
      vim.api.nvim_buf_clear_namespace(e.buf, ns, 0, -1)
      local is_normal_buf = vim.bo[e.buf].buftype == ""
      iter_marks(e.buf, function(name, lnum)
         if not is_normal_buf and not name:match("%a") then
            return
         end
         vim.api.nvim_buf_set_extmark(e.buf, ns, lnum - 1, 0, {
            sign_text = name,
            sign_hl_group = "DiagnosticHint",
         })
      end)
   end,
})
