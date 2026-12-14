if not vim.env.ROS_DISTRO then
  return {}
end

local function ws_root()
  local pkg = vim.fs.root(0, { "package.xml" })
  if pkg then
    local parent = vim.fs.dirname(pkg)
    return vim.fs.root(parent, { "src", "build", "install", "log" }) or vim.fn.getcwd()
  end
  return vim.fn.getcwd()
end

local function current_pkg()
  local dir = vim.fs.root(0, { "package.xml" })
  if not dir then
    return nil
  end
  local xml = table.concat(vim.fn.readfile(dir .. "/package.xml"), "\n")
  return xml:match("<name>%s*([%w_%-]+)%s*</name>")
end

local merge_cmd =
  ' && sh -c \'set -- build/*/compile_commands.json; [ -e "$1" ] && jq -s "add" "$@" > compile_commands.json || true\''

local function run_colcon(name, cmd)
  local overseer = require("overseer")
  local task = overseer.new_task({
    name = name,
    cmd = cmd,
    cwd = ws_root(),
    components = { "default" },
  })
  task:subscribe("on_complete", function(_, status)
    if status == "SUCCESS" then
      vim.schedule(function()
        vim.cmd(vim.fn.exists(":LspRestart") == 2 and "LspRestart clangd" or "lsp restart clangd")
      end)
    end
  end)
  task:start()
  overseer.open({ enter = false, direction = "bottom" })
end

return {
  {
    "ErickKramer/nvim-ros2",
    event = "VeryLazy",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
    },
    opts = {
      picker = "snacks",
      autocmds = true,
      treesitter = true,
      tuner = true,
      tuner_match_mode = "smart",
    },
    keys = {
      {
        "<leader>ji",
        function()
          require("nvim-ros2").pickers.interfaces()
        end,
        desc = "[ROS 2]: List interfaces",
      },
      {
        "<leader>jn",
        function()
          require("nvim-ros2").pickers.nodes()
        end,
        desc = "[ROS 2]: List nodes",
      },
      {
        "<leader>ja",
        function()
          require("nvim-ros2").pickers.actions()
        end,
        desc = "[ROS 2]: List actions",
      },
      {
        "<leader>jt",
        function()
          require("nvim-ros2").pickers.topics_info()
        end,
        desc = "[ROS 2]: List topics with info",
      },
      {
        "<leader>je",
        function()
          require("nvim-ros2").pickers.topics_echo()
        end,
        desc = "[ROS 2]: List topics with echo",
      },
      {
        "<leader>js",
        function()
          require("nvim-ros2").pickers.services()
        end,
        desc = "[ROS 2]: List services",
      },

      {
        "<leader>fp",
        function()
          require("nvim-ros2").pickers.packages()
        end,
        desc = "[F]ind ROS2 [P]ackage",
      },
      {
        "<leader>Pf",
        function()
          require("nvim-ros2").pickers.find_files_package()
        end,
        desc = "Find in Package",
      },
      {
        "<leader>Pg",
        function()
          require("nvim-ros2").pickers.grep_package()
        end,
        desc = "Grep in Package",
      },
      {
        "<leader>Pc",
        function()
          require("nvim-ros2").pickers.edit_cmake()
        end,
        desc = "Edit CMakeLists.txt",
      },
      {
        "<leader>Pp",
        function()
          require("nvim-ros2").pickers.edit_package_xml()
        end,
        desc = "Edit package.xml",
      },
      {
        "<leader>Pm",
        function()
          require("nvim-ros2").pickers.sniper("msg")
        end,
        desc = "Sniper: msg/",
      },
      {
        "<leader>Ps",
        function()
          require("nvim-ros2").pickers.sniper("srv")
        end,
        desc = "Sniper: srv/",
      },
      {
        "<leader>Pa",
        function()
          require("nvim-ros2").pickers.sniper("action")
        end,
        desc = "Sniper: action/",
      },
      {
        "<leader>Pi",
        function()
          require("nvim-ros2").pickers.sniper("include")
        end,
        desc = "Sniper: include/",
      },

      { "<leader>tut", "<cmd>RosTune<cr>", desc = "Tuner: Start" },
      { "<leader>tua", "<cmd>RosTune attach<cr>", desc = "Tuner: Attach Node" },
      { "<leader>tur", "<cmd>RosTune resync<cr>", desc = "Tuner: Resync" },
      { "<leader>tup", "<cmd>RosTune resync --pull<cr>", desc = "Tuner: Pull Missing Params" },
    },
  },
  {
    "stevearc/overseer.nvim",
    keys = {
      {
        "<leader>Rb",
        function()
          run_colcon(
            "Colcon Build (All)",
            "colcon build --symlink-install --cmake-args -DCMAKE_EXPORT_COMPILE_COMMANDS=ON" .. merge_cmd
          )
        end,
        desc = "ROS2: Colcon Build All",
      },
      {
        "<leader>Rp",
        function()
          local pkg = current_pkg() or vim.fn.input("Package: ")
          if pkg == "" then
            return
          end
          run_colcon(
            "Colcon Build: " .. pkg,
            "colcon build --symlink-install --packages-up-to "
              .. vim.fn.shellescape(pkg)
              .. " --cmake-args -DCMAKE_EXPORT_COMPILE_COMMANDS=ON"
              .. merge_cmd
          )
        end,
        desc = "ROS2: Colcon Build Package",
      },
      {
        "<leader>Rt",
        function()
          local pkg = current_pkg() or vim.fn.input("Package: ")
          if pkg == "" then
            return
          end
          run_colcon(
            "Colcon Test: " .. pkg,
            "colcon test --packages-select " .. vim.fn.shellescape(pkg) .. " && colcon test-result --verbose"
          )
        end,
        desc = "ROS2: Colcon Test Package",
      },
    },
  },
  {
    "folke/which-key.nvim",
    opts = {
      spec = {
        { "<leader>R", group = "ROS2" },
        { "<leader>j", group = "ROS List" },
        { "<leader>P", group = "ROS Package" },
        { "<leader>tu", group = "ROS Tuner" },
      },
    },
  },
}
