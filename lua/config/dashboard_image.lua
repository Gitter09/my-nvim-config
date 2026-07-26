local M = {}

local images = {}
local image_width = 30
local image_height = 15

function M.asset_path()
  return vim.fn.stdpath("config") .. "/assets/dashboard.png"
end

local function is_alpha_buffer(bufnr)
  return vim.api.nvim_buf_is_valid(bufnr) and vim.bo[bufnr].filetype == "alpha"
end

function M.clear(bufnr)
  if bufnr then
    local image = images[bufnr]
    if image then
      pcall(image.clear, image)
      images[bufnr] = nil
    end
  else
    for buffer, image in pairs(images) do
      pcall(image.clear, image)
      images[buffer] = nil
    end
  end

  vim.g.dashboard_image_rendered = false
  vim.g.dashboard_image_path = nil
end

function M.render(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  if #vim.api.nvim_list_uis() == 0 or not is_alpha_buffer(bufnr) or vim.api.nvim_get_current_buf() ~= bufnr then
    return false
  end

  M.clear(bufnr)

  local image_ok, image_api = pcall(require, "image")
  if not image_ok or not vim.uv.fs_stat(M.asset_path()) then
    return false
  end

  local rendered, image = pcall(function()
    local instance = image_api.from_file(M.asset_path(), {
      buffer = bufnr,
      window = vim.api.nvim_get_current_win(),
      with_virtual_padding = true,
      x = math.max(math.floor((vim.o.columns - image_width) / 2), 0),
      y = 2,
      width = image_width,
      height = image_height,
    })
    instance:render()
    return instance
  end)
  if not rendered then
    return false
  end

  images[bufnr] = image
  vim.g.dashboard_image_rendered = true
  vim.g.dashboard_image_path = M.asset_path()
  return true
end

function M.setup(bufnr)
  if not is_alpha_buffer(bufnr) then
    return false
  end

  local group = vim.api.nvim_create_augroup("dashboard_image_" .. bufnr, { clear = true })
  vim.api.nvim_create_autocmd("BufEnter", {
    buffer = bufnr,
    group = group,
    callback = function()
      vim.schedule(function()
        M.render(bufnr)
      end)
    end,
  })
  vim.api.nvim_create_autocmd({ "BufLeave", "BufWipeout" }, {
    buffer = bufnr,
    group = group,
    callback = function()
      M.clear(bufnr)
    end,
  })

  vim.schedule(function()
    M.render(bufnr)
  end)
  return true
end

return M
