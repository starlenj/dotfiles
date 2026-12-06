return {
  "stevearc/conform.nvim", cmd = { "ConformInfo", "Format", "FormatOnSave" },
  event = "BufWritePre",
  dependencies = { "mason-org/mason.nvim" },
  keys = { { "<leader>cf", function() require("conform").format({ async = true, lsp_format = "fallback" }) end,
    mode = { "n", "v" }, desc = "Format" } },
  opts = {
    formatters_by_ft = {
      go = { "goimports", "gofumpt" },
      cs = { "csharpier" }, c = { "clang_format" }, cpp = { "clang_format" },
      rust = { "rustfmt" }, java = { "google-java-format" }, dart = { "dart_format" },
      javascript = { "prettier" }, javascriptreact = { "prettier" },
      typescript = { "prettier" }, typescriptreact = { "prettier" },
      json = { "prettier" }, jsonc = { "prettier" }, html = { "prettier" }, css = { "prettier" },
      scss = { "prettier" }, less = { "prettier" },
      sql = { "sql_formatter" }, pgsql = { "sql_formatter" },
      yaml = { "prettier" }, markdown = { "prettier" }, lua = { "stylua" },
    },
    formatters = {
      sql_formatter = {
        prepend_args = { "--language", "postgresql" },
      },
    },
    format_on_save = function(buf)
      if not vim.g.autoformat or vim.api.nvim_buf_line_count(buf) > 20000 then return end
      return { timeout_ms = 5000, lsp_format = "fallback" }
    end,
  },
  config = function(_, opts)
    require("conform").setup(opts)
    vim.api.nvim_create_user_command("Format", function()
      require("conform").format({ async = true, lsp_format = "fallback" })
    end, {})
    vim.api.nvim_create_user_command("FormatOnSave", function()
      vim.g.autoformat = not vim.g.autoformat
      vim.notify("Kaydederken format: " .. tostring(vim.g.autoformat))
    end, {})
  end,
}
