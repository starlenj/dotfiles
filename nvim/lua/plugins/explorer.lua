local function create_entry(directory)
	local buf = vim.api.nvim_get_current_buf()
	vim.ui.input({ prompt = directory and "Yeni klasör: " or "Yeni dosya: " }, function(name)
		if not name or name == "" or not vim.api.nvim_buf_is_valid(buf) then
			return
		end
		if name:find("[\r\n]") or name:sub(1, 1) == "/" or name:match("^%s*$") then
			vim.notify("Geçerli bir göreli isim gir.", vim.log.levels.WARN)
			return
		end
		if directory and name:sub(-1) ~= "/" then
			name = name .. "/"
		end
		vim.api.nvim_buf_set_lines(buf, -1, -1, false, { name })
		if vim.api.nvim_get_current_buf() == buf then
			vim.api.nvim_win_set_cursor(0, { vim.api.nvim_buf_line_count(buf), 0 })
		end
		vim.notify("Hazır — Space+w ile işlemleri uygula; u ile geri al.")
	end)
end

return {
	"stevearc/oil.nvim",
	cmd = "Oil",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	opts = {
		default_file_explorer = true,
		columns = { "icon", "size" },
		skip_confirm_for_simple_edits = false,
		prompt_save_on_select_new_entry = true,
		constrain_cursor = "name",
		view_options = { show_hidden = true },
		win_options = {
			number = false,
			relativenumber = false,
			signcolumn = "no",
			cursorline = true,
			wrap = false,
		},
		keymaps = {
			-- Enter veya "l" ile klasöre gir / dosyayı aç
			["<CR>"] = { "actions.select", mode = "n" },
			["l"] = { "actions.select", mode = "n" },
			-- "h", Backspace veya "-" ile bir üst dizine çık
			["h"] = { "actions.parent", mode = "n" },
			["<BS>"] = { "actions.parent", mode = "n" },
			["-"] = { "actions.parent", mode = "n" },
			["a"] = {
				callback = function()
					create_entry(false)
				end,
				desc = "Yeni dosya",
				mode = "n",
			},
			["A"] = {
				callback = function()
					create_entry(true)
				end,
				desc = "Yeni klasör",
				mode = "n",
			},
			["q"] = { "actions.close", mode = "n" },
			["<leader>p"] = { "actions.preview", mode = "n" },
			["<leader>v"] = { "actions.select", opts = { vertical = true }, mode = "n" },
			["<leader>h"] = { "actions.toggle_hidden", mode = "n" },
		},
		float = {
			padding = 2,
			max_width = 100,
			max_height = 28,
			border = "rounded",
			win_options = { winblend = 0 },
			override = function(conf)
				conf.footer = " l aç / gir · h üst dizin · a dosya · A klasör · Space+w uygula "
				conf.footer_pos = "center"
				return conf
			end,
		},
		preview_win = { border = "rounded" },
		confirmation = { border = "rounded" },
	},
}
