local wrap = vim.fn.expand("~/.local/bin/ros-lsp")
local in_ros = vim.env.ROS_DISTRO ~= nil
local has_wrap = vim.fn.executable(wrap) == 1

local function is_avr_project()
  local cc_path = vim.fs.root(0, { "compile_commands.json" })
  if not cc_path then
    return false
  end
  local ok, lines = pcall(vim.fn.readfile, cc_path .. "/compile_commands.json", "", 30)
  if not ok then
    return false
  end
  return table.concat(lines, "\n"):match("avr%-gcc") ~= nil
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
  if (not in_ros) and has_wrap and (not is_avr_project()) then
    return vim.list_extend({ wrap }, base)
  end
  table.insert(base, "--query-driver=/usr/bin/avr-gcc")
  return base
end
