local M = {}
M.choices = {
  "catppuccin-mocha", "catppuccin-latte", "tokyonight-night", "tokyonight-storm",
  "kanagawa-wave", "kanagawa-dragon", "rose-pine", "rose-pine-moon", "gruvbox",
}
local function apply(name)
  local ok, err = pcall(vim.cmd.colorscheme, name)
  if not ok then vim.notify(tostring(err), vim.log.levels.WARN) end
  return ok
end
local function path() return vim.fn.stdpath("state") .. "/personal-theme.txt" end
function M.select(name)
  if not vim.tbl_contains(M.choices, name) then
    vim.notify("Bilinmeyen tema: " .. name, vim.log.levels.WARN)
    return
  end
  if apply(name) then
    M.current = name
    vim.fn.mkdir(vim.fn.stdpath("state"), "p")
    local ok, err = pcall(vim.fn.writefile, { name }, path())
    if not ok then vim.notify("Tema kaydedilemedi: " .. tostring(err), vim.log.levels.ERROR) end
  end
end
function M.picker()
  local original = M.current or "catppuccin-mocha"
  local pickers, finders = require("telescope.pickers"), require("telescope.finders")
  local actions, state = require("telescope.actions"), require("telescope.actions.state")
  local confirmed = false
  pickers.new({}, {
    prompt_title = "Tema — oklarla preview, Enter kaydet, Esc iptal",
    finder = finders.new_table({ results = M.choices }),
    sorter = require("telescope.config").values.generic_sorter({}),
    previewer = false,
    attach_mappings = function(buf, map)
      vim.api.nvim_create_autocmd("BufWipeout", { buffer = buf, once = true,
        callback = function()
          if not confirmed then vim.schedule(function() apply(original) end) end
        end })
      local function preview()
        local entry = state.get_selected_entry()
        if entry then apply(entry.value) end
      end
      for _, mode in ipairs({ "i", "n" }) do
        for _, key in ipairs({ "<Down>", "<C-n>" }) do
          map(mode, key, function() actions.move_selection_next(buf); preview() end)
        end
        for _, key in ipairs({ "<Up>", "<C-p>" }) do
          map(mode, key, function() actions.move_selection_previous(buf); preview() end)
        end
      end
      map("n", "j", function() actions.move_selection_next(buf); preview() end)
      map("n", "k", function() actions.move_selection_previous(buf); preview() end)
      actions.select_default:replace(function()
        local entry = state.get_selected_entry()
        if not entry then return end
        confirmed = true
        actions.close(buf)
        M.select(entry.value)
      end)
      vim.schedule(preview)
      return true
    end,
  }):find()
end
function M.setup()
  local name = "catppuccin-mocha"
  if vim.fn.filereadable(path()) == 1 then
    local saved = vim.fn.readfile(path())[1]
    if vim.tbl_contains(M.choices, saved) then name = saved end
  end
  if apply(name) then M.current = name
  else apply("catppuccin-mocha"); M.current = "catppuccin-mocha" end
  vim.api.nvim_create_user_command("Theme", function(args)
    if args.args == "" then M.picker() else M.select(args.args) end
  end, { nargs = "?", complete = function() return M.choices end, desc = "Kalıcı tema seçimi" })
end
return M
