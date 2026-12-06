local M = {}
local cache = {}
local types = {
  method_declaration = true, constructor_declaration = true, local_function_statement = true,
  class_declaration = true, struct_declaration = true, interface_declaration = true,
  enum_declaration = true, property_declaration = true, record_declaration = true,
}
-- C# syntax-only outline: no solution scan, cached until this buffer changes.
function M.open()
  local buf = vim.api.nvim_get_current_buf()
  if vim.bo[buf].filetype ~= "cs" then
    if #vim.lsp.get_clients({ bufnr = buf, method = "textDocument/documentSymbol" }) == 0 then
      vim.notify("Bu dosyaya sembol desteği olan LSP henüz bağlanmadı.", vim.log.levels.WARN)
      return
    end
    require("telescope.builtin").lsp_document_symbols()
    return
  end
  if vim.api.nvim_buf_line_count(buf) > 20000 then
    vim.notify("Büyük dosyada yerel sembol taraması atlandı.", vim.log.levels.WARN)
    return
  end
  local tick = vim.api.nvim_buf_get_changedtick(buf)
  if not cache[buf] or cache[buf].tick ~= tick then
    local ok, parser = pcall(vim.treesitter.get_parser, buf, "c_sharp")
    if not ok then
      vim.notify("C# outline için :TSInstall c_sharp çalıştır. Kurulumdan sonra dosyayı yeniden aç.", vim.log.levels.WARN)
      return
    end
    local rows = {}
    local trees = parser:parse()
    local function visit(node)
      if types[node:type()] then
        local name = node:field("name")[1]
        if name then
          local line, col = node:start()
          rows[#rows + 1] = { text = vim.treesitter.get_node_text(name, buf), line = line + 1, col = col }
        end
      end
      for child in node:iter_children() do visit(child) end
    end
    visit(trees[1]:root())
    cache[buf] = { tick = tick, rows = rows }
  end
  local rows = cache[buf].rows
  if #rows == 0 then vim.notify("Dosyada sembol bulunamadı."); return end
  local actions = require("telescope.actions")
  local state = require("telescope.actions.state")
  require("telescope.pickers").new({}, {
    prompt_title = "C# dosya sembolleri",
    finder = require("telescope.finders").new_table({ results = rows,
      entry_maker = function(row)
        return { value = row, display = row.text .. "  :" .. row.line, ordinal = row.text }
      end }),
    sorter = require("telescope.config").values.generic_sorter({}),
    previewer = false,
    attach_mappings = function(prompt)
      actions.select_default:replace(function()
        local selected = state.get_selected_entry()
        actions.close(prompt)
        if selected and vim.api.nvim_buf_is_valid(buf) then
          vim.api.nvim_set_current_buf(buf)
          vim.api.nvim_win_set_cursor(0, { selected.value.line, selected.value.col })
        end
      end)
      return true
    end,
  }):find()
end
vim.api.nvim_create_autocmd("BufWipeout", {
  group = vim.api.nvim_create_augroup("PersonalSymbolCache", { clear = true }),
  callback = function(event) cache[event.buf] = nil end,
})
return M
