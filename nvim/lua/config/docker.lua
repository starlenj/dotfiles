local M = {}

function M.open()
	local executable = vim.fn.exepath("lazydocker")
	if executable == "" then
		executable = "/opt/homebrew/bin/lazydocker"
	end
	if executable == "" or vim.fn.executable(executable) ~= 1 then
		executable = vim.fn.expand("~/.local/bin/lazydocker")
	end
	if vim.fn.executable(executable) ~= 1 then
		vim.notify("Lazydocker bulunamadı. Lütfen 'brew install lazydocker' ile kurun.", vim.log.levels.ERROR)
		return
	end

	local dir = vim.fn.getcwd()
	if vim.bo.filetype == "oil" then
		dir = require("oil").get_current_dir() or dir
	elseif vim.bo.buftype == "" and vim.api.nvim_buf_get_name(0) ~= "" then
		dir = vim.fs.dirname(vim.api.nvim_buf_get_name(0))
	end

	local buf = vim.api.nvim_create_buf(false, true)
	local width = math.max(1, math.floor(vim.o.columns * 0.94))
	local height = math.max(1, vim.o.lines - 5)
	local win = vim.api.nvim_open_win(buf, true, {
		relative = "editor",
		width = width,
		height = height,
		row = 1,
		col = math.max(0, math.floor((vim.o.columns - width) / 2)),
		border = "rounded",
		title = " 󰡨 Docker (Lazydocker) ",
		title_pos = "center",
	})

	vim.bo[buf].bufhidden = "wipe"

	local job = vim.fn.jobstart({ executable }, {
		cwd = dir,
		term = true,
		on_exit = function(_, code)
			vim.schedule(function()
				if vim.api.nvim_win_is_valid(win) then
					vim.api.nvim_win_close(win, true)
				end
				if code ~= 0 and code ~= 130 then
					vim.notify("Lazydocker çıkış kodu: " .. code, vim.log.levels.WARN)
				end
			end)
		end,
	})

	if job <= 0 then
		vim.api.nvim_win_close(win, true)
		vim.notify("Lazydocker başlatılamadı.", vim.log.levels.ERROR)
		return
	end

	-- Lazydocker içerisindeyken pencere gezinti tuşlarının terminal içinde kalmasını sağla
	for _, key in ipairs({ "<C-h>", "<C-j>", "<C-k>", "<C-l>" }) do
		vim.keymap.set("t", key, key, { buffer = buf, nowait = true })
	end

	vim.keymap.set("n", "q", function()
		vim.api.nvim_win_close(win, true)
	end, { buffer = buf })

	vim.cmd("startinsert")
end

function M.setup()
	vim.keymap.set("n", "<leader>ld", M.open, { desc = "Docker paneli (Lazydocker)" })
	vim.keymap.set("n", "<leader>dd", M.open, { desc = "Docker paneli (Lazydocker)" })
	vim.api.nvim_create_user_command("Lazydocker", M.open, {})
end

return M
