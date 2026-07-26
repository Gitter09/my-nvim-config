return {
  {
    "rebelot/kanagawa.nvim",
    lazy = false,
    priority = 1000, -- must load before any other plugin so highlights exist
    opts = {
      compile = false,
      theme = "wave",
      background = { dark = "wave", light = "lotus" },
      transparent = true,
      dimInactive = true,
    },
    config = function(_, opts)
      require("kanagawa").setup(opts)
      -- opts alone does NOT apply the colorscheme; this call is required.
      vim.cmd.colorscheme("kanagawa")
      local palette = require("kanagawa.colors").setup().palette
      local set_hl = vim.api.nvim_set_hl
      set_hl(0, "Normal", { bg = "NONE" })
      set_hl(0, "NormalNC", { bg = "NONE" })
      set_hl(0, "EndOfBuffer", { bg = "NONE" })
      set_hl(0, "SignColumn", { bg = "NONE" })
      set_hl(0, "LineNr", { bg = "NONE" })
      set_hl(0, "CursorLineNr", { bg = "NONE", fg = palette.springBlue, bold = true })
      set_hl(0, "AlphaHeader", { fg = palette.springBlue, bold = true })
      set_hl(0, "AlphaButtons", { fg = palette.fujiWhite })
      set_hl(0, "AlphaFooter", { fg = palette.fujiGray })
      set_hl(0, "AlphaArtOuter", { fg = palette.dragonBlue })
      set_hl(0, "AlphaArtCore", { fg = palette.fujiWhite })
      set_hl(0, "AlphaArtRing", { fg = palette.dragonOrange })
      set_hl(0, "NormalFloat", { bg = palette.sumiInk3 })
      set_hl(0, "FloatBorder", { fg = palette.springBlue, bg = palette.sumiInk3 })
      set_hl(0, "Pmenu", { fg = palette.fujiWhite, bg = palette.sumiInk3 })
      set_hl(0, "TelescopeNormal", { bg = palette.sumiInk3 })
      set_hl(0, "NeoTreeNormal", { bg = palette.sumiInk3 })
      set_hl(0, "NeoTreeNormalNC", { fg = palette.fujiWhite, bg = palette.sumiInk3 })
      set_hl(0, "NeoTreeSignColumn", { fg = palette.sumiInk6, bg = palette.sumiInk3 })
    end,
  },
}
