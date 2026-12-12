local statusline = require("mini.statusline")

local function obsidian_sync()
   local ok, sync = pcall(require, "obsidian.sync.status")
   if not ok then
      return ""
   end

   return sync.component()
end

local function active()
   local mode, mode_hl = statusline.section_mode({ trunc_width = 120 })
   local git = statusline.section_git({ trunc_width = 40 })
   local diff = statusline.section_diff({ trunc_width = 75 })
   local diagnostics = statusline.section_diagnostics({ trunc_width = 75 })
   local lsp = statusline.section_lsp({ trunc_width = 75 })
   local filename = statusline.section_filename({ trunc_width = 140 })

   return statusline.combine_groups({
      { hl = mode_hl, strings = { mode } },
      { hl = "MiniStatuslineDevinfo", strings = { git, diff, diagnostics, lsp } },
      "%<",
      { hl = "MiniStatuslineFilename", strings = { filename } },
      "%=",
      {
         hl = "MiniStatuslineFileinfo",
         strings = { "%{get(b:, 'obsidian_status', '')}", obsidian_sync() },
      },
   })
end

statusline.setup({
   content = {
      active = active,
   },
})

vim.api.nvim_create_autocmd("User", {
   pattern = "ObsidianSyncChanged",
   command = "redrawstatus",
})
