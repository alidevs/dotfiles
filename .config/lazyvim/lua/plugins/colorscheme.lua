return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    enabled = true,
    lazy = false,
    priority = 1000,
    opts = {
      flavour = "mocha", -- latte, frappe, macchiato, mocha
      background = {     -- :h background
        light = "latte",
        dark = "mocha",
      },
      transparent_background = true,
      styles = {                 -- Handles the styles of general hi groups (see `:h highlight-args`):
        comments = { "italic" }, -- Change the style of comments
        conditionals = { "italic" },
        loops = {},
        functions = {},
        keywords = { "italic" },
        strings = {},
        variables = {},
        numbers = {},
        booleans = {},
        properties = {},
        types = {},
        operators = {},
      },
      color_overrides = {
        mocha = {
          base = "#181825",
        },
      },
      integrations = {
        cmp = true,
        blink_cmp = true,
        gitsigns = true,
        treesitter = true,
        notify = true,
        mini = {
          enabled = true,
          indentscope_color = "mauve",
        },
        dashboard = true,
        flash = true,
        markdown = true,
        mason = true,
        neotree = true,
        noice = true,
        symbols_outline = true,
        telescope = true,
        which_key = true,
      },
    },
  },
  {
    "rose-pine/neovim",
    name = "rose-pine",
    opts = {
      styles = {
        -- bg=NONE lets the terminal background show through.
        transparency = true,
      },
      -- Even with transparency these groups get solid fills that look harsh over the terminal background.
      highlight_groups = {
        WinBar = { bg = "NONE" },
        WinBarNC = { fg = "muted", inherit = false }, -- inherit=false drops rose-pine's blend, which re-adds a fill
        -- Current line: a slightly darker band than Rex's backdrop (~#2c282d).
        -- Column guide: a ┃ drawn by virt-column.nvim instead of a fill.
        CursorLine = { bg = "#221f27" },
        ColorColumn = { bg = "NONE" },
        VirtColumn = { fg = "highlight_high" },
        LspInlayHint = { fg = "muted", inherit = false },
      },
    },
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "rose-pine",
    },
  },
}
