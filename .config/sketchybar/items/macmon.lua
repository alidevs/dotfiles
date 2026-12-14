local colors = require("colors")
local settings = require("settings")

-- TEMP and RAM from one macmon sample. Same two-row layout as cpu.lua:
-- small header over a bold value. Right-side items: first added sits
-- furthest right, so the bar reads CPU | RAM | TEMP.

local function header(name, text)
  sbar.add("item", name, {
    position = "right",
    icon = { drawing = false },
    label = {
      string = text,
      font = { family = settings.font, style = "Semibold", size = 10.0 },
    },
    width = 0,
    padding_right = 15,
    y_offset = 6,
  })
end

local function value(name, props)
  return sbar.add("item", name, {
    position = "right",
    icon = { drawing = false },
    label = {
      string = "--",
      font = { family = settings.font, style = "Heavy", size = 12.0 },
    },
    y_offset = -4,
    padding_right = 15,
    width = 40,
    padding_left = props.padding_left,
    update_freq = props.update_freq,
  })
end

header("temp.top", "TEMP")
-- 2s like the CPU graph, so both graphs scroll at the same speed
local temp = value("temp.value", { update_freq = 2 })
header("ram.top", "RAM")
-- Gap so the graph's newest (rightmost) samples don't run under the value
local ram = value("ram.value", { padding_left = 15 })
local ram_graph = sbar.add("graph", "ram.graph", 50, {
  position = "right",
  graph = { color = colors.magenta, fill_color = colors.with_alpha(colors.magenta, 0.3) },
  label = { drawing = false },
  icon = { drawing = false },
  background = { height = 30, drawing = true, color = colors.transparent },
})

local function level(v, warn, crit)
  if v >= crit then return colors.red end
  if v >= warn then return colors.yellow end
  return colors.white
end

local function update()
  sbar.exec("/opt/homebrew/bin/macmon pipe -s 1 -i 500", function(r)
    if type(r) ~= "table" then return end

    local c = r.temp and r.temp.cpu_temp_avg
    if c then
      temp:set({ label = { string = string.format("%d°", math.floor(c + 0.5)), color = level(c, 70, 85) } })
    end

    local m = r.memory
    if m and m.ram_total and m.ram_total > 0 then
      local pct = m.ram_usage * 100 / m.ram_total
      ram:set({ label = { string = string.format("%d%%", math.floor(pct + 0.5)), color = level(pct, 80, 90) } })
      ram_graph:push({ pct / 100 })
    end
  end)
end

temp:subscribe({ "routine", "forced", "system_woke" }, update)
