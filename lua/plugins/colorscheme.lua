return {
  {
    "rebelot/kanagawa.nvim",
    lazy = false,
    priority = 1000, -- must load before any other plugin so highlights exist
    opts = {
      compile = false,
      theme = "wave",
      background = { dark = "wave", light = "lotus" },
      transparent = false,
      dimInactive = true,
    },
    config = function(_, opts)
      require("kanagawa").setup(opts)
      -- opts alone does NOT apply the colorscheme; this call is required.
      vim.cmd.colorscheme("kanagawa")
    end,
  },
}
