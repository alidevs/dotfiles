local colors = require("colors")
local icons = require("icons")
local icon_map = require("icon_map")
local settings = require("settings")
local wm = require("wm")

-- Custom event triggered by the user's yabai signals (or Vela's, while it runs)
sbar.add("event", "windows_on_spaces")

-- Each space is a token: number + its app icons, no boxes. The focused space
-- becomes a solid iris chip (cream ink); hovering tints the others.
local selected_space = {}
local function space_selection(env)
  local selected = env.SELECTED == "true"
  selected_space[env.NAME] = selected
  sbar.animate("tanh", 15, function()
    sbar.set(env.NAME, {
      icon = { highlight = selected },
      label = { highlight = selected },
      background = { color = selected and colors.magenta or colors.transparent },
    })
  end)
end

local function space_hover(env)
  if selected_space[env.NAME] then return end
  sbar.set(env.NAME, {
    background = { color = env.SENDER == "mouse.entered" and colors.bg2 or colors.transparent },
  })
end

-- macOS key codes for 1..9, 0 (⌥N = native "Switch to Desktop N", IDs 118–127)
local desktop_keys = { 18, 19, 20, 21, 23, 22, 26, 28, 25, 29 }

-- Left click focuses, right click destroys the space (port of space.sh)
local function space_click(env)
  if env.BUTTON == "right" then
    sbar.exec("yabai -m space --destroy " .. env.SID)
    sbar.trigger("space_change")
    sbar.trigger("windows_on_spaces")
    return
  end
  wm.vela_query(function(vela)
    if vela then
      -- Vela shows the Space itself, on whichever display has it.
      for _, s in ipairs(vela.spaces) do
        if s.index == tonumber(env.SID) then
          sbar.exec(wm.vela .. " msg show-space " .. s.id)
        end
      end
      return
    end
    -- ponytail: yabai's scripting addition is broken on macOS 27.2, so
    -- `yabai -m space --focus` is a no-op; press the native ⌥N shortcut
    -- instead (spaces 1–10 only). Restore the yabai call once it's fixed upstream.
    local key = desktop_keys[tonumber(env.SID)]
    if key then
      sbar.exec("osascript -e 'tell application \"System Events\" to key code "
        .. key .. " using option down'")
    end
  end)
end

for sid = 1, 15, 1 do
  local name = "space." .. sid

  local space = sbar.add("space", name, {
    associated_space = sid,
    icon = {
      string = tostring(sid),
      font = { family = "SF Pro Rounded", style = "Bold", size = 14.0 },
      padding_left = 10,
      padding_right = 10,
      highlight_color = colors.black,
    },
    background = { color = colors.transparent, height = 26, corner_radius = 8 },
    padding_left = 1,
    padding_right = 1,
    label = {
      -- App-icon strip, populated by update_strips (windows_on_spaces)
      font = settings.app_font,
      color = colors.subtle,
      highlight_color = colors.black,
      padding_left = 0,
      padding_right = 10,
      y_offset = -1,
      drawing = false,
    },
  })

  space:subscribe("space_change", space_selection)
  space:subscribe("mouse.clicked", space_click)
  space:subscribe({ "mouse.entered", "mouse.exited" }, space_hover)
end

-- Fill a space's label with the icons of its apps (names); empty spaces show
-- only their (greyed) number.
local function set_strip(index, names)
  table.sort(names)
  local glyphs = {}
  for _, app in ipairs(names) do
    glyphs[#glyphs + 1] = icon_map[app] or ":default:"
  end
  local occupied = #names > 0
  sbar.set("space." .. index, {
    icon = { color = occupied and colors.white or colors.grey, padding_right = occupied and 6 or 10 },
    label = { string = table.concat(glyphs, " "), drawing = occupied },
  })
end

local function update_strips()
  wm.vela_query(function(vela)
    if vela then
      for _, s in ipairs(vela.spaces) do
        set_strip(s.index, s.apps)
      end
      return
    end
    sbar.exec("yabai -m query --spaces", function(spaces)
      sbar.exec("yabai -m query --windows", function(windows)
        if type(spaces) ~= "table" or type(windows) ~= "table" then return end

        local apps = {}
        for _, w in ipairs(windows) do
          apps[w.space] = apps[w.space] or {}
          apps[w.space][w.app] = true
        end

        for _, s in ipairs(spaces) do
          local names = {}
          for app in pairs(apps[s.index] or {}) do names[#names + 1] = app end
          set_strip(s.index, names)
        end
      end)
    end)
  end)
end

sbar.add("item", "spaces.strips", { drawing = false, updates = true })
  :subscribe({ "windows_on_spaces", "space_change", "forced" }, update_strips)

-- Separator that creates a new yabai space on click
local separator = sbar.add("item", "separator", {
  icon = {
    string = icons.separator,
    font = {
      family = settings.font,
      style = "Heavy",
      size = 16.0,
    },
    color = colors.magenta,
  },
  padding_left = 15,
  padding_right = 15,
  label = { drawing = false },
  associated_display = "active",
})

separator:subscribe("mouse.clicked", function(_)
  sbar.exec("yabai -m space --create")
  sbar.trigger("space_change")
end)
