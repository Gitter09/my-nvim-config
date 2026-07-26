---@type vim.lsp.Config
return {
  settings = {
    Lua = {
      workspace = { checkThirdParty = false },
      codeLens = { enable = true },
      hint = { enable = true, arrayIndex = "Disable" },
      doc = { privateName = { "^_" } },
      -- `vim` globals come from lazydev.nvim, so no `diagnostics.globals` needed.
    },
  },
}
