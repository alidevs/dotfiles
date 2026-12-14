local colors = require("colors")
local icons = require("icons")

-- ~/.config/fish/functions/brew.fish triggers brew_update after every brew
-- command, so the count refreshes right after an upgrade.
sbar.add("event", "brew_update")

local brew = sbar.add("item", "brew", {
  position = "right",
  icon = { string = icons.brew },
  label = { string = "?" },
  padding_right = 10,
  update_freq = 300,
})

-- sketchybar ignores SIGCHLD and children inherit it, so brew's Ruby never
-- gets exit statuses and `brew outdated` crashes ("undefined method
-- 'exitstatus' for nil"). perl restores the default handler before exec.
-- On failure the command prints nothing and the label shows "!".
local function brew_update()
  local cmd = 'export PATH="/opt/homebrew/bin:$PATH"; '
    .. "export HOMEBREW_NO_AUTO_UPDATE=1; "
    .. "export HOMEBREW_DOWNLOAD_CONCURRENCY=4; "
    .. "out=$(/usr/bin/perl -e '$SIG{CHLD}=q(DEFAULT); exec @ARGV' "
    .. "brew outdated --quiet 2>/dev/null) && printf '%s\\n' \"$out\" | grep -c ."

  sbar.exec(cmd, function(result)
    local count = tonumber((tostring(result):gsub("%s+", "")))
    if not count then
      brew:set({ label = "!", icon = { color = colors.red } })
      return
    end
    local color = colors.red
    local label = tostring(count)

    if count == 0 then
      color = colors.green
      label = icons.check
    elseif count < 10 then
      color = colors.white
    elseif count < 30 then
      color = colors.yellow
    elseif count < 60 then
      color = colors.orange
    end

    brew:set({ label = label, icon = { color = color } })
  end)
end

brew:subscribe({ "routine", "forced", "brew_update" }, brew_update)
