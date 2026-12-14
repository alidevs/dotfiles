local colors = require("colors")
local settings = require("settings")

-- Claude account usage via cswap (github: claude-swap). Shows up to two
-- accounts in the bar as "P" / "W" (Personal / Work) with the worse of the
-- 5h/7d usage; the active account is a filled bright dot, inactive is hollow
-- + dimmed. Kept short so the right side clears the laptop notch.
-- Hovering pops up a per-account breakdown (5h / 7d / scoped) rendered as
-- native slider bars with reset countdowns. Clicking a slot switches account.

-- sketchybar's exec runs with a minimal PATH; cswap lives in ~/.local/bin
local PATH = 'export PATH="$HOME/.local/bin:/opt/homebrew/bin:$PATH"; '

-- ponytail: map cswap account number -> bar label; falls back to org name
local LABELS = { [1] = "Personal", [2] = "Work" }

local mono = { family = "Menlo", style = "Regular", size = 11.0 }

local function color_for(pct)
  if pct >= 90 then
    return colors.red
  elseif pct >= 75 then
    return colors.orange
  elseif pct >= 50 then
    return colors.yellow
  end
  return colors.green
end

local function age_str(s)
  if s < 60 then
    return math.floor(s) .. "s"
  elseif s < 3600 then
    return math.floor(s / 60) .. "m"
  elseif s < 86400 then
    return math.floor(s / 3600) .. "h"
  end
  return math.floor(s / 86400) .. "d"
end

-- tab-split preserving empty fields (countdowns contain spaces)
local function split_tabs(s)
  local t, pos = {}, 1
  while true do
    local i = s:find("\t", pos, true)
    if not i then
      t[#t + 1] = s:sub(pos)
      return t
    end
    t[#t + 1] = s:sub(pos, i - 1)
    pos = i + 1
  end
end

local dot = {
  font = { family = settings.font, style = "Bold", size = 10.0 },
  padding_right = 5,
}

-- Two bar slots. On position=right the first added sits furthest right, so add
-- slot 2 first to keep left-to-right order [Personal, Work].
local slot2 = sbar.add("item", "cswap.2", {
  position = "right",
  drawing = false,
  icon = dot,
  padding_left = 6,
  padding_right = 6,
})

local slot1 = sbar.add("item", "cswap.1", {
  position = "right",
  icon = dot,
  label = { string = "…" },
  padding_left = 10,
  padding_right = 6,
  update_freq = 300,
  -- popup.height sets the vertical pitch of popup rows (default is bar height,
  -- 40, which is far too airy); keep it tight.
  popup = { align = "left", height = 24 },
})

local slots = { slot1, slot2 }

-- Popup rows, attached to slot 1's popup. Created once, updated in place so
-- hovering just toggles drawing.
local function pop_head(name)
  return sbar.add("item", name, {
    position = "popup.cswap.1",
    icon = { drawing = false },
    label = {
      string = "",
      align = "left",
      font = { family = settings.font, style = "Semibold", size = 13.0 },
    },
    padding_left = 12,
    padding_right = 12,
    background = { height = 24, drawing = false },
  })
end

local function pop_metric(name)
  return sbar.add("slider", name, 110, {
    position = "popup.cswap.1",
    icon = {
      string = "",
      width = 48,
      align = "left",
      font = mono,
      color = colors.subtle,
    },
    label = {
      string = "",
      width = 150,
      align = "left",
      font = mono,
      color = colors.subtle,
    },
    slider = {
      background = { height = 4, corner_radius = 2, color = colors.bg2 },
      highlight_color = colors.green,
      percentage = 0,
      knob = { drawing = false },
    },
    padding_left = 12,
    padding_right = 12,
    background = { height = 20, drawing = false },
  })
end

local pop = {}
pop[1] = {
  head = pop_head("cswap.pop.1.head"),
  m5 = pop_metric("cswap.pop.1.m5"),
  m7 = pop_metric("cswap.pop.1.m7"),
  sc = pop_metric("cswap.pop.1.sc"),
}
pop[2] = {
  head = pop_head("cswap.pop.2.head"),
  m5 = pop_metric("cswap.pop.2.m5"),
  m7 = pop_metric("cswap.pop.2.m7"),
  sc = pop_metric("cswap.pop.2.sc"),
}

sbar.add("event", "cswap_update")

local function set_metric(item, label, pct, reset)
  item:set({
    drawing = true,
    icon = { string = label },
    label = { string = string.format("%3d%%   resets %s", pct, reset) },
    slider = { percentage = pct, highlight_color = color_for(pct) },
  })
end

-- active[i]: true/false for a listed account, nil when slot i has none
local active = {}
local hovering = false
local reveal

-- ponytail: cap at the first 2 accounts (.accounts[:2]) per the request
local function refresh()
  local cmd = PATH .. "cswap list --json 2>/dev/null | jq -r '.accounts[:2][] | ["
    .. ".number, (.active|tostring), (.usageAgeSeconds // 0 | floor), .email, (.organizationName // \"\"), "
    .. "(.usage.fiveHour.pct // 0 | floor), (.usage.fiveHour.countdown // \"\"), "
    .. "(.usage.sevenDay.pct // 0 | floor), (.usage.sevenDay.countdown // \"\"), "
    .. "(.usage.scoped[0].name // \"\"), (.usage.scoped[0].pct // 0 | floor), (.usage.scoped[0].countdown // \"\")"
    .. "] | @tsv'"

  sbar.exec(cmd, function(out)
    local i = 0
    for line in (out or ""):gmatch("[^\n]+") do
      local f = split_tabs(line)
      local num = tonumber(f[1])
      if num and i < 2 then
        i = i + 1
        local is_active = f[2] == "true"
        local age = tonumber(f[3]) or 0
        local email, org = f[4], f[5]
        local h5, h5r = tonumber(f[6]) or 0, f[7]
        local d7, d7r = tonumber(f[8]) or 0, f[9]
        local scn, scp, scr = f[10], tonumber(f[11]) or 0, f[12]
        local worst = math.max(h5, d7)
        local name = LABELS[num] or (org ~= "" and org) or ("Acct " .. num)

        active[i] = is_active
        slots[i]:set({
          icon = { string = is_active and "●" or "○", color = color_for(worst) },
          label = {
            string = string.format("%s %d%%", name:sub(1, 1), worst),
            color = is_active and colors.white or colors.subtle,
          },
          click_script = PATH .. "cswap switch " .. num
            .. " >/dev/null 2>&1; sketchybar --trigger cswap_update",
        })

        local p = pop[i]
        local marker = is_active and "●  active" or ("updated " .. age_str(age) .. " ago")
        local head = (org ~= ""
          and string.format("%s   %s   [%s]", name, email, org)
          or string.format("%s   %s", name, email)) .. "      " .. marker
        p.head:set({
          drawing = true,
          label = { string = head, color = is_active and colors.white or colors.subtle },
        })
        set_metric(p.m5, "5h", h5, h5r)
        set_metric(p.m7, "7d", d7, d7r)
        if scn ~= "" then
          set_metric(p.sc, scn, scp, scr)
        else
          p.sc:set({ drawing = false })
        end
      end
    end

    for j = i + 1, #slots do
      active[j] = nil
      slots[j]:set({ drawing = false })
      local p = pop[j]
      p.head:set({ drawing = false })
      p.m5:set({ drawing = false })
      p.m7:set({ drawing = false })
      p.sc:set({ drawing = false })
    end

    reveal()
    if i == 0 then
      slot1:set({
        drawing = true,
        icon = { string = "○", color = colors.grey },
        label = { string = "cswap ?", color = colors.grey },
        click_script = "",
      })
    end
  end)
end

-- Hover popup with a small debounce so moving between the two slots doesn't
-- flicker the popup closed. The inactive account only shows while hovering.
function reveal()
  local any_active = active[1] or active[2]
  for j, s in ipairs(slots) do
    if active[j] ~= nil then
      s:set({ drawing = active[j] or hovering or not any_active })
    end
  end
end

local function show()
  hovering = true
  reveal()
  slot1:set({ popup = { drawing = true } })
end
local function hide()
  hovering = false
  sbar.exec("sleep 0.12", function()
    if not hovering then
      reveal()
      slot1:set({ popup = { drawing = false } })
    end
  end)
end

slot1:subscribe("mouse.entered", show)
slot2:subscribe("mouse.entered", show)
slot1:subscribe("mouse.exited", hide)
slot2:subscribe("mouse.exited", hide)
slot1:subscribe({ "routine", "forced", "cswap_update", "system_woke" }, refresh)
