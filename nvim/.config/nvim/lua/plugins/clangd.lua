local args = {
  "--background-index",
  "--clang-tidy",
  "--header-insertion=iwyu",
  "--completion-style=detailed",
  "--function-arg-placeholders",
  "--fallback-style=llvm",
  "--query-driver=/usr/bin/avr-*,/usr/bin/arm-none-eabi-*," .. vim.env.HOME .. "/.platformio/packages/*/bin/*",
}

local function start(dispatchers, config)
  local bin = "clangd"
  local esp = vim.fn.expand("~/.local/share/esp-clangd/bin/clangd")
  local root = config.root_dir or vim.fn.getcwd()
  local ini = root .. "/platformio.ini"

  if
    vim.fn.executable(esp) == 1
    and vim.fn.filereadable(ini) == 1
    and table.concat(vim.fn.readfile(ini), "\n"):find("espressif")
  then
    bin = esp
  end

  return vim.lsp.rpc.start(vim.list_extend({ bin }, args), dispatchers, { cwd = root })
end

return {
  "neovim/nvim-lspconfig",
  opts = { servers = { clangd = { cmd = start } } },
}
