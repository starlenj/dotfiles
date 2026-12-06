return {
	{
		"mason-org/mason.nvim",
		cmd = { "Mason", "MasonInstall", "MasonUpdate" },
		opts = {
			registries = { "github:mason-org/mason-registry", "github:Crashdummyy/mason-registry" },
		},
	},
	{
		"neovim/nvim-lspconfig",
		event = { "BufReadPre", "BufNewFile" },
		dependencies = { "mason-org/mason.nvim", "saghen/blink.cmp" },
		config = function()
			require("config.lsp").setup()
			-- Keep C# on one server even when another config previously enabled these.
			vim.lsp.enable({ "omnisharp", "csharp_ls" }, false)
			vim.lsp.config("gopls", { settings = { gopls = { gofumpt = true } } })
			vim.lsp.config(
				"clangd",
				{ cmd = { "clangd", "--background-index", "--clang-tidy", "--completion-style=detailed" } }
			)
			vim.lsp.config("rust_analyzer", { settings = { ["rust-analyzer"] = { check = { command = "clippy" } } } })
			vim.lsp.config("lua_ls", {
				settings = {
					Lua = {
						diagnostics = { globals = { "vim" } },
						workspace = { checkThirdParty = false },
						telemetry = { enable = false },
					},
				},
			})
			-- Hash the full root: projects with identical folder names do not share Java caches.
			vim.lsp.config("jdtls", {
				cmd = function(dispatchers, config)
					local root = config.root_dir or vim.fn.getcwd()
					local workspace = vim.fn.stdpath("cache") .. "/jdtls/" .. vim.fn.sha256(root):sub(1, 16)
					vim.fn.mkdir(workspace, "p")
					return vim.lsp.rpc.start({ "jdtls", "-data", workspace }, dispatchers)
				end,
			})
			vim.lsp.enable({
				"gopls",
				"clangd",
				"rust_analyzer",
				"jdtls",
				"dartls",
				"ts_ls",
				"html",
				"cssls",
				"jsonls",
				"lua_ls",
			})
		end,
	},
	{
		"seblyng/roslyn.nvim",
		ft = { "cs", "razor" },
		dependencies = { "neovim/nvim-lspconfig", "mason-org/mason.nvim" },
		config = function()
			local server = require("roslyn.utils").get_roslyn_lsp_path()
			local cmd = { server, "--stdio", "--daemon-mode", "--clientProcessId", tostring(vim.uv.os_getpid()) }
			-- Lower scheduling priority, not a hard CPU cap. Existing daemons retain their priority.
			if vim.fn.has("macunix") == 1 then
				cmd = vim.list_extend({ "/usr/bin/nice", "-n", "10" }, cmd)
			end
			local env = { DOTNET_PROCESSOR_COUNT = "2", ROSLYN_LANGUAGE_SERVER_DAEMON_KEEPALIVE = "900" }
			local dotnet = vim.fn.exepath("dotnet")
			if dotnet ~= "" then
				env.DOTNET_ROOT = vim.fs.dirname(vim.fn.resolve(dotnet))
			end
			vim.lsp.config("roslyn", {
				cmd = cmd,
				cmd_env = env,
				settings = {
					["csharp|background_analysis"] = {
						background_analysis = {
							dotnet_analyzer_diagnostics_scope = "openFiles",
							dotnet_compiler_diagnostics_scope = "openFiles",
						},
					},
					["csharp|code_lens"] = {
						dotnet_enable_references_code_lens = false,
						dotnet_enable_tests_code_lens = false,
					},
					["csharp|completion"] = { dotnet_show_completion_items_from_unimported_namespaces = false },
				},
			})
			vim.api.nvim_create_user_command("CsPause", function()
				vim.lsp.enable("roslyn", false)
				vim.notify("C# analiz bağlantısı durduruldu. :CsResume ile devam et.")
			end, {})
			vim.api.nvim_create_user_command("CsResume", function()
				vim.lsp.enable({ "omnisharp", "csharp_ls" }, false)
				vim.lsp.enable("roslyn")
			end, {})
			require("roslyn").setup({ broad_search = false, lock_target = true, filewatching = "auto" })
		end,
	},
}
