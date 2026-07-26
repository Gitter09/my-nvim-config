---@type vim.lsp.Config
return {
  -- Hover is basedpyright's job; disabling avoids two competing hover sources.
  on_attach = function(client)
    client.server_capabilities.hoverProvider = false
  end,
}
