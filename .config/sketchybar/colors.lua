-- Rose Pine Color Palette (Official)
return {
  -- Rosé Pine Dawn
  black = 0xfffaf4ed,   -- base
  white = 0xff575279,   -- text
  red = 0xffb4637a,     -- love
  green = 0xff286983,   -- pine
  blue = 0xff56949f,    -- foam
  yellow = 0xffea9d34,  -- gold
  orange = 0xffd7827e,  -- rose
  magenta = 0xff907aa9, -- iris
  grey = 0xff9893a5,    -- muted
  subtle = 0xff797593,  -- subtle
  overlay = 0xfff2e9e1, -- overlay
  transparent = 0x00000000,

  -- General bar colors
  bar = {
    bg = 0x1fffffff,     -- liquid glass: nearly clear, the blur does the work
    border = 0xb3ffffff, -- bright rim, the glass edge catching light
  },

  popup = {
    bg = 0xfffbfaff,
    border = 0xffe6e1f0,
  },

  -- pills sit lighter than the bar, like active Chrome tabs
  bg1 = 0xe0f8f6fd,
  bg2 = 0xffd3cbe5,
  pill_border = 0x80d3cbe5, -- lighter than bg2, only for pill outlines

  shadow = 0xff9893a5,

  -- Helper to add transparency to a color
  with_alpha = function(color, alpha)
    if alpha > 1.0 or alpha < 0.0 then return color end
    return (color & 0x00ffffff) | (math.floor(alpha * 255.0) << 24)
  end,
}
