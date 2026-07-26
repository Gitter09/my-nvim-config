-- Entry point. Order matters:
-- options first (it sets mapleader, which lazy.nvim requires before setup),
-- then lazy (plugins), then keymaps/autocmds so they can override plugin defaults.
require("config.options")
require("config.lazy")
require("config.keymaps")
require("config.autocmds")
