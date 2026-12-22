local M = {}
M.sessions = {}

function M.spawn(name, cmd, cwd)
   local existing = M.sessions[name]

   if existing and vim.api.nvim_buf_is_valid(existing.buf) then
      vim.api.nvim_set_current_buf(existing.buf)
      return existing
   end

   local buf = vim.api.nvim_create_buf(false, true)
   vim.api.nvim_set_current_buf(buf)

   local session = {
      name = name,
      buf = buf,
      cwd = cwd or vim.fn.getcwd(),
      status = "running",
   }

   M.sessions[name] = session

   session.job = vim.fn.jobstart(cmd, {
      term = true,
      cwd = session.cwd,
      on_exit = function(_, code)
         session.status = code == 0 and "done" or "failed"
         session.exit_code = code

         vim.schedule(function()
            vim.notify(name .. ": " .. session.status)
         end)
      end,
   })

   vim.bo[buf].bufhidden = "hide"
   vim.api.nvim_buf_set_name(buf, "agent://" .. name)

   return session
end

function M.pick()
   local sessions = vim.tbl_values(M.sessions)

   vim.ui.select(sessions, {
      prompt = "Agent sessions",
      format_item = function(s)
         return string.format("[%s] %s", s.status, s.name)
      end,
   }, function(s)
      if s and vim.api.nvim_buf_is_valid(s.buf) then
         vim.api.nvim_set_current_buf(s.buf)
      end
   end)
end

function M.send(name, text)
   local s = assert(M.sessions[name], "Unknown agent")
   assert(s.status == "running", "Agent is not running")
   vim.api.nvim_chan_send(s.job, text .. "\r")
end

vim.api.nvim_create_user_command("Agent", function(opts)
   local name = opts.fargs[1]
   local cmd = vim.list_slice(opts.fargs, 2)
   if vim.tbl_isempty(cmd) then
      cmd = { "pi" }
   end
   M.spawn(name, cmd)
end, { nargs = "+" })

vim.api.nvim_create_user_command("Agents", M.pick, {})

vim.keymap.set("n", "<leader>aa", M.pick)
vim.keymap.set("t", "<Esc><Esc>", [[<C-\><C-n>]])
