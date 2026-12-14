return {
  "anurag3301/nvim-platformio.lua",
  lazy = false,
  cond = vim.fn.executable("pio") == 1,
  dependencies = {
    "akinsho/toggleterm.nvim",
    "nvim-lua/plenary.nvim",
    "folke/which-key.nvim",
    "folke/snacks.nvim",
  },
  config = function()
    require("platformio").setup({
      lsp = "clangd",
      clangd_source = "compiledb",
      picker_backend = "snacks",
      menu_key = "<leader>\\",
    })
  end,
}
