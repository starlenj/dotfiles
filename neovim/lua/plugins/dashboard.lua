return {
	"nvimdev/dashboard-nvim",
	event = "VimEnter",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	opts = function()
		local header = {
			"",
			"   ███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗",
			"   ████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║",
			"   ██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║",
			"   ██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║ ╚██╔╝██║",
			"   ██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║  ╚═╝ ██║",
			"   ╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝",
			"",
		}

		return {
			theme = "doom",
			hide = {
				statusline = false,
				tabline = true,
				winbar = true,
			},
			config = {
				header = header,
				center = {
					{
						action = function()
							require("config.search").files()
						end,
						desc = " Dosya Bul                ",
						icon = "󰈞 ",
						key = "f",
					},
					{
						action = function()
							require("config.search").grep()
						end,
						desc = " Projede Ara (Grep)       ",
						icon = "󰊄 ",
						key = "/",
					},
					{
						action = "Telescope oldfiles",
						desc = " Son Dosyalar             ",
						icon = "󰋚 ",
						key = "r",
					},
					{
						action = "Oil",
						desc = " Dosya Gezgini (Oil)      ",
						icon = "󰏇 ",
						key = "e",
					},
					{
						action = "ene | startinsert",
						desc = " Yeni Dosya               ",
						icon = "󰈔 ",
						key = "n",
					},
					{
						action = "Lazygit",
						desc = " Git (Lazygit)            ",
						icon = "󰊢 ",
						key = "g",
					},
					{
						action = "Lazydocker",
						desc = " Docker (Lazydocker)      ",
						icon = "󰡨 ",
						key = "d",
					},
					{
						action = "Lazy",
						desc = " Eklentiler (Lazy)        ",
						icon = "󰒲 ",
						key = "l",
					},
					{
						action = "qa",
						desc = " Çıkış                    ",
						icon = "󰅚 ",
						key = "q",
					},
				},
				footer = function()
					local stats = require("lazy").stats()
					local ms = (math.floor(stats.startuptime * 100 + 0.5) / 100)
					return {
						"",
						"⚡ Neovim yüklendi: " .. stats.loaded .. "/" .. stats.count .. " eklenti (" .. ms .. "ms)",
					}
				end,
			},
		}
	end,
}
