local o = vim.opt
o.number = true
o.relativenumber = false
o.termguicolors = true
o.signcolumn = "yes"
o.cursorline = true
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.smartindent = true
o.ignorecase = true
o.smartcase = true
o.splitright = true
o.splitbelow = true
o.wrap = false
o.scrolloff = 6
o.updatetime = 250
o.timeoutlen = 400
o.undofile = true
o.clipboard = "unnamedplus"
o.completeopt = "menu,menuone,noselect"
o.laststatus = 3
o.confirm = true
o.mouse = "a"
o.foldlevel = 99
vim.g.autoformat = true -- Kaydederken format; :FormatOnSave ile aç/kapat.
vim.diagnostic.config({
  virtual_text = { spacing = 2, source = "if_many" },
  severity_sort = true,
  update_in_insert = false,
  float = { border = "rounded", source = true },
})
