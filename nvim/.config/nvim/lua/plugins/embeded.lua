return {
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      table.insert(
        opts.servers.clangd.cmd,
        "--query-driver=/usr/bin/arm-none-eabi-*,/usr/bin/avr-*,/home/*/.platformio/packages/*/bin/*"
      )
    end,
  },
}
