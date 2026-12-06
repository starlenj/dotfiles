return {
  "nvim-telescope/telescope.nvim", branch = "0.1.x", cmd = "Telescope",
  dependencies = { "nvim-lua/plenary.nvim", "nvim-tree/nvim-web-devicons" },
  keys = {
    { "<leader><space>", function() require("config.search").files() end, desc = "Hızlı dosya arama" },
    { "<leader>ff", function() require("config.search").files() end, desc = "Dosya bul" },
    { "<leader>fg", function() require("config.search").grep() end, desc = "Projede ara" },
    { "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "Buffer bul" },
    { "<leader>fr", "<cmd>Telescope oldfiles<cr>", desc = "Son dosyalar" },
    { "<leader>fh", "<cmd>Telescope help_tags<cr>", desc = "Yardım" },
    { "<leader>fk", "<cmd>Telescope keymaps<cr>", desc = "Kısayollar" },
    { "<leader>fs", function() require("config.symbols").open() end, desc = "Dosya sembolleri" },
    { "<leader>fS", "<cmd>Telescope lsp_dynamic_workspace_symbols<cr>", desc = "Proje sembolleri" },
  },
  opts = function()
    return {
      defaults = {
        sorting_strategy = "ascending",
        layout_strategy = "horizontal",
        layout_config = { prompt_position = "top", width = 0.9, height = 0.82,
          horizontal = { preview_width = 0.5, preview_cutoff = 100 } },
        border = true,
        path_display = { "smart" },
        preview = {
          treesitter = { enable = false },
        },
        file_ignore_patterns = {
          "node_modules/", "%.git/", "bin/", "obj/",
          "build/", "target/", "%.dart_tool/",
        },
        mappings = {
          i = {
            ["<Esc>"] = require("telescope.actions").close,
            ["<C-j>"] = require("telescope.actions").move_selection_next,
            ["<C-k>"] = require("telescope.actions").move_selection_previous,
          },
        },
      },
    }
  end,
}
