local colors = require("colors")
local settings = require("settings")

-- Teleport (tsh) login: time left on the current certificate. Red "OFF"
-- once it has expired or there is no login. `tsh status` is local only.
-- ~/.config/fish/functions/tsh.fish triggers tsh_update after every tsh
-- command, so it refreshes right after `tsh login`.

sbar.add("event", "tsh_update")

sbar.add("item", "tsh.top", {
  position = "right",
  icon = { drawing = false },
  label = {
    string = "TSH",
    font = { family = settings.font, style = "Semibold", size = 10.0 },
  },
  width = 0,
  padding_right = 15,
  y_offset = 6,
})

local tsh = sbar.add("item", "tsh.value", {
  position = "right",
  icon = { drawing = false },
  label = {
    string = "--",
    font = { family = settings.font, style = "Heavy", size = 12.0 },
  },
  y_offset = -4,
  padding_right = 15,
  width = 40,
  update_freq = 60,
})

-- Click: log in via the fish `tplogin` function (1Password + expect).
-- sketchybar's exec has a minimal PATH; op/fish live in Homebrew, tsh in
-- /usr/local/bin. Output goes to /tmp/tplogin.log for when it fails.
tsh:subscribe("mouse.clicked", function(_)
  tsh:set({ label = { string = "…", color = colors.white } })
  sbar.exec('export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"; '
    .. "fish -c tplogin >/tmp/tplogin.log 2>&1",
    function() sbar.trigger("tsh_update") end)
end)

-- "2026-10-30T00:44:59+03:00" -> unix seconds
local function parse_time(s)
  local y, mo, d, h, mi, sec, sign, oh, om =
    s:match("(%d+)-(%d+)-(%d+)T(%d+):(%d+):(%d+)([+-])(%d+):(%d+)")
  if not y then return nil end
  -- os.time() reads the table as local time; shift to UTC, then apply the offset.
  local local_offset = os.time() - os.time(os.date("!*t"))
  local tz = (tonumber(oh) * 3600 + tonumber(om) * 60) * (sign == "-" and -1 or 1)
  return os.time({ year = y, month = mo, day = d, hour = h, min = mi, sec = sec })
    + local_offset - tz
end

local function update()
  sbar.exec("/usr/local/bin/tsh status --format=json 2>/dev/null", function(r)
    local until_ = type(r) == "table" and r.active and r.active.valid_until
    local left = until_ and parse_time(until_) and (parse_time(until_) - os.time()) or -1

    if left <= 0 then
      tsh:set({ label = { string = "OFF", color = colors.red } })
    elseif left < 3600 then
      tsh:set({ label = { string = math.floor(left / 60) .. "m", color = colors.yellow } })
    else
      tsh:set({ label = { string = math.floor(left / 3600) .. "h", color = colors.white } })
    end
  end)
end

tsh:subscribe({ "routine", "forced", "system_woke", "tsh_update" }, update)
