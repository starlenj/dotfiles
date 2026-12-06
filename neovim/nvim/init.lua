-- Neovim 0.12+: plain lazy.nvim, no LazyVim distribution.
if vim.fn.has("nvim-0.12") == 0 then
	error("Bu config Neovim 0.12 veya daha yenisini gerektirir.")
end
vim.g.mapleader = " "
vim.g.maplocalleader = " "
require("config.options")
require("config.keymaps")
require("config.autocmds")
-- Dedicated Go tools; no shell PATH changes required.
vim.env.PATH = vim.fn.stdpath("data") .. "/go/bin:" .. vim.env.PATH
require("config.lazy")

require("config.codex").setup()

require("config.helper").setup()

require("config.gitui").setup()
