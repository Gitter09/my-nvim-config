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
    if element.type == "text" and type(element.val) == "table" and #element.val >= 1 then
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

-- Blank canvas cells may be ASCII whitespace or Unicode Braille blank (U+2800).
-- Both are visually empty when calculating the retained subject bounds.
local function visual_blank(character)
  return character == "⠀" or character:match("^%s$") ~= nil
end

local function visual_bounds(rows)
  local min_row, min_col, max_row, max_col
  for row, line in ipairs(rows) do
    for col, character in ipairs(vim.fn.split(line, [[\zs]])) do
      if not visual_blank(character) then
        min_row = math.min(min_row or row, row)
        max_row = math.max(max_row or row, row)
        min_col = math.min(min_col or col, col)
        max_col = math.max(max_col or col, col)
      end
    end
  end
  return min_row, min_col, max_row, max_col
end

-- The supplied 81x260 Braille canvas has a 23x171 maximum-density component
-- window at source rows 36–58 and columns 79–249 (one-based). It preserves
-- the black-hole core and contiguous accretion detail without a visual blank
-- border while fitting the complete dashboard layout in a 40-row pane.
assert_equal(#artwork.val, 23, "dashboard artwork must preserve the later dense subject height")
assert_equal(
  vim.fn.sha256(table.concat(artwork.val, "\n")),
  "22443f9894e541becd8305eadd536ea2482e99f78f748a77ed1fe788ae9faf09",
  "dashboard artwork must exactly preserve the later dense subject"
)
local min_row, min_col, max_row, max_col = visual_bounds(artwork.val)
assert(
  vim.deep_equal({ min_row, min_col, max_row, max_col }, { 1, 1, 23, 171 }),
  "dashboard artwork must not retain U+2800-only margins"
)
for _, line in ipairs(artwork.val) do
  assert(vim.fn.strdisplaywidth(line) <= 171, "dashboard artwork must fit a 171-column pane")
end
assert(
  #artwork.val + count_buttons(alpha.config.layout) + 1 <= 40,
  "dashboard artwork, six actions, and footer must fit a 40-row pane"
)

local expected_bands = {
  AlphaArtOuter = false,
  AlphaArtCore = false,
  AlphaArtRing = false,
}
for _, row_highlights in ipairs(artwork.opts.hl) do
  for _, span in ipairs(row_highlights) do
    if expected_bands[span[1]] ~= nil then
      expected_bands[span[1]] = true
    end
  end
end
for group, present in pairs(expected_bands) do
  assert(present, "dashboard artwork must retain the " .. group .. " color band")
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
