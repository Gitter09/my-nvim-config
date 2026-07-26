---@type vim.lsp.Config
return {
  settings = {
    yaml = {
      keyOrdering = false, -- the default alphabetical-key warning is noise
      schemaStore = { enable = true },
    },
  },
}
