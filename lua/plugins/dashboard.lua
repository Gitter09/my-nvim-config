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
      -- Dense subject crop: source rows 26–37 and columns 110–259 (zero-based).
      -- U+2800 is visual whitespace; sparse perimeter noise is deliberately excluded.
      local artwork = {
        [[⠀⠀⠀⠀⠢⠀⠀⠂⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⡀⠠⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⡀⠠⠀⠀⠂⠐⠀⠀⠁⠀⠀⡀]],
        [[⠀⠀⠐⠀⠁⠄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠠⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⡀⠄⠂⠀⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⠀⠠⢀⠐⠠⠈⠀⢁⠀⢠⠀⠄⡠⢀⠆⠰⠀⠎⠠⠑⡈⠂⠐]],
        [[⠀⠀⢀⠀⠌⠀⠀⠀⠀⠀⠀⠀⠀⠀⠐⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⡀⠀⠠⠀⠂⠠⠈⠐⢀⠈⡀⠄⠠⡐⠠⢁⠂⡘⠠⢈⠂⠁⠄⠠⠁⠈⠄⠂⠐⠀⠠⠀]],
        [[⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠂⠈⢀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠠⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⡀⠄⠠⠐⠀⠂⠁⠀⠀⡀⢀⡐⢈⡐⠌⡐⢂⠰⢀⠊⠁⠀⠁⠂⠀⢀⠐⠀⠀⠈⢀⠀⠐⠀⡐⠀⠂⠐⠀⡀]],
        [[⠀⠀⠀⠀⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠁⠠⠐⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⡀⠀⡀⢀⠀⠠⠀⠐⠀⠁⠀⡀⢀⠄⠠⠐⡈⠔⡁⠢⠁⠐⠂⠐⠀⡀⠀⠀⠀⠀⡀⠁⡀⠄⠠⢀⠠⠀⠄⡁⠠⠀⠌⠀⢀⠀⡀⠀⠁⠀]],
        [[⠀⠈⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠐⡈⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⠀⠀⠀⠀⠈⠀⠄⠁⢀⠐⠀⢂⠠⠁⠄⠂⢀⠠⠀⢂⠀⢡⠈⠄⠡⢀⠡⠀⠁⠂⠀⡀⠀⠄⠐⠠⠐⠀⠠⠀⠄⠡⠈⠐⠠⠁⠐⠈⡀⢁⠀⡁⠠⠀⢁⠀⠂⠈⠀⠀⠄⠠⠁⠂]],
        [[⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⠀⠐⠈⠠⠀⠠⢁⠀⠀⠀⡀⠄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠄⠂⠀⡀⠄⠐⠀⠁⠀⠄⠀⠀⠀⢀⠀⠄⠂⠀⡀⢀⠀⠀⡀⠂⠈⠄⠂⠠⠈⠀⠀⠈⢀⠀⠄⠐⠀⠠⠐⠈⡀⠌⡀⢈⠀⠁⡀⠀⠄⠡⠀⠁⠀⠄⢀⠂⠄⡀⠂⢁⠀⠂⠄⡐⢀⠂⠌⠠⢁⠐⢀⠂⠄⠁⠌⠀⡐⠈⠠⠈⢀⠠⢀⠀⠀]],
        [[⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⡀⢈⠀⢀⠂⠀⠀⡁⠄⡠⠄⠀⠀⠀⠀⠠⠐⠀⢀⠠⠀⠂⠀⠀⠀⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⡀⠄⠂⠀⠀⠂⠀⠀⢀⠀⠀⠀⠀⠀⠀⠈⠀⢀⠠⠐⠠⠐⠀⠈⡀⠄⢂⠁⠂⢁⠠⠐⠠⠈⡄⢠⠀⠆⡈⠄⠁⢂⠁⠠⠀⠄⠠⠐⢀⠀⠄⠂⠄⡐⠈⠠⠈⠠⠐⠠⠐⠁⠂⠈⠀⠀⠀⠀⠀⠀⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⠀⠐⠀⠀⠀⠂⠁]],
        [[⠈⠀⡀⠀⠀⠀⠀⠄⠂⠁⠀⡀⢀⠂⡐⠠⠡⠘⠠⢁⠎⠀⢀⠁⡐⠀⠄⠂⢀⠀⢀⠠⠐⠀⠁⠀⡀⠐⡀⠄⠂⠁⠀⠈⠀⠀⠀⠀⠀⠀⠀⠀⡀⢀⠠⠀⠂⠀⠀⠠⠐⠀⠀⠀⠀⠀⠄⠀⠀⠀⠀⢀⠠⠐⢀⠠⠁⡐⠀⠂⡀⢁⠠⠐⢀⡁⠄⡐⢠⠀⠆⡄⠢⠘⠄⠃⡌⠠⢈⠐⠠⠈⠐⡀⠈⠄⠂⠐⠀⠈⠀⠈⢀⠈⠀⢀⠀⠄⠀⠀⠀⠀⠀⡀⠄⠀⠂⠁⡐⠀⠠⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀]],
        [[⠀⠀⠤⠁⠀⠀⠁⠠⠐⡠⢁⠐⡀⢂⠁⠆⡁⢆⠀⠣⣘⠄⠀⠂⠄⡁⠂⠌⡀⠌⠀⡄⠐⠠⢈⠐⠀⠂⠀⠀⢀⠀⠀⢀⠀⠀⡀⠄⠐⠀⠈⠀⠀⠀⠀⡀⠀⠄⠐⠀⢀⠀⠁⠠⠀⠂⠀⡀⠄⠂⠁⠂⢀⠂⠄⠠⠐⠀⡈⠀⢄⠠⢂⠌⡰⠐⠌⡐⢁⠌⡰⠠⠑⢈⢈⡐⢀⠡⡀⠆⠠⠁⠂⠄⢃⠂⠡⠈⠄⠁⠌⠀⠀⠀⠂⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠐⠀⠠⠀⡀⠄⠀⠐⠀⠀⠀]],
        [[⠀⠠⢠⠁⠂⡌⠰⡀⠁⠐⢂⢂⠰⠀⡌⠰⡁⢎⡰⢀⠱⣎⠀⠱⡈⠄⢃⠰⡐⣈⠡⢀⠃⠐⡀⠄⠂⠄⡁⠈⠄⠐⠈⡀⢀⠂⠀⠄⠂⢈⠠⠐⠠⠁⢂⠠⠐⠀⠌⠐⠀⠠⠁⠐⡀⠡⠐⢀⠈⠄⠡⠈⠀⠂⢀⡐⢠⠁⠦⠉⠆⡑⠈⠤⠐⡌⠒⣈⢂⡄⡒⢄⠣⠌⢂⠄⢃⠰⠠⠘⠄⠃⡉⡐⢠⠈⡄⢒⡐⢂⠒⠌⢂⠡⠀⠌⢠⢀⠂⡀⠀⠀⠀⠀⠁⠈⠂⠡⠈⠔⠠⠀⠄⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⡀⠀⠀⠀⠀]],
        [[⠀⠀⠀⠎⡁⠐⠠⠈⠒⢄⡈⠄⢣⠑⣌⠱⣘⠢⢅⡣⢸⢼⡀⢧⡘⡜⠌⠆⡑⣀⠢⠄⠌⡐⠠⠌⠒⡈⠠⢁⠂⠌⡐⠀⢂⡈⠔⠠⢁⠂⠄⢈⠠⠁⠄⠂⡐⠀⢂⠈⠄⠡⢈⡐⢄⠢⠑⡈⠠⢀⠂⡅⢊⠔⠡⡘⠠⠌⡐⠌⠰⢈⡑⢨⠡⢆⠓⡌⠢⠘⠐⡈⡐⢈⠠⠈⡄⡐⢄⠒⡌⠱⡀⡑⢂⠡⡐⢂⡐⣈⠐⡨⢀⠡⢁⠈⠀⠂⠑⡈⠥⡉⢆⠡⢂⠄⠀⢀⠀⠀⠀⠈⠀⠀⠡⢀⠀⠀⠀⠀⠀⠀⡀⠀⠀⠀⠀⠀⠀⠀]],
      }
      local artwork_highlights = {}
      for _, line in ipairs(artwork) do
        local band = math.floor(#line / 6)
        artwork_highlights[#artwork_highlights + 1] = {
          { outer, 0, band },
          { core, band, band * 2 },
          { ring, band * 2, band * 4 },
          { core, band * 4, band * 5 },
          { outer, band * 5, #line },
        }
      end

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
        { type = "padding", val = 0 },
        dashboard.section.buttons,
        { type = "padding", val = 0 },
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
