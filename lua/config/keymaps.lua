local map = vim.keymap.set

-- Akıllı Buffer Kapatma: Terminale düşmez, en son kullanılan kod dosyasına geçer
local function smart_bdelete(buf)
	buf = buf or vim.api.nvim_get_current_buf()

	if vim.bo[buf].modified then
		local choice = vim.fn.confirm("Değişiklikler kaydedilmedi. Kapatılsın mı?", "&Evet\n&Hayır\n&Kaydet ve Kapat", 2)
		if choice == 1 then
			-- Değişiklikleri yoksayarak kapat
		elseif choice == 3 then
			vim.cmd("write")
		else
			return
		end
	end

	local windows = vim.fn.win_findbuf(buf)
	local named_bufs = {}
	local other_bufs = {}

	for _, b in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
		if b.bufnr ~= buf and vim.api.nvim_buf_is_valid(b.bufnr) then
			local bt = vim.bo[b.bufnr].buftype
			local name = vim.api.nvim_buf_get_name(b.bufnr)
			-- Terminal ve özel buffer'ları hedef listesinden tamamen dışla
			if bt ~= "terminal" and bt ~= "prompt" and bt ~= "quickfix" and not name:match("^term://") then
				if name ~= "" then
					table.insert(named_bufs, b)
				else
					table.insert(other_bufs, b)
				end
			end
		end
	end

	local target_buf = nil
	if #named_bufs > 0 then
		-- En son aktif olarak ziyaret edilen kod dosyasına geç
		table.sort(named_bufs, function(a, b)
			return (a.lastused or 0) > (b.lastused or 0)
		end)
		target_buf = named_bufs[1].bufnr
	elseif #other_bufs > 0 then
		target_buf = other_bufs[1].bufnr
	else
		-- Açık başka dosya yoksa asla terminale gitme; temiz boş bir buffer aç
		target_buf = vim.api.nvim_create_buf(true, false)
	end

	-- Bu buffer'ı gösteren tüm pencereleri hedef buffer'a geçir (düzen bozulmaz)
	for _, win in ipairs(windows) do
		if vim.api.nvim_win_is_valid(win) then
			vim.api.nvim_win_set_buf(win, target_buf)
		end
	end

	-- Eski buffer'ı güvenle sil
	if vim.api.nvim_buf_is_valid(buf) then
		pcall(vim.api.nvim_buf_delete, buf, { force = true })
	end
end

map("n", "<leader>w", "<cmd>write<cr>", { desc = "Kaydet" })
map("n", "<leader>q", "<cmd>quit<cr>", { desc = "Pencereyi kapat" })
map("n", "<Esc>", "<cmd>nohlsearch<cr>")

for key, direction in pairs({ h = "h", j = "j", k = "k", l = "l" }) do
	map("n", "<C-" .. key .. ">", "<C-w>" .. direction, { desc = "Pencere değiştir" })
end

map("n", "<leader>sv", "<cmd>vsplit<cr>", { desc = "Dikey böl" })
map("n", "<leader>sh", "<cmd>split<cr>", { desc = "Yatay böl" })
map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Önceki buffer" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Sonraki buffer" })

-- Space b d: Akıllı buffer kapatma
map("n", "<leader>bd", smart_bdelete, { desc = "Buffer kapat (akıllı)" })

map("n", "<leader>e", "<cmd>Oil --float<cr>", { desc = "Dosya gezgini" })
map("n", "-", "<cmd>Oil --float<cr>", { desc = "Dosyanın klasörünü aç" })
map("n", "<leader>E", "<cmd>Oil<cr>", { desc = "Tam pencere dosya gezgini" })
map("n", "<leader>ut", "<cmd>Theme<cr>", { desc = "Tema seç" })
map("n", "<leader>ud", function()
	vim.diagnostic.enable(not vim.diagnostic.is_enabled())
end, { desc = "Diagnostics aç/kapat" })
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Diagnostic ayrıntısı" })
map("n", "<leader>xx", vim.diagnostic.setqflist, { desc = "Diagnostics listesi" })
map("n", "<leader>tt", "<cmd>botright 12split | terminal<cr>", { desc = "Terminal" })
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Terminal normal mod" })
map("v", "<", "<gv")
map("v", ">", ">gv")
