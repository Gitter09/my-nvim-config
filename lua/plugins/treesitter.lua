return {
  {
    "nvim-treesitter/nvim-treesitter",
    -- `main` is the default branch and the only one supporting Neovim 0.12.
    -- This plugin does not support lazy-loading.
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local ts = require("nvim-treesitter")
      ts.setup({ install_dir = vim.fn.stdpath("data") .. "/site" })

      ts.install({
        "bash", "c", "css", "diff", "dockerfile", "git_config", "gitcommit",
        "gitignore", "go", "gomod", "gosum", "html", "javascript", "jsdoc",
        "json", "jsonc", "lua", "luadoc", "luap", "markdown", "markdown_inline",
        "printf", "python", "query", "regex", "rust", "toml", "tsx",
        "typescript", "vim", "vimdoc", "yaml",
      })

      -- Highlighting/folds/indent are core Neovim features that the plugin
      -- no longer switches on. Enable per-buffer for any filetype that has a
      -- parser; silently skip the rest.
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("cfg_treesitter", { clear = true }),
        callback = function(event)
          local ft = vim.bo[event.buf].filetype
          local lang = vim.treesitter.language.get_lang(ft) or ft
          if not pcall(vim.treesitter.start, event.buf, lang) then
            return -- no parser installed for this filetype
          end
          vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
          vim.wo[0][0].foldmethod = "expr"
          vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end,
      })
    end,
  },

  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    config = function()
      require("nvim-treesitter-textobjects").setup({
        select = {
          lookahead = true,
          selection_modes = {
            ["@function.outer"] = "V",
            ["@class.outer"] = "V",
            ["@parameter.outer"] = "v",
          },
        },
      })

      local select = require("nvim-treesitter-textobjects.select")
      local objects = {
        ["af"] = "@function.outer", ["if"] = "@function.inner",
        ["ac"] = "@class.outer",    ["ic"] = "@class.inner",
        ["aa"] = "@parameter.outer",["ia"] = "@parameter.inner",
      }
      for lhs, query in pairs(objects) do
        vim.keymap.set({ "x", "o" }, lhs, function()
          select.select_textobject(query, "textobjects")
        end, { desc = "Textobject " .. query })
      end
    end,
  },
}
