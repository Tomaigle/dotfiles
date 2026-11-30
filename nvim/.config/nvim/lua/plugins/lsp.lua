local wrap = vim.fn.expand("~/.local/bin/ros-lsp")
local in_ros = vim.env.ROS_DISTRO ~= nil
local has_wrap = vim.fn.executable(wrap) == 1
local in_container = vim.env.CONTAINER_ID ~= nil or vim.uv.fs_stat("/run/.containerenv") ~= nil

local function has_avr_compiler(cc_file)
  local f = io.open(cc_file, "r")
  if not f then
    return false
  end
  local found = false
  for line in f:lines() do
    if line:match("avr%-gcc") then
      found = true
      break
    end
  end
  f:close()
  return found
end

local function is_avr_project()
  local cc_root = vim.fs.root(0, { "compile_commands.json" })
  if cc_root and has_avr_compiler(cc_root .. "/compile_commands.json") then
    return true
  end

  local found = vim.fs.find("compile_commands.json", {
    path = vim.uv.cwd(),
    upward = true,
    stop = vim.env.HOME,
    limit = 5,
  })
  for _, path in ipairs(found) do
    if has_avr_compiler(path) then
      return true
    end
  end

  return false
end

local function clangd_cmd()
  local base = {
    "clangd",
    "--background-index",
    "--clang-tidy",
    "--header-insertion=iwyu",
    "--completion-style=detailed",
    "--function-arg-placeholders",
    "--fallback-style=llvm",
  }

  local avr = is_avr_project()
  if avr then
    table.insert(base, "--query-driver=/usr/bin/avr-gcc")
  end

  if (not in_ros) and not in_container and has_wrap and not avr then
    return vim.list_extend({ wrap }, base)
  end

  return base
end

return {
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      opts.servers = opts.servers or {}
      opts.servers.clangd = vim.tbl_deep_extend("force", opts.servers.clangd or {}, {
        cmd = clangd_cmd(),
      })
    end,
  },
}
