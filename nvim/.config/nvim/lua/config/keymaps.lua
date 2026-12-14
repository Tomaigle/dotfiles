-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
vim.keymap.set("n", "gl", vim.diagnostic.open_float, { desc = "Show full diagnostic" })

vim.keymap.set("n", "<leader>fx", function()
  local root = vim.fn.expand("~") .. "/.platformio/packages/framework-*"
  local dirs = vim.fn.glob(root .. "/libraries/*/examples", true, true)
  vim.list_extend(dirs, vim.fn.glob(root .. "/examples", true, true))
  if #dirs == 0 then
    return vim.notify("No PlatformIO examples found")
  end
  Snacks.picker.files({ dirs = dirs, ft = { "ino", "c", "cpp" } })
end, { desc = "PlatformIO examples" })
