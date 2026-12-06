local M = {}
function M.setup()
  vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("PersonalLsp", { clear = true }),
    callback = function(event)
      local function map(key, fn, desc)
        vim.keymap.set("n", key, fn, { buffer = event.buf, desc = desc })
      end
      map("gd", vim.lsp.buf.definition, "Tanıma git")
      map("gD", vim.lsp.buf.declaration, "Declaration")
      map("gr", function() require("telescope.builtin").lsp_references() end, "Referanslar")
      map("gi", vim.lsp.buf.implementation, "Implementation")
      map("gy", vim.lsp.buf.type_definition, "Tip tanımı")
      map("K", vim.lsp.buf.hover, "Dokümantasyon")
      map("<leader>cr", vim.lsp.buf.rename, "Yeniden adlandır")
      map("<leader>ca", vim.lsp.buf.code_action, "Kod aksiyonları")
      map("<leader>cs", vim.lsp.buf.signature_help, "İmza")
      map("<leader>uh", function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }), { bufnr = event.buf })
      end, "Inlay hint aç/kapat")
    end,
  })
  vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities(),
    flags = { debounce_text_changes = 500 } })
end
return M
