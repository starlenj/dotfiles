return {
  "saghen/blink.cmp",
  version = "1.*",
  event = "InsertEnter",
  dependencies = { "rafamadriz/friendly-snippets" },
  opts = {
    keymap = {
      preset = "default",
      -- Tab: NeoCodeium önerisi varsa onayla, snippet içindeyse sonraki alana geç, yoksa normal Tab
      ["<Tab>"] = {
        function(cmp)
          local ok, neocodeium = pcall(require, "neocodeium")
          if ok and neocodeium.visible() then
            neocodeium.accept()
            return true
          end
        end,
        "snippet_forward",
        "fallback",
      },
      ["<S-Tab>"] = { "snippet_backward", "fallback" },
      -- Ctrl+y: NeoCodeium önerisi varsa onayla, Blink menüsü açıksa seçileni onayla
      ["<C-y>"] = {
        function(cmp)
          local ok, neocodeium = pcall(require, "neocodeium")
          if ok and neocodeium.visible() then
            neocodeium.accept()
            return true
          end
        end,
        "select_and_accept",
        "fallback",
      },
      -- Ctrl+e: NeoCodeium önerisi varsa kapat, Blink açıksa iptal et
      ["<C-e>"] = {
        function(cmp)
          local ok, neocodeium = pcall(require, "neocodeium")
          if ok and neocodeium.visible() then
            neocodeium.clear()
            return true
          end
        end,
        "cancel",
        "fallback",
      },
    },
    appearance = { nerd_font_variant = "mono" },
    completion = { documentation = { auto_show = true, auto_show_delay_ms = 250 } },
    sources = { default = { "lsp", "path", "snippets", "buffer" } },
    fuzzy = { implementation = "prefer_rust_with_warning" },
  },
}
