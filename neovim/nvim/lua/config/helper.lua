local M = {}
local sections = {
  { 'BAŞLANGIÇ / YARDIM', {
    'Space ? / F1         Bu rehberi aç',
    'Space f k            Etkin kısayolları arayarak bul',
    'Space f h            Neovim yardımında ara',
    ':Dashboard           Açılış rehberine dön',
    ':Tutor               Etkileşimli Neovim dersi',
  } },
  { 'DOSYALAR / ARAMA', {
    'Space Space / f f    Hızlı dosya ara (ikinci kullanım: Space f f)',
    'Space f g            Proje içeriğinde ara',
    'Space f b / f r      Açık dosyalar / son dosyalar',
    'Space f s / f S      Dosya / proje sembolleri',
    'Space e / -          Oil dosya gezgini',
    'Space E              Oil tam pencere',
    'Aramada Ctrl+j/k     Sonraki / önceki sonuç; Enter aç, Esc kapat',
  } },
  { 'OIL İÇİNDE — NORMAL MOD', {
    'a / A                Yeni dosya / yeni klasör',
    'Enter / - / BS       Aç / üst klasör / üst klasör',
    'cw + isim + Esc      İsmi düzenle',
    'dd / u               Silmek üzere işaretle / geri al',
    'Space w              Dosya işlemlerini onaylayıp uygula',
    'Space p / v / h      Önizle / dikey aç / gizli dosyalar',
    '/isim + Enter        Görünen listede ara; n / N ile gezin',
    'Space Space          Projede dosya ara',
    'g? / q               Oil tuşlarının tamamı / kapat',
  } },
  { 'CODEX', {
    'Space a c            Sohbet panelini aç',
    'Space a a            Açık dosya veya Oil’deki dosya hakkında sor',
    'V ile seç, Space a a Seçili satırları sor / düzenleme iste',
    'Panelde Ctrl+g       Editöre dön (sohbet açık kalır)',
    'Panelde Enter        Eklenen soruyu gönder',
    '                     Göndermeden önce dosyanı kaydet.',
  } },
  { 'KAYDET / PENCERELER / TERMİNAL', {
    'Space w / q          Kaydet / pencereyi kapat',
    'Space h              Yatay split aç (alt alta)',
    'Space v              Dikey split aç (yan yana)',
    'Space s v / s h      Dikey / yatay böl (alternatif)',
    'Ctrl+h/j/k/l         Sol / alt / üst / sağ pencere',
    'Shift+h / Shift+l    Önceki / sonraki açık dosya',
    'Space b d            Açık dosyayı kapat',
    'Space t t            Terminal aç',
    'Terminalde Esc Esc   Normal moda dön',
  } },
  { 'KOD / LSP — DİL SUNUCUSU BAĞLANDIĞINDA', {
    'gd / gD / gi / gy    Tanım / bildirim / uygulama / tip tanımı',
    'gr / K               Referanslar / dokümantasyon',
    'Space c r / c a      Sembolü yeniden adlandır / kod aksiyonu',
    'Space c s / c d      İmza / hata ayrıntısı',
    'Space c f            Formatla (normal veya seçim modunda)',
    'Space x x            Hata listesi',
    'Space u d / u h      Diagnostics / inlay hint aç-kapat',
    ':FormatOnSave        Kaydederken formatı aç-kapat',
    ':ConformInfo         Formatter durumunu göster',
    ':CsPause / :CsResume C# analizini durdur / sürdür',
  } },
  { 'GO / İSTEĞE BAĞLI DEBUG', {
    'Space d c / d b      Debug başlat-devam / breakpoint',
    'Space d n / d i / d o Sonraki satır / içeri gir / dışarı çık',
    'Space d t / d q      Mevcut Go testini debug et / durdur',
    'Space d r            Debug konsolu (değişkenleri incele)',
    'Space c f            goimports + gofumpt ile formatla',
  } },
  { 'TAMAMLAMA — YAZMA MODU', {
    'Ctrl+Space           Önerileri / dokümantasyonu aç',
    'Ctrl+y / Ctrl+e      Öneriyi kabul et / iptal et',
    'Yukarı / Aşağı       Öneriler arasında gezin',
    'Tab / Shift+Tab      Sonraki / önceki snippet alanı',
    'Ctrl+b / Ctrl+f      Dokümantasyonu kaydır',
    'Ctrl+k               İmza yardımını aç-kapat',
    '                     tmux Ctrl+n tuşunu sekme geçişi için kullanır.',
  } },
  { 'GIT — GIT DOSYALARINDA', {
    'Space g g / :Lazygit Git uygulamasını aç',
    'Lazygit: Space / c   Stage aç-kapat / commit',
    'Lazygit: p / P       Pull / push',
    'Lazygit: ? / q       Tüm tuşlar / kapat',
    ']h / [h              Sonraki / önceki değişiklik',
    'Space g p / g b      Değişikliği göster / satır blame',
    'Space g s            Değişikliği stage et',
    'Space g r            Değişikliği geri al (dikkat)',
  } },
  { 'TEMEL VIM / GÖRÜNÜM', {
    'i / a / o / Esc      Yaz / sonrasına yaz / yeni satır / normal mod',
    'v / V / Ctrl+v       Karakter / satır / blok seç',
    'y / p / dd / u       Kopyala / yapıştır / satır sil / geri al',
    'Ctrl+r               Geri alınanı yeniden uygula',
    '/ / n / N / Esc      Ara / sonraki / önceki / vurguyu kaldır',
    'gg / G / %           Baş / son / eşleşen parantez',
    '< / > (seçimde)      Girintiyi azalt / artır',
    'Space u t            Tema seç',
    ':Mason / :Lazy       Araçlar / eklentiler',
    ':TSInstallAll        Yapılandırılmış parser’ları kur',
  } },
}

function M.lines()
  local lines = {
    '', '  N E O V I M   /   ÇALIŞMA REHBERİ',
    '  Kod • dosyalar • arama • Codex', '',
    '  Leader = Space. Tuşlara sırayla bas. Büyük harf = Shift.',
    '  Mod belirtilmeyen kısayollar normal modda çalışır (Esc).',
    '  j/k veya fare ile kaydır · / ile rehberde ara · q ile kapat',
    '  Space f k: canlı kısayol listesi · Oil g?: bağlama özel tuşlar', '',
  }
  for _, section in ipairs(sections) do
    lines[#lines + 1] = '  ' .. section[1]
    for _, line in ipairs(section[2]) do lines[#lines + 1] = '    ' .. line end
    lines[#lines + 1] = ''
  end
  return lines
end

function M.open(floating)
  local buf = vim.api.nvim_create_buf(false, true)
  local win
  if floating then
    local width = math.max(1, math.min(100, vim.o.columns - 4))
    local height = math.max(1, math.min(38, vim.o.lines - 5))
    win = vim.api.nvim_open_win(buf, true, {
      relative = 'editor', width = width, height = height,
      row = math.max(0, math.floor((vim.o.lines - height - 2) / 2)),
      col = math.max(0, math.floor((vim.o.columns - width) / 2)),
      border = 'rounded', title = ' Kısayol rehberi ', title_pos = 'center',
    })
  else
    -- Never replace a file, an Oil directory, or an unsaved buffer.
    local current = vim.api.nvim_get_current_buf()
    if vim.bo.modified or vim.api.nvim_buf_get_name(current) ~= '' or vim.bo.buftype ~= '' then
      vim.cmd('tabnew')
    end
    win = vim.api.nvim_get_current_win()
    vim.api.nvim_win_set_buf(win, buf)
  end
  vim.bo[buf].buftype = 'nofile'
  vim.bo[buf].bufhidden = 'wipe'
  vim.bo[buf].swapfile = false
  vim.bo[buf].filetype = 'personal_dashboard'
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, M.lines())
  vim.bo[buf].modifiable = false
  for key, value in pairs({ number = false, relativenumber = false, signcolumn = 'no',
    wrap = true, cursorline = false, spell = false, list = false }) do
    vim.wo[win][key] = value
  end
  local ns = vim.api.nvim_create_namespace('PersonalHelper')
  for i, line in ipairs(M.lines()) do
    local hl = i == 2 and 'Title' or (line:match('^  %S') and i > 9 and 'Function' or nil)
    if hl then vim.api.nvim_buf_set_extmark(buf, ns, i - 1, 0, { end_col = #line, hl_group = hl }) end
  end
  local function close()
    if floating then
      if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
    elseif vim.api.nvim_buf_is_valid(buf) then
      vim.api.nvim_buf_delete(buf, { force = true })
    end
  end
  vim.keymap.set('n', 'q', close, { buffer = buf, desc = 'Rehberi kapat' })
  if floating then vim.keymap.set('n', '<Esc>', close, { buffer = buf }) end
  return buf, win
end

function M.setup()
  vim.keymap.set('n', '<leader>?', function() M.open(true) end, { desc = 'Kısayol rehberi' })
  vim.keymap.set('n', '<F1>', function() M.open(true) end, { desc = 'Kısayol rehberi' })
  vim.api.nvim_create_user_command('Shortcuts', function() M.open(true) end, {})
  vim.api.nvim_create_user_command('Dashboard', function() M.open(false) end, {})
  local stdin = false
  local group = vim.api.nvim_create_augroup('PersonalDashboard', { clear = true })
  vim.api.nvim_create_autocmd('StdinReadPre', { group = group, callback = function() stdin = true end })
  vim.api.nvim_create_autocmd('VimEnter', { group = group, once = true, callback = function()
    if #vim.api.nvim_list_uis() == 0 or vim.fn.argc() ~= 0 or stdin then return end
    vim.schedule(function()
      if vim.api.nvim_buf_get_name(0) == '' and vim.bo.buftype == '' and not vim.bo.modified
        and vim.api.nvim_buf_line_count(0) == 1 and vim.api.nvim_get_current_line() == '' then
        M.open(false)
      end
    end)
  end })
end
return M
