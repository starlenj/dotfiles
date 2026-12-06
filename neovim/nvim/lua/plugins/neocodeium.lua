return {
  "monkoose/neocodeium",
  event = "InsertEnter",
  config = function()
    local neocodeium = require("neocodeium")

    neocodeium.setup({
      -- Blink.cmp popup menüsü açıkken AI önerisi gösterme
      filter = function()
        local ok, blink = pcall(require, "blink.cmp")
        if ok and blink.is_visible() then
          return false
        end
        return true
      end,
    })

    -- Blink.cmp tamamlama menüsü açıldığında mevcut öneriyi temizle
    vim.api.nvim_create_autocmd("User", {
      pattern = "BlinkCmpMenuOpen",
      callback = function()
        neocodeium.clear()
      end,
    })

    -- Kısayol Tuşları (Insert modunda)
    local map = vim.keymap.set

    -- Tam öneriyi onayla: Alt + f veya Ctrl + f (Blink harici doğrudan kısayol)
    map("i", "<A-f>", neocodeium.accept, { desc = "NeoCodeium: Öneriyi onayla" })
    map("i", "<C-f>", neocodeium.accept, { desc = "NeoCodeium: Öneriyi onayla" })

    -- Kelime kelime onayla: Alt + w veya Ctrl + Sağ Ok
    map("i", "<A-w>", neocodeium.accept_word, { desc = "NeoCodeium: Kelime onayla" })
    map("i", "<C-Right>", neocodeium.accept_word, { desc = "NeoCodeium: Kelime onayla" })

    -- Satır satır onayla: Alt + l veya Ctrl + Aşağı Ok
    map("i", "<A-l>", neocodeium.accept_line, { desc = "NeoCodeium: Satır onayla" })
    map("i", "<C-Down>", neocodeium.accept_line, { desc = "NeoCodeium: Satır onayla" })

    -- Sonraki / Önceki öneri: Alt + n / Alt + p veya Alt + ] / Alt + [
    map("i", "<A-n>", function()
      neocodeium.cycle_or_complete(1)
    end, { desc = "NeoCodeium: Sonraki öneri" })
    map("i", "<A-p>", function()
      neocodeium.cycle_or_complete(-1)
    end, { desc = "NeoCodeium: Önceki öneri" })
    map("i", "<A-]>", function()
      neocodeium.cycle_or_complete(1)
    end, { desc = "NeoCodeium: Sonraki öneri" })
    map("i", "<A-[>", function()
      neocodeium.cycle_or_complete(-1)
    end, { desc = "NeoCodeium: Önceki öneri" })

    -- Öneriyi temizle / gizle: Alt + c
    map("i", "<A-c>", neocodeium.clear, { desc = "NeoCodeium: Öneriyi temizle" })
  end,
}
