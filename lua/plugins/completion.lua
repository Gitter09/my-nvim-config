return {
  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {
      library = {
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
      },
    },
  },

  {
    "saghen/blink.cmp",
    dependencies = { "rafamadriz/friendly-snippets" },
    -- Pin the v1 line: `main` tracks the breaking V2 rewrite.
    -- Tagged releases ship a prebuilt Rust binary, so no `build` step is needed.
    version = "1.*",
    -- Loaded eagerly: lsp.lua calls get_lsp_capabilities() during its config.
    lazy = false,
    ---@module 'blink.cmp'
    ---@type blink.cmp.Config
    opts = {
      keymap = {
        -- Tab accepts the selection (VSCode-like) and falls through to normal
        -- indentation when no menu is open. Enter is never hijacked.
        preset = "super-tab",
      },
      completion = {
        list = {
          selection = {
            -- Recommended with super-tab: don't preselect while a snippet is active.
            preselect = function()
              return not require("blink.cmp").snippet_active({ direction = 1 })
            end,
          },
        },
        documentation = { auto_show = true, auto_show_delay_ms = 200 },
        ghost_text = { enabled = false },
        menu = { border = "rounded" },
      },
      signature = { enabled = true, window = { border = "rounded" } },
      appearance = { nerd_font_variant = "mono" },
      sources = {
        default = { "lazydev", "lsp", "path", "snippets", "buffer" },
        providers = {
          lazydev = {
            name = "LazyDev",
            module = "lazydev.integrations.blink",
            score_offset = 100, -- rank Neovim API completions above plain LSP
          },
        },
      },
      fuzzy = { implementation = "prefer_rust_with_warning" },
    },
    opts_extend = { "sources.default" },
  },
}
