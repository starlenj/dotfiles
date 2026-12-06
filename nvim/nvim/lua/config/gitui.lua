local M = {}
function M.open()
  local executable = vim.fn.exepath('lazygit')
  if executable == '' then executable = vim.fn.expand('~/.local/bin/lazygit') end
  if vim.fn.executable(executable) ~= 1 then
    vim.notify('Lazygit bulunamadı.', vim.log.levels.ERROR); return
  end
  local dir = vim.fn.getcwd()
  if vim.bo.filetype == 'oil' then
    dir = require('oil').get_current_dir() or dir
  elseif vim.bo.buftype == '' and vim.api.nvim_buf_get_name(0) ~= '' then
    dir = vim.fs.dirname(vim.api.nvim_buf_get_name(0))
  end
  local result = vim.system({ 'git', '-C', dir, 'rev-parse', '--show-toplevel' }, { text = true }):wait()
  if result.code ~= 0 then
    vim.notify('Bu klasör bir Git deposunda değil.', vim.log.levels.WARN); return
  end
  local root = vim.trim(result.stdout)
  local buf = vim.api.nvim_create_buf(false, true)
  local width, height = math.max(1, math.floor(vim.o.columns * 0.94)), math.max(1, vim.o.lines - 5)
  local win = vim.api.nvim_open_win(buf, true, {
    relative = 'editor', width = width, height = height,
    row = 1, col = math.max(0, math.floor((vim.o.columns - width) / 2)),
    border = 'rounded', title = ' Git · ' .. vim.fs.basename(root) .. ' ', title_pos = 'center',
  })
  vim.bo[buf].bufhidden = 'wipe'
  local job = vim.fn.jobstart({ executable }, {
    cwd = root, term = true,
    on_exit = function(_, code)
      vim.schedule(function()
        if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
        vim.cmd('checktime')
        if code ~= 0 then vim.notify('Lazygit çıkış kodu: ' .. code, vim.log.levels.WARN) end
      end)
    end,
  })
  if job <= 0 then
    vim.api.nvim_win_close(win, true)
    vim.notify('Lazygit başlatılamadı.', vim.log.levels.ERROR); return
  end
  -- Keep terminal navigation keys inside Lazygit, overriding editor window mappings.
  for _, key in ipairs({ '<C-h>', '<C-j>', '<C-k>', '<C-l>' }) do
    vim.keymap.set('t', key, key, { buffer = buf, nowait = true })
  end
  vim.keymap.set('n', 'q', function() vim.api.nvim_win_close(win, true) end, { buffer = buf })
  vim.cmd('startinsert')
end
function M.setup()
  vim.keymap.set('n', '<leader>gg', M.open, { desc = 'Git paneli (Lazygit)' })
  vim.api.nvim_create_user_command('Lazygit', M.open, {})
end
return M
