return {
  {
    "nvim-telescope/telescope.nvim",
    version = "*",
    cmd = "Telescope",
    dependencies = {
      "nvim-lua/plenary.nvim",
      { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
      "nvim-telescope/telescope-ui-select.nvim",
      "nvim-tree/nvim-web-devicons",
    },
    keys = {
      -- find / files
      { "<leader><space>", "<cmd>Telescope find_files<cr>", desc = "Find files" },
      { "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Find files" },
      { "<leader>fr", "<cmd>Telescope oldfiles<cr>", desc = "Recent files" },
      { "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "Buffers" },
      { "<leader>fc", function()
          require("telescope.builtin").find_files({ cwd = vim.fn.stdpath("config") })
        end, desc = "Find config file" },
      { "<leader>fH", function()
          require("telescope.builtin").find_files({
            cwd = vim.fn.expand("~"),
            hidden = true,
            no_ignore = true,
            file_ignore_patterns = {},
          })
        end, desc = "Find files (home)" },
      -- cheatsheet
      { "<leader>uc", function()
          require("telescope.builtin").find_files({ cwd = vim.fn.expand("~/Development/nvim-cheatsheet") })
        end, desc = "Cheatsheet: jump to topic" },
      { "<leader>uC", function()
          require("telescope.builtin").live_grep({ cwd = vim.fn.expand("~/Development/nvim-cheatsheet") })
        end, desc = "Cheatsheet: search contents" },
      -- search
      { "<leader>sg", "<cmd>Telescope live_grep<cr>", desc = "Grep (project)" },
      { "<leader>sw", "<cmd>Telescope grep_string<cr>", desc = "Grep word under cursor" },
      { "<leader>sH", function()
          require("telescope.builtin").live_grep({
            cwd = vim.fn.expand("~"),
            additional_args = function()
              return { "--hidden", "--no-ignore" }
            end,
            file_ignore_patterns = {},
          })
        end, desc = "Grep (home)" },
      { "<leader>sb", "<cmd>Telescope current_buffer_fuzzy_find<cr>", desc = "Search in buffer" },
      { "<leader>sh", "<cmd>Telescope help_tags<cr>", desc = "Help pages" },
      { "<leader>sk", "<cmd>Telescope keymaps<cr>", desc = "Keymaps" },
      { "<leader>sd", "<cmd>Telescope diagnostics<cr>", desc = "Diagnostics" },
      { "<leader>sr", "<cmd>Telescope resume<cr>", desc = "Resume last picker" },
      { "<leader>sC", "<cmd>Telescope commands<cr>", desc = "Commands" },
      -- git
      { "<leader>gc", "<cmd>Telescope git_commits<cr>", desc = "Git commits" },
      { "<leader>gs", "<cmd>Telescope git_status<cr>", desc = "Git status" },
    },
    opts = function()
      local actions = require("telescope.actions")
      return {
        defaults = {
          prompt_prefix = "  ",
          selection_caret = "  ",
          entry_prefix = "  ",
          path_display = { "truncate" },
          sorting_strategy = "ascending",
          layout_config = { horizontal = { prompt_position = "top", preview_width = 0.55 } },
          file_ignore_patterns = { "^%.git/", "node_modules/", "%.venv/", "__pycache__/", "target/", "dist/" },
          mappings = {
            i = {
              ["<C-j>"] = actions.move_selection_next,
              ["<C-k>"] = actions.move_selection_previous,
              ["<Esc>"] = actions.close, -- close from insert mode directly
              ["<C-u>"] = false, -- let <C-u> clear the prompt line instead
            },
          },
        },
        pickers = {
          find_files = { hidden = true },
        },
        extensions = {
          ["ui-select"] = { require("telescope.themes").get_dropdown({}) },
        },
      }
    end,
    config = function(_, opts)
      local telescope = require("telescope")
      telescope.setup(opts)
      telescope.load_extension("fzf")
      telescope.load_extension("ui-select")
    end,
  },
}
