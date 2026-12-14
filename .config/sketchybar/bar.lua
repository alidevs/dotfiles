local colors = require("colors")

-- Liquid glass, approximated: sketchybar has no NSGlassEffectView, so a
-- floating capsule with heavy blur, a near-clear fill and a bright rim.
-- height + y_offset = 40 keeps the window manager's top padding unchanged.
sbar.bar({
  height = 36,
  color = colors.bar.bg,
  border_color = colors.bar.border,
  border_width = 1,
  shadow = false,
  position = "top",
  sticky = true,
  padding_right = 8,
  padding_left = 8,
  corner_radius = 14,
  y_offset = 4,
  margin = 8,
  blur_radius = 60,
  notch_width = 0,
})
