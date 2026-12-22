-- Expose :help and :checkhealth before setup. Add the checkout after Neovim's
-- plugin/ scan so the real :Obsidian command won't replace lz.n's lazy stub.
local root = vim.fn.expand("~/Plugins/obsidian.nvim")
vim.opt.rtp:append({ root, root .. "/after" })

require("lz.n").load({
   "obsidian.nvim",
   ft = { "markdown", "obsidian-base" },
   cmd = "Obsidian",
   -- Install the help buffer's BufReadPost hook before the first topic opens.
   event = "BufReadPre " .. root .. "/docs/*.md",
   load = function()
      vim.cmd.source(root .. "/plugin/obsidian.lua")
   end,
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
})
