local o = vim.opt
o.number = true
o.relativenumber = true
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
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = "󰅚 ",
			[vim.diagnostic.severity.WARN] = "󰀪 ",
			[vim.diagnostic.severity.INFO] = "󰋽 ",
			[vim.diagnostic.severity.HINT] = "󰌵 ",
		},
	},
	virtual_text = { spacing = 2, source = "if_many" },
	severity_sort = true,
	update_in_insert = false,
	float = { border = "rounded", source = true },
})

-- Tüm eklentiler ve UI yüklendikten sonra göreceli numaraları zorla aktif et
vim.api.nvim_create_autocmd({ "UIEnter", "BufReadPost", "BufNewFile" }, {
	callback = function()
		vim.opt.number = true
		vim.opt.relativenumber = true
	end,
})
