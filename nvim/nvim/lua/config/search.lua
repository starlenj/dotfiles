local M = {}
local cache = {}

function M.root()
  local name = vim.api.nvim_buf_get_name(0)
  local dir
  if vim.bo.filetype == "oil" then
    dir = require("oil").get_current_dir()
  elseif name ~= "" and not name:match("^%w+://") then
    dir = vim.fs.dirname(name)
  end
  dir = dir or vim.fn.getcwd()
  return vim.fs.root(dir, { ".git" }) or dir
end

-- A per-project in-memory index; refresh asynchronously on every opening.
function M.scan(root, callback)
  local args = { "rg", "--files", "--hidden", "--null",
    "-g", "!.git", "-g", "!node_modules", "-g", "!build", "-g", "!target",
    "-g", "!bin", "-g", "!obj", "-g", "!.dart_tool" }
  vim.system(args, { cwd = root }, function(result)
    vim.schedule(function()
      if result.code ~= 0 and result.code ~= 1 then
        callback(nil, result.stderr)
        return
      end
      local files = vim.split(result.stdout or "", "\0", { plain = true, trimempty = true })
      table.sort(files)
      cache[root] = files
      callback(files)
    end)
  end)
end

function M.files()
  local root = M.root()
  local pickers = require("telescope.pickers")
  local finders = require("telescope.finders")
  local conf = require("telescope.config").values
  local opts = { cwd = root }
  local maker = require("telescope.make_entry").gen_from_file(opts)
  local function finder(files)
    return finders.new_table({ results = files, entry_maker = maker })
  end
  local picker = pickers.new(opts, {
    prompt_title = "Dosya ara · " .. vim.fs.basename(root),
    results_title = cache[root] and "Dosyalar · güncelleniyor" or "Dosyalar · taranıyor",
    finder = finder(cache[root] or {}),
    sorter = conf.file_sorter(opts),
    previewer = conf.file_previewer(opts),
  })
  picker:find()
  M.scan(root, function(files, err)
    if not files then
      vim.notify("Dosya araması: " .. (err or "tarama başarısız"), vim.log.levels.WARN)
      return
    end
    if picker.prompt_bufnr and vim.api.nvim_buf_is_valid(picker.prompt_bufnr) then
      picker.results_title = #files .. " dosya"
      picker:refresh(finder(files), { reset_prompt = false })
    end
  end)
end

function M.grep()
  require("telescope.builtin").live_grep({
    cwd = M.root(), prompt_title = "Proje içeriğinde ara",
    additional_args = { "--hidden", "--glob", "!.git", "--glob", "!node_modules" },
  })
end

return M
