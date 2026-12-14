local colors = require("colors")
local icons = require("icons")
local icon_map = require("icon_map")
local settings = require("settings")
local wm = require("wm")

-- Custom event triggered by the user's yabai signals (or Vela's, while it runs)
sbar.add("event", "window_focus")

-- Yabai window-state indicator (stack / zoom / grid / float).
-- Click toggles float on the focused window.
local yabai = sbar.add("item", "yabai", {
  label = { drawing = false },
  updates = true, -- keep listening while hidden (default is when_shown)
  associated_display = "active",
})

-- The same indicator from Vela's state: its stacked layout, floating, fullscreen.
local function vela_state(vela)
  local w
  for _, x in ipairs(vela.windows) do
    if x.wid == vela.focus then w = x end
  end
  if w and w.stack then
    yabai:set({
      drawing = true,
      icon = { string = icons.yabai.stack, color = colors.red },
      label = { drawing = true, string = string.format("[%d/%d]", w.stack[1], w.stack[2]) },
    })
    return
  end
  local icon, color
  if w and w.kind == "floating" then
    icon, color = icons.yabai.float, colors.magenta
  elseif w and w.kind == "fullscreen" then
    icon, color = icons.yabai.fullscreen_zoom, colors.green
  end
  yabai:set({ drawing = icon ~= nil, icon = { string = icon or "", color = color }, label = { drawing = false } })
end

local function window_state()
  wm.vela_query(function(vela)
    if vela then return vela_state(vela) end
    sbar.exec("yabai -m query --windows --window", function(w)
      if type(w) ~= "table" then return end

      if (w["stack-index"] or 0) > 0 then
        sbar.exec("yabai -m query --windows --window stack.last", function(last)
          yabai:set({
            drawing = true,
            icon = { string = icons.yabai.stack, color = colors.red },
            label = { drawing = true, string = string.format("[%d/%d]", w["stack-index"], last["stack-index"]) },
          })
        end)
        return
      end

      -- Normal tiled window: show nothing
      local icon, color
      if w["is-floating"] then
        icon, color = icons.yabai.float, colors.magenta
      elseif w["has-fullscreen-zoom"] then
        icon, color = icons.yabai.fullscreen_zoom, colors.green
      elseif w["has-parent-zoom"] then
        icon, color = icons.yabai.parent_zoom, colors.blue
      end
      yabai:set({ drawing = icon ~= nil, icon = { string = icon or "", color = color }, label = { drawing = false } })
    end)
  end)
end

yabai:subscribe({ "window_focus", "front_app_switched", "forced" }, window_state)
yabai:subscribe("mouse.clicked", function(_)
  wm.vela_query(function(vela)
    local toggle = vela and (wm.vela .. " msg toggle-floating") or "yabai -m window --toggle float"
    sbar.exec(toggle, window_state)
  end)
end)

-- Focused application name + app icon
local front_app = sbar.add("item", "front_app", {
  icon = {
    drawing = true,
    font = settings.app_font,
    color = colors.orange,
  },
  padding_left = 0,
  label = {
    color = colors.white,
    font = {
      family = "Iowan Old Style",
      style = "Bold Italic",
      size = 15.0,
    },
  },
  associated_display = "active",
})

front_app:subscribe("front_app_switched", function(env)
  front_app:set({
    label = { string = env.INFO },
    icon = { string = icon_map[env.INFO] or ":default:" },
  })
end)
