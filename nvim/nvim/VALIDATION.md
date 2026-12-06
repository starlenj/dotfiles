# Doğrulama — 2 Ekim 2026

macOS'ta Neovim v0.12.4 ile kullanıcı config/data/state/cache dizinlerinden ayrı XDG dizinleri kullanıldı. Mevcut Neovim config'i değiştirilmedi.

Geçen kontroller:

- 16 Lua dosyası Neovim LuaJIT loadfile ile syntax kontrolünden geçti.
- lazy.nvim bootstrap ve tüm eklentilerin indirilmesi/sync tamamlandı.
- Telescope, Oil, blink.cmp, LSP config, Roslyn plugin, Conform, GitSigns, lualine ve autopairs gerçek eklentileriyle setup kontrolü geçti.
- 9 tema seçeneği uygulandı ve seçim state dosyasına yazıldı.
- Tema picker açılışı/iptali, iptalde önceki görünümün geri gelmesi kontrol edildi.
- Yeni Neovim sürecinde seçilen Kanagawa Dragon temasının geri yüklenmesi doğrulandı.
- Oil buffer'ının açılması ve FormatOnSave aç/kapat kontrolü geçti.
- Roslyn background analysis openFiles ayarı kontrol edildi.

Test edilen eklenti revizyonları lazy-lock.json içindedir. Kurulum/güncelleme sonrasında :Lazy restore ile bunlara dönülebilir.

Sınırlar: Gerçek C#/Java/Flutter vb. projelerde LSP bağlantısı, build, completion sonuçları veya formatter çıktıları test edilmedi; external tool ve tüm parser kurulumları yapılmadı. C# latency/CPU ölçümü yapılmadı. GUI görsel inceleme yerine headless uygulama/highlight kontrolü yapıldı. DAP dahil değildir.

## Go — 14 Ekim 2026

Go LSP initialize/hover/completion, Conform import düzenleme ve format, dört parser yükleme ve örnek go test kontrolleri geçti. Debug adapter initialize oldu; macOS debug süreci başlatılamadığı için breakpoint doğrulanmadı. Dosya izleme EMFILE hatası temiz Neovim ile de bu çalıştırma ortamında üretildi. Etkileşimli menü ve gerçek kullanıcı projeleri bu kontrolde denenmedi.
