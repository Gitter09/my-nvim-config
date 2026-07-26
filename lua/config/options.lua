-- Leader keys MUST be set before lazy.nvim loads any plugin spec.
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

local opt = vim.opt

-- Line numbers: hybrid (absolute on cursor line, relative elsewhere)
opt.number = true
opt.relativenumber = true

-- Indentation: 2 spaces, no tabs
opt.expandtab = true
opt.tabstop = 2
opt.softtabstop = 2
opt.shiftwidth = 2
opt.shiftround = true
opt.smartindent = true

-- Search
opt.ignorecase = true
opt.smartcase = true -- case-sensitive only if the query contains a capital
opt.hlsearch = true
opt.incsearch = true

-- UI
opt.termguicolors = true -- required by bufferline/kanagawa for hex colours
opt.signcolumn = "yes" -- always reserve the gutter so text never jitters
opt.cursorline = true
opt.wrap = false
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.splitbelow = true
opt.splitright = true
opt.splitkeep = "screen"
opt.pumheight = 10
opt.showmode = false -- lualine already shows the mode
opt.laststatus = 3 -- one global statusline (kanagawa reads this at setup time)
opt.cmdheight = 1
opt.winborder = "rounded" -- Neovim 0.11+: default border for all floating windows

-- Files & undo
opt.swapfile = false
opt.backup = false
opt.undofile = true -- persistent undo across sessions; powers undotree
opt.undolevels = 10000
opt.updatetime = 200 -- faster CursorHold (diagnostics, gitsigns blame)
opt.timeoutlen = 300 -- how long which-key waits before popping up
opt.confirm = true -- prompt instead of failing on :q with unsaved changes

-- Clipboard: share the macOS system clipboard with all yanks/pastes
opt.clipboard = "unnamedplus"

-- Completion behaviour (blink.cmp drives the UI; these are the vim-level knobs)
opt.completeopt = "menu,menuone,noselect"

-- Folds: treesitter-backed, but everything starts unfolded
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldenable = true

-- Whitespace rendering
opt.list = true
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- Disable unused providers to speed startup and quiet :checkhealth
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
