return {
  { "catppuccin/nvim", name = "catppuccin", lazy = false, priority = 1000,
    config = function()
      require("catppuccin").setup({ integrations = { gitsigns = true } })
      require("config.theme").setup()
    end },
  { "folke/tokyonight.nvim", lazy = true },
  { "rebelot/kanagawa.nvim", lazy = true },
  { "rose-pine/neovim", name = "rose-pine", lazy = true },
  { "ellisonleao/gruvbox.nvim", lazy = true },
}
