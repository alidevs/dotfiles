local colors = require("colors")
local settings = require("settings")

-- The clock is the bar's accent island: a rose-tinted pill, small-caps date,
-- serif time.
local cal = sbar.add("item", "calendar", {
  position = "right",
  icon = {
    color = colors.subtle,
    padding_left = 12,
    padding_right = 8,
    font = {
      family = settings.font,
      style = "Bold",
      size = 11.0,
    },
  },
  label = {
    width = 100,
    align = "right",
    padding_right = 12,
    font = {
      family = "Iowan Old Style",
      style = "Bold",
      size = 15.0,
    },
  },
  background = {
    color = colors.with_alpha(colors.orange, 0.16),
    border_color = colors.with_alpha(colors.orange, 0.35),
    border_width = 1,
    corner_radius = 8,
    height = 30,
  },
  padding_left = 15,
  update_freq = 1,
})

local function update()
  cal:set({
    icon = os.date("%a %d %b"):upper(),
    label = os.date("%I:%M:%S %p"),
  })
end

cal:subscribe({ "routine", "forced", "system_woke" }, update)
