local function assert_equal(actual, expected, label)
  assert(actual == expected, string.format("%s: expected %s, got %s", label, vim.inspect(expected), vim.inspect(actual)))
end

local alpha_ok, alpha = pcall(require, "alpha")
assert(alpha_ok, "alpha.nvim must be installed")
assert(vim.bo.filetype == "alpha", "empty startup must open the Alpha dashboard")

local function highlight(name)
  return vim.api.nvim_get_hl(0, { name = name, link = false })
end

assert_equal(highlight("Normal").bg, nil, "Normal must be transparent")
assert_equal(highlight("NormalNC").bg, nil, "NormalNC must be transparent")
assert(highlight("NormalFloat").bg ~= nil, "NormalFloat must remain readable")
assert(highlight("Pmenu").bg ~= nil, "Pmenu must remain readable")
assert(highlight("Pmenu").fg ~= nil, "Pmenu foreground must remain readable")
assert(highlight("TelescopeNormal").bg ~= nil, "TelescopeNormal must remain readable")
assert(highlight("NeoTreeNormal").bg ~= nil, "NeoTreeNormal must remain readable")
assert(vim.fn.maparg("<Space>ff", "n") ~= "", "project file search mapping must remain")
assert(vim.fn.maparg("<Space>fH", "n") ~= "", "home file search mapping must remain")
assert(vim.fn.maparg("<Space>e", "n") ~= "", "Neo-tree mapping must remain")
assert(vim.fn.maparg("<Space>bb", "n") ~= "", "alternate buffer mapping must remain")
assert(vim.fn.maparg("<Space>bd", "n") ~= "", "close buffer mapping must remain")
assert(vim.fn.maparg("<Space>bo", "n") ~= "", "close others mapping must remain")
assert(vim.fn.exists(":Cheatsheet") == 2, "Cheatsheet command must remain")

local function count_buttons(layout)
  local count = 0
  for _, element in ipairs(layout) do
    if element.type == "button" then
      count = count + 1
    end
    if type(element.val) == "table" then
      count = count + count_buttons(element.val)
    end
  end
  return count
end

assert_equal(count_buttons(alpha.config.layout), 6, "dashboard must expose six actions")
assert(vim.fn.has("nvim-0.12") == 1, "test requires Neovim 0.12")
print("QUIET_GLASS_SPEC_OK")
