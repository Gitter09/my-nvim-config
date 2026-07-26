---@type vim.lsp.Config
return {
  settings = {
    basedpyright = {
      analysis = {
        typeCheckingMode = "standard", -- "off" | "basic" | "standard" | "strict"
        autoSearchPaths = true,
        useLibraryCodeForTypes = true,
        diagnosticSeverityOverrides = {
          -- Ruff owns import hygiene; silence the duplicate from basedpyright.
          reportUnusedImport = "none",
        },
      },
    },
  },
}
