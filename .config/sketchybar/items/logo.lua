local colors = require("colors")

-- Signature mark: a rose, for Rosé Pine
sbar.add("item", "logo", {
  icon = {
    string = "✿",
    font = { family = "SF Pro", style = "Regular", size = 19.0 },
    color = colors.red,
    padding_left = 4,
    padding_right = 6,
  },
  label = { drawing = false },
  associated_display = "active",
})
