local map = vim.keymap.set

-- Clear search highlight
map({ "i", "n" }, "<Esc>", "<cmd>noh<cr><Esc>", { desc = "Escape and clear hlsearch" })

-- Save
map({ "i", "x", "n", "s" }, "<C-s>", "<cmd>w<cr><Esc>", { desc = "Save file" })

-- Window navigation
map("n", "<C-h>", "<C-w>h", { desc = "Go to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Go to lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Go to upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Go to right window" })

-- Window resizing
map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Increase window height" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Decrease window height" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Decrease window width" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Increase window width" })

-- Window splits
map("n", "<leader>w-", "<C-w>s", { desc = "Split window below" })
map("n", "<leader>w|", "<C-w>v", { desc = "Split window right" })
map("n", "<leader>wd", "<C-w>c", { desc = "Delete window" })

-- Buffers
map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Previous buffer" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next buffer" })
map("n", "<leader>bb", "<cmd>e #<cr>", { desc = "Switch to other buffer" })
map("n", "<leader>bd", "<cmd>bdelete<cr>", { desc = "Delete buffer" })

-- Move lines up/down, keeping indentation correct
map("n", "<A-j>", "<cmd>m .+1<cr>==", { desc = "Move line down" })
map("n", "<A-k>", "<cmd>m .-2<cr>==", { desc = "Move line up" })
map("v", "<A-j>", ":m '>+1<cr>gv=gv", { desc = "Move selection down" })
map("v", "<A-k>", ":m '<-2<cr>gv=gv", { desc = "Move selection up" })

-- Keep selection after indenting
map("v", "<", "<gv", { desc = "Indent left and reselect" })
map("v", ">", ">gv", { desc = "Indent right and reselect" })

-- Centre the view when jumping through search results / half pages
map("n", "n", "nzzzv", { desc = "Next search result (centred)" })
map("n", "N", "Nzzzv", { desc = "Prev search result (centred)" })
map("n", "<C-d>", "<C-d>zz", { desc = "Half page down (centred)" })
map("n", "<C-u>", "<C-u>zz", { desc = "Half page up (centred)" })

-- Diagnostics
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line diagnostics" })
map("n", "]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, { desc = "Next diagnostic" })
map("n", "[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, { desc = "Prev diagnostic" })

-- Quit
map("n", "<leader>qq", "<cmd>qa<cr>", { desc = "Quit all" })

-- Lazy UI
map("n", "<leader>uL", "<cmd>Lazy<cr>", { desc = "Lazy plugin manager" })
map("n", "<leader>uM", "<cmd>Mason<cr>", { desc = "Mason tool manager" })

-- Cheatsheet: `:Cheatsheet` opens the index, `:Cheatsheet <topic>` opens one file.
local cheatsheet_dir = vim.fn.expand("~/Development/nvim-cheatsheet")

local function cheatsheet_topics()
  local names = {}
  for name, type in vim.fs.dir(cheatsheet_dir) do
    if type == "file" and name:match("%.md$") then
      table.insert(names, (name:gsub("%.md$", "")))
    end
  end
  table.sort(names)
  return names
end

vim.api.nvim_create_user_command("Cheatsheet", function(args)
  local target = args.args ~= "" and (args.args .. ".md") or "00-index.md"
  local path = cheatsheet_dir .. "/" .. target
  if vim.fn.filereadable(path) == 0 then
    vim.notify("Cheatsheet not found: " .. path, vim.log.levels.ERROR)
    return
  end
  vim.cmd.edit(vim.fn.fnameescape(path))
end, {
  nargs = "?",
  complete = cheatsheet_topics,
  desc = "Open the Neovim cheatsheet",
})
