return function()
   require("calendar").open({
      on_done = function(date)
         if date then
            vim.cmd("Obsidian today " .. date)
         end
      end,
   })
end
