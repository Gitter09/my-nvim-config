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

assert_equal(count_buttons(alpha.config.layout), 6, "dashboard must expose six actions")
assert_equal(
  alpha.config.layout[2].val,
  1,
  "dashboard must leave image height to image.nvim virtual padding"
)
local dashboard_image_ok, dashboard_image = pcall(require, "config.dashboard_image")
assert(dashboard_image_ok, "dashboard image lifecycle module must load")
assert(
  vim.fn.filereadable(vim.fn.stdpath("config") .. "/assets/dashboard.png") == 1,
  "dashboard image asset must be bundled with the configuration"
)
local image_plugin = dofile("lua/plugins/dashboard-image.lua")[1]
assert(image_plugin[1] == "3rd/image.nvim", "image.nvim must be declared")
assert(image_plugin.opts.backend == "kitty", "image.nvim must use the Kitty backend")
assert(image_plugin.opts.processor == "magick_cli", "image.nvim must use the ImageMagick CLI processor")
assert(
  vim.uv.fs_stat(vim.fn.stdpath("data") .. "/lazy/image.nvim"),
  "image.nvim must be installed"
)
assert(type(dashboard_image.setup) == "function", "dashboard image lifecycle must expose setup")
local alpha_setup_ok, alpha_setup_result = pcall(dashboard_image.setup, 0)
assert(alpha_setup_ok and alpha_setup_result == true, "Alpha dashboard must register image lifecycle")
local alpha_render_ok, alpha_render_result = pcall(dashboard_image.render, 0)
assert(
  alpha_render_ok and alpha_render_result == false,
  "headless dashboard rendering must skip terminal graphics without failing startup"
)

local non_dashboard_buffer = vim.api.nvim_create_buf(false, true)
vim.bo[non_dashboard_buffer].filetype = "lua"
local render_ok, render_result = pcall(dashboard_image.render, non_dashboard_buffer)
assert(render_ok and render_result == false, "non-Alpha buffers must not request a dashboard image")
dashboard_image.clear(non_dashboard_buffer)
vim.api.nvim_buf_delete(non_dashboard_buffer, { force = true })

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
