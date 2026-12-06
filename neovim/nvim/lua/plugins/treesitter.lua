return {
  "nvim-treesitter/nvim-treesitter", branch = "main", lazy = false, build = ":TSUpdate",
  config = function()
    local parsers = { "go", "gomod", "gowork", "gosum", "c", "cpp", "c_sharp", "rust", "java", "javascript", "typescript", "tsx",
      "dart", "lua", "vim", "vimdoc", "query", "json", "html", "css", "bash", "yaml", "markdown", "markdown_inline" }
    require("nvim-treesitter").setup({})
    -- Install only on demand; no network work on every startup.
    vim.api.nvim_create_user_command("TSInstallAll", function()
      require("nvim-treesitter").install(parsers)
    end, { desc = "Config için parserları kur" })
    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("PersonalTreesitter", { clear = true }),
      callback = function(event)
        if vim.api.nvim_buf_line_count(event.buf) > 20000 then return end
        local size = vim.uv.fs_stat(vim.api.nvim_buf_get_name(event.buf))
        if size and size.size > 1024 * 1024 then return end
        pcall(vim.treesitter.start, event.buf)
      end,
    })
  end,
}
