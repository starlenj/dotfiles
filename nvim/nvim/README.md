# Hafif Neovim — macOS

LazyVim dağıtımı içermez. lazy.nvim yalnızca eklenti yöneticisidir. Neovim **0.12+** gerekir: güncel roslyn.nvim ve Treesitter main API'si kullanılır. Go DAP yalnızca debug kısayoluyla yüklenir. Ağır dashboard, bufferline veya Flutter framework eklentisi eklenmedi. Leader: **Space**.

## Kurulum

Önce macOS araçlarını kur:

```sh
xcode-select --install # Command Line Tools zaten varsa atla
brew install neovim git ripgrep fd tree-sitter
nvim --version
tree-sitter --version
```

Treesitter CLI 0.26.1+ gerekir. Terminalde gerçek renk desteği açık olsun. Nerd Font isteğe bağlıdır; statusline ve Oil ikon gerektirmez. Blink menüsündeki semboller için bir Nerd Font seçebilirsin.

### Mevcut LazyVim'i yedekle ve ayır

Neovim'i kapat. Aşağıdaki komutlar config, eklenti, state ve cache dizinlerini **silmeden** tarihli yedeğe taşır. XDG değişkenlerin tanımlıysa onları dikkate alır. Önce yedek konumunu incele.

```sh
backup="$HOME/nvim-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$backup"
for kind in config data state cache; do
  case "$kind" in
    config) base="${XDG_CONFIG_HOME:-$HOME/.config}" ;;
    data) base="${XDG_DATA_HOME:-$HOME/.local/share}" ;;
    state) base="${XDG_STATE_HOME:-$HOME/.local/state}" ;;
    cache) base="${XDG_CACHE_HOME:-$HOME/.cache}" ;;
  esac
  if [ -e "$base/nvim" ]; then mv "$base/nvim" "$backup/$kind"; fi
done
printf 'Yedek: %s\n' "$backup"
```

ZIP'i aç; terminalde açılan paketin `nvim` klasörünü içeren dizine geç:

```sh
mkdir -p "${XDG_CONFIG_HOME:-$HOME/.config}"
cp -R ./nvim "${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
nvim
```

İlk açılış eklentileri indirir. `:Lazy` ile kontrol et. Paketle gelen `lazy-lock.json`, doğrulanan eklenti revizyonlarını içerir; `:Lazy restore` bunlara döndürür. Güncelleme için `:Lazy update`; ardından `:TSUpdate`. Bir dil dosyasını açmadan aşağıdaki araçları kur.

Eski config'e dönmek için yeni dört nvim dizinini başka bir yedeğe taşı ve yukarıdaki yedekteki `config`, `data`, `state`, `cache` klasörlerini karşılık gelen XDG konumuna `nvim` adıyla taşı. Yeni config'i eski LazyVim dizininin üstüne kopyalama.

## LSP ve formatter araçları

`:Mason` araçları yönetir; her dili otomatik indirmez. İhtiyacın olanları seç veya hepsi için:

```vim
:MasonInstall roslyn clangd rust-analyzer jdtls typescript-language-server html-lsp css-lsp json-lsp lua-language-server stylua prettier clang-format google-java-format
:TSInstallAll
```

Roslyn için Crashdummyy registry tanımlıdır. Registry hatasında `:MasonUpdate` dene. Kurulum bitince Neovim'i yeniden aç. Parser kurulumu asenkrondur; bitince dosyayı yeniden aç. Mason ağ bağlantısı, ilgili runtime ve paket yöneticilerini kullanır. `:Mason`, `:ConformInfo` ve `:checkhealth vim.lsp` durumlarını kontrol et.

| Dil | LSP | Gereken runtime / formatter |
|---|---|---|
| Go | gopls | Go SDK; goimports → gofumpt; isteğe bağlı Delve |
| C# | Roslyn (`roslyn`) | Projenin .NET SDK'sı; CSharpier veya Roslyn format fallback |
| C/C++ | clangd | Xcode CLI; clang-format; projenin compile_commands.json dosyası |
| Rust | rust-analyzer | rustup, cargo, rustfmt, clippy |
| Java / Spring Boot | jdtls | Güncel jdtls'nin istediği JDK (en az 21, kurulan sürümün gereksinimini kontrol et); Maven/Gradle wrapper; google-java-format |
| JS/TS/React | ts_ls | Node.js/npm; proje-local veya Mason prettier |
| Flutter/Dart | dartls | Flutter SDK içindeki dart PATH'te; dart format |
| Lua | lua_ls | stylua |
| JSON/HTML/CSS | jsonls/html/cssls | Node.js; prettier |

Node/JDK/.NET örnek kurulumu:

```sh
brew install node openjdk@21
brew install --cask dotnet-sdk
export JAVA_HOME="$(/usr/libexec/java_home -v 21)"
export PATH="$(brew --prefix openjdk@21)/bin:$HOME/.dotnet/tools:$PATH"
dotnet tool install -g csharpier
```

Homebrew JDK için `brew info openjdk@21` içindeki kayıt/symlink yönergesini uygula; `/usr/libexec/java_home` ancak kayıtlı JDK'yı bulur. JDK 21 yolunu açıkça seçmek için `JAVA_HOME="$(brew --prefix openjdk@21)/libexec/openjdk.jdk/Contents/Home"` kullanılabilir. PATH/JAVA_HOME ayarlarını `~/.zshrc` içine ekle. .NET projesinde `global.json` varsa onun istediği SDK'yı ayrıca yükle. CSharpier zaten kuruluysa `dotnet tool update -g csharpier`; format komutu yoksa Conform Roslyn'e döner. Kaydetme sırasında `dotnet format` çalıştırılmaz.

Rust kurulumundan sonra:

```sh
rustup component add rustfmt clippy
```

Flutter SDK kurulumunu [resmî rehberden](https://docs.flutter.dev/install) yap; `<flutter-sdk>/bin` PATH'e ekle. Ayrı Dart SDK şart değil. `dart --version`, `flutter doctor` ile kontrol et; projenin kökünde `flutter pub get` çalıştır. Flutter run/hot reload için `<Space>tt` terminalinde `flutter run`, ardından `r`/`R` kullan. Config Flutter widget outline veya debugger sunmaz.

C/C++ CMake projesinde `cmake -S . -B build -DCMAKE_EXPORT_COMPILE_COMMANDS=ON`; compile_commands.json'ı köke bağla veya `.clangd` dosyasında `CompileFlags: { CompilationDatabase: build }` belirt. Java için Maven/Gradle import, completion, diagnostics, references ve code actions vardır; Spring'e özel bean/navigation extension eklenmedi. Lombok projelerinde jdtls'ye javaagent ayrıca tanımlanmalıdır.

## C# performansı

- Roslyn yalnızca C#/Razor açınca yüklenir; OmniSharp çalıştırılmaz.
- Compiler/analyzer diagnostics kapsamı `openFiles`; fullSolution arka plan analizi kapalıdır. Tüm solution hatalarını görmek için terminalde `dotnet build` çalıştır.
- CodeLens ve unimported namespace completion kapalı; inlay hints başlangıçta kapalıdır.
- `broad_search=false`: gereksiz alt dizin/solution taraması azaltılır. Çok solution varsa `:Roslyn target` ile doğru solution seç.
- Güncel Roslyn daemon davranışı korunur. Çıkış sonrası kısa süre yaşayabilir; bunu değiştirmek istersen Roslyn resmî daemon yönergelerini incele.
- Filewatching varsayılan davranışta bırakıldı; dışarıdaki dosya değişikliklerini kaçırmamak için kapatılmaz.
- macOS, klasik .NET Framework/Windows hedeflerinin build ortamı değildir. Bu projelerde SDK/referans eksikliği config performans sorunundan ayrı değerlendirilmelidir.

Ayarlar `lua/plugins/lsp.lua` içindedir. Unimported namespace completion istersen ilgili değeri `true` yap. İlk solution yükleme/restore hâlâ maliyetli olabilir; hızlanma ölçümü iddiası yoktur.

## Tema seçimi

`:Theme` veya `<Space>ut`: Catppuccin, Tokyo Night, Kanagawa, Rose Pine ve Gruvbox arasında picker açar. **Yukarı/aşağı veya Ctrl+n/Ctrl+p** ile anlık preview; **Enter** seçimi kaydeder, **Esc** önceki temaya döner. Normal moddaki `j/k` de preview yapar. İsmi yazarak filtreleyebilirsin; preview için seçim tuşlarından birine bas.

`:Theme kanagawa-dragon` doğrudan seçer; Tab ile isim tamamlanır. Seçim `stdpath('state')/personal-theme.txt` içinde saklanır. Gruvbox varsayılan dark görünümünü kullanır. Eklenti/tema kurulumları tamamlanmadan bazı temalar açılamayabilir.

## Kısayollar

| Tuş | İşlem |
|---|---|
| Space w / q | Kaydet / pencere kapat |
| Space ff / fg / fb / fr | Dosya / proje metni / buffer / son dosyalar |
| Space fs / fS | Dosya / workspace sembolleri |
| Space fh / fk | Yardım / tüm keymapler |
| Space e | Oil: parent dizin, dosyaları buffer gibi düzenle, `:w` ile uygula |
| gd / gD / gi / gy / gr | Tanım / declaration / implementation / tip / referans |
| K / Space cs | Hover / signature |
| Space cr / ca / cf | Rename / code action / format (görsel seçimde bölge) |
| [d / ]d | Önceki / sonraki diagnostic (yerleşik) |
| Space cd / xx / ud | Diagnostic ayrıntısı / quickfix listesi / aç-kapat |
| Space uh | Inlay hints aç-kapat |
| gcc / gc + hareket / görsel gc | Yorum satırı (yerleşik) |
| Shift+h / Shift+l / Space bd | Önceki / sonraki buffer / kapat |
| Space h | Yatay split aç (alt alta) |
| Space v | Dikey split aç (yan yana) |
| Ctrl+h/j/k/l / Space sv/sh | Pencere değiştir / dikey-yatay böl |
| [h / ]h / Space gp | Önceki / sonraki Git hunk / preview |
| Space gs / gr / gb | Hunk stage / hunk geri al / blame |
| Space tt / terminalde Esc Esc | Terminal / normal moda dön |
| Space ut | Tema picker |

Completion: Ctrl+Space menüyü açar, Ctrl+n/p seçim, Ctrl+y kabul, Ctrl+e kapat; Tab/Shift+Tab snippet alanları arasında geçer. Enter normal Enter davranışını korur. Autopairs otomatik parantez/tırnak kapatır.

`:Format` elle formatlar; `:FormatOnSave` mevcut oturum için otomatik formatı açıp kapatır (mevcut ayarda açık). JS/TS'de proje-local Prettier yapılandırması dikkate alınır. Manuel format LSP fallback kullanır; `:ConformInfo` hangi formatter'ın bulunduğunu gösterir.

## Yapı ve bakım

`init.lua` → `lua/config/{options,keymaps,autocmds,lazy}.lua`. Tema yönetimi `config/theme.lua`; ortak LSP keymapleri `config/lsp.lua`. `lua/plugins/` her özellik için ayrı dosyadır. `:Lazy profile` yükleme sürelerini, `:checkhealth` dış araçları gösterir. Eklentiler ve dil sunucuları ayrı kurulumlardır; lockfile yalnızca eklentileri sabitler.

Treesitter 20.000 satır / 1 MiB üzerindeki dosyalarda başlatılmaz. Completion ve LSP gerektiğinde yüklenir. Java workspace cache'i tam proje yolunun hash'iyle ayrılır. Otomatik parser indirme veya update kontrolü her açılışta çalışmaz.

## Kaynaklar

- [Roslyn gereksinimleri, Mason registry ve performans ayarları](https://github.com/seblyng/roslyn.nvim)
- [Treesitter main kurulum ve API](https://github.com/nvim-treesitter/nvim-treesitter)
- [Blink completion](https://cmp.saghen.dev/configuration/general)
- [jdtls temel LSP entegrasyonu](https://github.com/neovim/nvim-lspconfig/blob/master/lsp/jdtls.lua)

Doğrulama kapsamı için paketteki `VALIDATION.md` dosyasını oku.

## Go geliştirme

Go SDK PATH üzerinde bulunmalıdır. `gopls`, `goimports`, `gofumpt` ve `dlv`
`stdpath("data")/go/bin` içine kurulmuştur; Neovim bu dizini kendi PATH'ine ekler.
Diğer dil ayarları korunur. Mevcut Blink LSP tamamlama, tanıma gitme, rename,
referanslar ve kod aksiyonları Go dosyalarında da çalışır.

`Space cf` / `:Format`: önce goimports, sonra gofumpt. Kaydederken format
mevcut ayarda açıktır; `:FormatOnSave` ile mevcut oturumda açılıp kapatılır.
Go, gomod, gowork, gosum Treesitter parser listesine eklenmiştir.

Go projesini `go.mod` / `go.work` kökünde aç. `:checkhealth vim.lsp` ile gopls,
`:ConformInfo` ile formatter durumunu kontrol et.

İsteğe bağlı debugger yalnızca `Space d...` tuşlarıyla yüklenir:

| Tuş | İşlem |
|---|---|
| Space db | Breakpoint aç/kapat |
| Space dc | Debug başlat / devam; açılan listeden Go yapılandırmasını seç |
| Space dn / di / do | Sonraki satır / fonksiyona gir / fonksiyondan çık |
| Space dt | İmleç altındaki Go testini debug et |
| Space dr | Debug konsolu; değişkenleri incele |
| Space dq | Debug oturumunu durdur |

Ağır debug UI eklenmedi. Debugger'ı kullanmazsan yüklenmez.
Araçları güncellemek için (indirme ve derleme yapar):

```sh
GOBIN="$HOME/.local/share/nvim/go/bin" go install golang.org/x/tools/gopls@latest
GOBIN="$HOME/.local/share/nvim/go/bin" go install golang.org/x/tools/cmd/goimports@latest
GOBIN="$HOME/.local/share/nvim/go/bin" go install mvdan.cc/gofumpt@latest
GOBIN="$HOME/.local/share/nvim/go/bin" go install github.com/go-delve/delve/cmd/dlv@latest
```

Resmî kaynaklar: [gopls](https://go.dev/gopls/),
[Conform](https://github.com/stevearc/conform.nvim),
[nvim-dap-go](https://github.com/leoluz/nvim-dap-go).
