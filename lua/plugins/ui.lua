return {
	{
		"nvim-lualine/lualine.nvim",
		event = "VeryLazy",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		opts = {
			options = {
				theme = "auto",
				icons_enabled = true,
				globalstatus = true,
				component_separators = "|",
				section_separators = "",
			},
			sections = {
				lualine_c = { { "filename", path = 1 } },
				lualine_x = { "diagnostics", "encoding", "filetype" },
			},
		},
	},
	{ "windwp/nvim-autopairs", event = "InsertEnter", opts = {} },
}
