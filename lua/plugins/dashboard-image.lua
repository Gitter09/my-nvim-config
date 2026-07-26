return {
  {
    "3rd/image.nvim",
    lazy = true,
    build = false,
    opts = {
      backend = "kitty",
      processor = "magick_cli",
      integrations = {
        markdown = { enabled = false },
        neorg = { enabled = false },
      },
    },
  },
}
