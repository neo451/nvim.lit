vim.loader.enable()
-- Local development plugin: add it during init so Neovim sources its
-- plugin/ directory before opening command-line files.
vim.opt.rtp:append("~/Plugins/obsidian-bases.nvim/")

vim.pack.add({
   "https://github.com/lumen-oss/lz.n",
   "https://github.com/folke/snacks.nvim",
   "https://github.com/rafamadriz/friendly-snippets",
   "https://github.com/archie-judd/blink-cmp-words",
   { src = "https://github.com/saghen/blink.cmp", version = vim.version.range("1.*") },
   "https://github.com/nvim-mini/mini.nvim",
   "https://github.com/stevearc/quicker.nvim",
   "https://github.com/catppuccin/nvim",

   -- git
   "https://github.com/justinmk/guh.nvim",
   "https://github.com/esmuellert/codediff.nvim",

   -- files
   "https://github.com/stevearc/oil.nvim",
   "https://github.com/stevearc/conform.nvim",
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

   -- ui
   "https://github.com/shortcuts/no-neck-pain.nvim",

   -- treesitter
   { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },

   -- lib
   "https://github.com/nvzone/volt",
   "https://github.com/nvzone/menu",
   -- "https://github.com/monok-robeto/nvim.sfx_player",
   -- "https://github.com/ibhagwan/fzf-lua",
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
   {
      "quicker.nvim",
      ft = "qf",
      after = function()
         require("quicker").setup({
            keys = {
               {
                  ">",
                  function()
                     require("quicker").expand({ before = 2, after = 2, add_to_existing = true })
                  end,
                  desc = "Expand quickfix context",
               },
               {
                  "<",
                  function()
                     require("quicker").collapse()
                  end,
                  desc = "Collapse quickfix context",
               },
            },
         })
      end,
   },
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
require("experiments")
require("autocmds")
require("keymaps")

require("vim._core.ui2").enable({
   msg = {
      targets = "msg",
   },
})

-- require("_feed")

vim.cmd.colorscheme("catppuccin")
