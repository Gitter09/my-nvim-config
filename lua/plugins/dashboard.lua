return {
  {
    "goolord/alpha-nvim",
    event = "VimEnter",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      local alpha = require("alpha")
      local dashboard = require("alpha.themes.dashboard")
      local version = vim.version()

      local outer, core, ring = "AlphaArtOuter", "AlphaArtCore", "AlphaArtRing"
      local artwork, artwork_highlights = {}, {}
      local function add_artwork_line(...)
        local line, highlights, start = {}, {}, 0
        for _, part in ipairs({ ... }) do
          local group, text = part[1], part[2]
          if text ~= "" then
            line[#line + 1] = text
            highlights[#highlights + 1] = { group, start, start + #text }
            start = start + #text
          end
        end
        artwork[#artwork + 1] = table.concat(line)
        artwork_highlights[#artwork_highlights + 1] = highlights
      end

      add_artwork_line({ outer, "⢀" }, { core, "⣀⣀" }, { ring, "⣀⣀" }, { core, "⣀⣀" }, { outer, "⡀" })
      add_artwork_line({ outer, "⢀⣠" }, { core, "⣶⣿⣿⣿" }, { ring, "⣿⣿" }, { core, "⣿⣿⣶" }, { outer, "⣄⡀" })
      add_artwork_line({ outer, "⢀⣴⣿⠟" }, { core, "⠋⠁⠀⢀" }, { ring, "⣀⣀" }, { core, "⡀⠀⠈⠙" }, { outer, "⠻⣿⣦⡀" })
      add_artwork_line({ outer, "⣠⣿⠟⠁⠀" }, { core, "⢀⣤⣶⣿" }, { ring, "⣿⣿" }, { core, "⣿⣶⣤⡀" }, { outer, "⠀⠈⠻⣿⣄" })
      add_artwork_line({ outer, "⣰⣿⠏⠀" }, { core, "⣠⣿⠟⠋" }, { ring, "⠉⠉" }, { core, "⠉⠙⠻⣿⣄" }, { outer, "⠀⠹⣿⣆" })
      add_artwork_line({ outer, "⣼⡿⠁⠀" }, { core, "⣰⣿⠏⠀⣠" }, { ring, "⣤⣶⣶" }, { core, "⣤⣄⠀⠹⣿⣆" }, { outer, "⠀⠈⢿⣧" })
      add_artwork_line({ outer, "⣿⠃⠀⠀" }, { core, "⢸⣿⠀⣰⣿⠟" }, { ring, "⠋⠉⠉" }, { core, "⠙⠻⣿⣆⠀⣿⡇" }, { outer, "⠀⠀⠘⣿" })
      add_artwork_line({ outer, "⣿⠀⠀⠀" }, { core, "⢸⣿⠀⣿⠏⠀" }, { ring, "⢀⣤⣤⣀" }, { core, "⡀⠀⠹⣿⠀⣿⡇" }, { outer, "⠀⠀⠀⣿" })
      add_artwork_line({ outer, "⣿⠀⠀⠀" }, { core, "⢸⣿⠀⣿⠀⢰" }, { ring, "⣿⣿⣿⣿" }, { core, "⡆⠀⣿⠀⣿⡇" }, { outer, "⠀⠀⠀⣿" })
      add_artwork_line({ outer, "⣿⠀⠀⠀" }, { core, "⢸⣿⠀⣿⠀⢸" }, { ring, "⢸⣿⣿⡇" }, { core, "⠀⣿⠀⣿⡇" }, { outer, "⠀⠀⠀⣿" })
      add_artwork_line({ outer, "⣿⠀⠀⠀" }, { core, "⢸⣿⠀⣿⠀⢸" }, { ring, "⢸⣿⡿⡇" }, { core, "⠀⣿⠀⣿⡇" }, { outer, "⠀⠀⠀⣿" })
      add_artwork_line({ outer, "⣿⠀⠀⠀" }, { core, "⢸⣿⠀⣿⠀⢸" }, { ring, "⢸⣿⣿⡇" }, { core, "⠀⣿⠀⣿⡇" }, { outer, "⠀⠀⠀⣿" })
      add_artwork_line({ outer, "⠹⣿⣆⠀" }, { core, "⢸⣿⡄⠈⣿⣦" }, { ring, "⣀⣀⣴" }, { core, "⣿⠋⢠⣿⡇" }, { outer, "⠀⣰⣿⠏" })
      add_artwork_line({ outer, "⠙⣿⣦⠀" }, { core, "⠘⣿⣷⡀" }, { ring, "⠙⠻⠋" }, { core, "⢀⣾⣿⠁" }, { outer, "⠀⣰⣿⠃" })
      add_artwork_line({ outer, "⠈⢿⣦⠀" }, { core, "⠘⣿⣿⣦⡀" }, { ring, "⠈⠉" }, { core, "⢀⣴⣿⣿⠃" }, { outer, "⠀⣴⡿⠁" })
      add_artwork_line({ outer, "⠘⢿⣦⡀" }, { core, "⠀⠙⢿⣿⣿" }, { ring, "⣶⣶" }, { core, "⣿⣿⡿⠋" }, { outer, "⠀⢀⣴⡿⠃" })
      add_artwork_line({ outer, "⠙⢿⣷⣄" }, { core, "⠀⠈⠙⠻" }, { ring, "⢿⣿" }, { core, "⡿⠟⠋" }, { outer, "⠀⣠⣾⡿⠋" })
      add_artwork_line({ outer, "⠙⠻⣿⣷" }, { core, "⣦⣤" }, { ring, "⣀⣀" }, { core, "⣤⣴⣾⣿" }, { outer, "⠟⠋" })
      add_artwork_line({ outer, "⠈⠙⠻⢿" }, { core, "⣿" }, { ring, "⣿" }, { core, "⣿⡿⠟" }, { outer, "⠋" })
      add_artwork_line({ outer, "⠈⠉" }, { core, "⠛" }, { ring, "⠛" }, { core, "⠛⠉" }, { outer, "⠁" })

      dashboard.section.header.val = artwork
      dashboard.section.header.opts = {
        position = "center",
        hl = artwork_highlights,
      }

      dashboard.section.buttons.val = {
        dashboard.button("f", "󰈞  Find files", "<cmd>Telescope find_files<cr>"),
        dashboard.button("r", "󰄉  Recent files", "<cmd>Telescope oldfiles<cr>"),
        dashboard.button("g", "󰱼  Live grep", "<cmd>Telescope live_grep<cr>"),
        dashboard.button("e", "󰙅  File explorer", "<cmd>Neotree toggle reveal<cr>"),
        dashboard.button("l", "󰒲  Plugin manager", "<cmd>Lazy<cr>"),
        dashboard.button("q", "󰅚  Quit", "<cmd>qa<cr>"),
      }
      for _, button in ipairs(dashboard.section.buttons.val) do
        button.opts.hl = "AlphaButtons"
        button.opts.hl_shortcut = "AlphaButtons"
      end


      dashboard.section.footer.val = string.format(
        "Neovim v%d.%d.%d  ·  %s",
        version.major,
        version.minor,
        version.patch,
        os.date("%Y-%m-%d %H:%M")
      )
      dashboard.section.footer.opts.hl = "AlphaFooter"

      dashboard.config.layout = {
        dashboard.section.header,
        { type = "padding", val = 3 },
        dashboard.section.buttons,
        { type = "padding", val = 2 },
        dashboard.section.footer,
      }
      dashboard.config.opts.autostart = false
      alpha.setup(dashboard.config)
      alpha.config = dashboard.config

      vim.api.nvim_create_autocmd("FileType", {
        pattern = "alpha",
        callback = function(args)
          vim.bo[args.buf].buflisted = false
        end,
      })

      local first_line = vim.api.nvim_buf_get_lines(0, 0, 1, false)[1]
      local stdin = vim.uv.fs_fstat(0)
      if vim.fn.argc() == 0 and stdin and stdin.type == "char" and first_line == "" then
        alpha.start(false)
      end

    end,
  },
}
