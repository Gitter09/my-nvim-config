return {
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    cmd = "Neotree",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
      "nvim-tree/nvim-web-devicons",
    },
    keys = {
      { "<leader>e", "<cmd>Neotree toggle reveal<cr>", desc = "Explorer (neo-tree)" },
      { "<leader>ge", "<cmd>Neotree git_status<cr>", desc = "Git explorer" },
    },
    opts = {
      close_if_last_window = true,
      filesystem = {
        follow_current_file = { enabled = true },
        use_libuv_file_watcher = true, -- refresh on external file changes
        filtered_items = { visible = false, hide_dotfiles = false, hide_gitignored = true },
      },
      window = {
        width = 32,
        mappings = { ["<space>"] = "none" }, -- free <space> so it stays the leader
      },
    },
  },

  {
    "stevearc/oil.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    -- Eager: oil must claim directory buffers before anything else opens one.
    lazy = false,
    keys = {
      { "-", "<cmd>Oil<cr>", desc = "Open parent directory (oil)" },
      { "<leader>fo", "<cmd>Oil --float<cr>", desc = "Oil (float)" },
    },
    opts = {
      default_file_explorer = true, -- pairs with netrw being disabled in lazy.lua
      delete_to_trash = true, -- deletions go to macOS Trash, not oblivion
      skip_confirm_for_simple_edits = false,
      view_options = { show_hidden = true },
      float = { padding = 4, max_width = 100, max_height = 30 },
    },
  },
}
