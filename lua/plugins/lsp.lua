-- lspconfig names. mason-lspconfig translates these to Mason package names
-- (lua_ls -> lua-language-server, jsonls -> json-lsp, ...).
local servers = {
  "lua_ls",
  "vtsls",
  "eslint",
  "tailwindcss",
  "html",
  "cssls",
  "basedpyright",
  "ruff",
  "rust_analyzer",
  "jsonls",
  "yamlls",
  "taplo",
  "marksman",
}

-- Mason package names for non-LSP tools (formatters).
local tools = {
  "stylua",
  "prettierd",
  "prettier",
}

-- gopls and the Go formatters are installed by Mason *via the Go toolchain*,
-- so they must be skipped when `go` is absent or installation hard-fails.
if vim.fn.executable("go") == 1 then
  table.insert(servers, "gopls")
  vim.list_extend(tools, { "goimports", "gofumpt" })
end

return {
  { "mason-org/mason.nvim", opts = {} },

  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "mason-org/mason.nvim" },
    opts = {
      ensure_installed = tools,
      run_on_start = true, -- auto-install missing tools on startup
      auto_update = false,
    },
  },

  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "mason-org/mason.nvim",
      "mason-org/mason-lspconfig.nvim",
      "saghen/blink.cmp",
    },
    config = function()
      -- Diagnostics presentation: virtual lines under the *current* line only.
      -- Full-buffer virtual_lines is unreadably noisy; signs still mark every
      -- other diagnostic in the gutter.
      vim.diagnostic.config({
        virtual_text = false,
        virtual_lines = { current_line = true },
        underline = true,
        update_in_insert = false,
        severity_sort = true,
        float = { border = "rounded", source = true },
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = " ",
            [vim.diagnostic.severity.WARN] = " ",
            [vim.diagnostic.severity.INFO] = " ",
            [vim.diagnostic.severity.HINT] = " ",
          },
        },
      })

      -- Broadcast blink.cmp's completion capabilities to EVERY server at once.
      -- blink does not register these itself. '*' is the lowest-priority layer,
      -- so any per-server value in after/lsp/ still wins.
      vim.lsp.config("*", {
        capabilities = require("blink.cmp").get_lsp_capabilities(),
      })

      -- Buffer-local keymaps, bound only where a server actually attaches.
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("cfg_lsp_attach", { clear = true }),
        callback = function(event)
          local function map(lhs, rhs, desc, mode)
            vim.keymap.set(mode or "n", lhs, rhs, { buffer = event.buf, desc = "LSP: " .. desc })
          end
          map("gd", vim.lsp.buf.definition, "Goto definition")
          map("gD", vim.lsp.buf.declaration, "Goto declaration")
          map("gr", vim.lsp.buf.references, "References")
          map("gI", vim.lsp.buf.implementation, "Goto implementation")
          map("gy", vim.lsp.buf.type_definition, "Goto type definition")
          map("K", vim.lsp.buf.hover, "Hover documentation")
          map("<leader>cr", vim.lsp.buf.rename, "Rename symbol")
          map("<leader>ca", vim.lsp.buf.code_action, "Code action", { "n", "v" })
          map("<leader>cs", vim.lsp.buf.document_symbol, "Document symbols")

          -- Inlay hints, where the server supports them.
          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if client and client:supports_method("textDocument/inlayHint") then
            vim.lsp.inlay_hint.enable(true, { bufnr = event.buf })
            map("<leader>uh", function()
              vim.lsp.inlay_hint.enable(
                not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }),
                { bufnr = event.buf }
              )
            end, "Toggle inlay hints")
          end
        end,
      })

      -- Installs anything missing, then calls vim.lsp.enable() on each server.
      -- `handlers` and `automatic_installation` no longer exist in 2.x.
      require("mason-lspconfig").setup({
        ensure_installed = servers,
        automatic_enable = true,
      })
    end,
  },
}
