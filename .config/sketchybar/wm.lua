-- Which window manager the bar follows: Vela while it runs, else yabai as before.
-- Vela's state is `vela msg query` (JSON, parsed by sbar.exec); it triggers the bar's
-- events itself (`signal` lines in its config). Nothing here polls.
local M = {}

M.vela = "/Applications/Vela.app/Contents/Helpers/vela"

-- cb(state) with Vela's state, or cb(nil) when Vela isn't running.
function M.vela_query(cb)
  sbar.exec(M.vela .. " msg query 2>/dev/null", function(r)
    cb(type(r) == "table" and r.windows and r or nil)
  end)
end

return M
