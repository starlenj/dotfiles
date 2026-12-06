return {
	"lewis6991/gitsigns.nvim",
	event = { "BufReadPre", "BufNewFile" },
	opts = {
		on_attach = function(buf)
			local gs = require("gitsigns")
			local function map(key, fn, desc)
				vim.keymap.set("n", key, fn, { buffer = buf, desc = desc })
			end
			map("]h", function()
				gs.nav_hunk("next")
			end, "Sonraki değişiklik")
			map("[h", function()
				gs.nav_hunk("prev")
			end, "Önceki değişiklik")
			map("<leader>gp", gs.preview_hunk, "Değişikliği göster")
			map("<leader>gs", gs.stage_hunk, "Hunk stage")
			map("<leader>gr", gs.reset_hunk, "Hunk geri al")
			map("<leader>gb", gs.blame_line, "Satır blame")
		end,
	},
}
