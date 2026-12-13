vim.api.nvim_create_autocmd("BufEnter", {
   pattern = "guh://*",
   callback = function(ev)
      vim.lsp.start(vim.lsp.config.guh_ls, { bufnr = ev.buf })
   end,
   desc = "Attach Guh code-action LSP to guh:// buffers",
})

-- -- jieba.nvim's plugin script installs global mappings. Expose only its Lua
-- -- modules (not its plugin directory); Markdown installs buffer-local mappings
-- -- in after/ftplugin/markdown.lua instead.
-- vim.pack.add({
--    { src = "https://github.com/neo451/jieba.nvim", name = "jieba.nvim" },
-- }, {
--    load = function(plugin)
--       local path = vim.fs.joinpath(plugin.path, "lua")
--       package.path = package.path .. ";" .. path .. "/?.lua;" .. path .. "/?/init.lua"
--    end,
-- })

require("qol.search")
require("qol.easymotion")
require("qol.lsp_dial")
require("spell")
require("babel").enable(true)
-- require("pomodoro").setup()

-- vim.keymap.set("n", "<leader>fy", function()
--    require("cliphist_picker").open()
-- end, { desc = "Clipboard history" })

-- require("quickfix")
-- require("diy.fuzzy").enable(false)

-- require("ob_git").setup({
--    pull_on_startup = false,
-- })

-- require("dict-lsp")
vim.api.nvim_create_user_command("MediaDbDebugSearch", function(opts)
   local manager = require("obsidian.media-db.manager")
   local MediaType = require("obsidian.media-db.types").MediaType

   local args = vim.split(opts.args, "%s+", { trimempty = true })
   local query = args[1]
   if not query or query == "" then
      vim.notify("usage: MediaDbDebugSearch <query> [type] [api]", vim.log.levels.ERROR)
      return
   end

   local search_opts = {}
   if args[2] and MediaType[args[2]] then
      search_opts.types = { MediaType[args[2]] }
   end
   if args[3] then
      search_opts.apis = { args[3] }
   end

   local results = manager.search(query, search_opts)
   vim.print(string.format("=== %d results for %q ===", #results, query))
   vim.print(results)
end, {
   nargs = "+",
   desc = "Dump media-db search results via vim.print",
})
