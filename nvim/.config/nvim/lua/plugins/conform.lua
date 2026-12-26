return {
  "stevearc/conform.nvim",
  opts = function(_, opts)
    opts.formatters = opts.formatters or {}
    opts.formatters_by_ft = opts.formatters_by_ft or {}

    opts.formatters_by_ft.tex = { "tex-fmt" }

    opts.formatters.ament_uncrustify = {
      command = "ament_uncrustify",
      args = { "--reformat", "$FILENAME" },
      stdin = false,
      exit_codes = { 0, 1 },
    }

    for _, ft in ipairs({ "c", "cpp" }) do
      local previous = opts.formatters_by_ft[ft]
      opts.formatters_by_ft[ft] = function(bufnr)
        if vim.fs.root(bufnr, "package.xml") and vim.fn.executable("ament_uncrustify") == 1 then
          return { "ament_uncrustify" }
        end
        if type(previous) == "function" then
          return previous(bufnr)
        end
        return previous or {}
      end
    end
  end,
}
