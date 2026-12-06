local group = vim.api.nvim_create_augroup("PersonalConfig", { clear = true })

vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  callback = function() vim.hl.on_yank() end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = group, pattern = { "cs", "c", "cpp", "java", "rust", "dart" },
  callback = function() vim.bo.shiftwidth = 4; vim.bo.tabstop = 4 end,
})

vim.api.nvim_create_autocmd("BufReadPost", {
  group = group,
  callback = function(event)
    local mark = vim.api.nvim_buf_get_mark(event.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(event.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Terminal pencerelerinin buffer listesine girip dosya geçişlerini engellemesini önle
vim.api.nvim_create_autocmd("TermOpen", {
  group = group,
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
  end,
})
