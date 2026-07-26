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

local telescope_defaults = dofile("lua/plugins/telescope.lua")[1].opts().defaults
assert_equal(telescope_defaults.selection_caret, "  ", "Telescope selection prefix must reserve two columns")
assert_equal(telescope_defaults.entry_prefix, "  ", "Telescope unselected prefix must reserve two columns")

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
local function find_artwork(layout)
  for _, element in ipairs(layout) do
    if element.type == "text" and type(element.val) == "table" and #element.val >= 18 then
      return element
    end
    if type(element.val) == "table" then
      local artwork = find_artwork(element.val)
      if artwork then
        return artwork
      end
    end
  end
end

local artwork = find_artwork(alpha.config.layout)
assert(artwork, "dashboard must contain an artwork text group")
assert(#artwork.val >= 18 and #artwork.val <= 22, "dashboard artwork must contain 18–22 lines")
for _, line in ipairs(artwork.val) do
  assert(
    vim.fn.strdisplaywidth(line) <= 68,
    string.format("dashboard artwork must not exceed 68 display columns: %s", line)
  )
end


assert_equal(count_buttons(alpha.config.layout), 6, "dashboard must expose six actions")
local test_file = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p")
local config_root = test_file:gsub("/tests/quiet_glass_spec.lua$", "")
assert(
  not vim.uv.fs_stat(config_root .. "/assets/dashboard.png"),
  "dashboard PNG must be removed"
)
local plugin_files = vim.fn.glob(config_root .. "/lua/plugins/**/*.lua", false, true)
for _, plugin_file in ipairs(plugin_files) do
  local plugin_spec = table.concat(vim.fn.readfile(plugin_file), "\n")
  assert(not plugin_spec:find("3rd/image.nvim", 1, true), "3rd/image.nvim plugin declaration must be removed")
end
local lazy_lock = vim.json.decode(table.concat(vim.fn.readfile(config_root .. "/lazy-lock.json"), "\n"))
assert(lazy_lock["image.nvim"] == nil, "image.nvim must be removed")
assert(vim.fn.hlexists("AlphaArtOuter") == 1, "outer artwork highlight must exist")
assert(vim.fn.hlexists("AlphaArtCore") == 1, "core artwork highlight must exist")
assert(vim.fn.hlexists("AlphaArtRing") == 1, "ring artwork highlight must exist")

local empty_stdin = vim.fn.tempname()
vim.fn.writefile({}, empty_stdin)
local redirected_stdin_output = vim.fn.system(table.concat({
  vim.fn.shellescape(vim.v.progpath),
  "--headless",
  vim.fn.shellescape("+lua require('alpha'); assert(vim.bo.filetype ~= 'alpha'); print('REDIRECTED_STDIN_OK')"),
  "+qa",
  "<",
  vim.fn.shellescape(empty_stdin),
}, " ") .. " 2>&1")
vim.fn.delete(empty_stdin)
assert(
  redirected_stdin_output:find("REDIRECTED_STDIN_OK", 1, true),
  "empty regular-file stdin must not open Alpha: " .. redirected_stdin_output
)
assert(vim.fn.has("nvim-0.12") == 1, "test requires Neovim 0.12")
print("QUIET_GLASS_SPEC_OK")
