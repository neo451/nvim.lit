---@param ctx obsidian.resolver.DateCtx
---@param done fun(result: obsidian.resolver.DateResult|?, err: string|?)
return function(ctx, done)
   local opened = require("calendar").open({
      date = ctx.default_timestamp and os.date("%Y-%m-%d", ctx.default_timestamp) or nil,
      on_done = function(date)
         if not date then
            done(nil)
            return
         end
         local y, m, d = date:match("^(%d+)-(%d+)-(%d+)$")
         done({
            timestamp = os.time({ year = tonumber(y), month = tonumber(m), day = tonumber(d), hour = 0 }),
            precision = "day",
         })
      end,
   })
   if not opened then
      done(nil)
   end
end
