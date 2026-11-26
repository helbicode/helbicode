# Helbi Code

AI coding agent di terminal. Binary Go yang statis (tanpa dependency runtime), dengan provider OpenAI-compatible (BYOK), MCP client, skill, sesi lokal, mode multi-agent, dan mode headless.

## Daftar isi

- [Instalasi](#instalasi)
- [Mulai pakai](#mulai-pakai)
- [Provider dan model](#provider-dan-model)
- [MCP](#mcp)
- [Skill](#skill)
- [Instruksi proyek](#instruksi-proyek)
- [Mode agent](#mode-agent)
- [Headless dan scripting](#headless-dan-scripting)
- [Lokasi konfigurasi](#lokasi-konfigurasi)
- [Variabel environment](#variabel-environment)
- [Keamanan](#keamanan)
- [Uninstall](#uninstall)
- [Dokumentasi lain](#dokumentasi-lain)

## Instalasi

### Linux, macOS, Termux (disarankan)

```sh
curl -fsSL https://raw.githubusercontent.com/helbicode/helbicode/main/install.sh | sh
```

Installer akan:

1. Mendeteksi sistem operasi dan arsitektur CPU.
2. Mengunduh binary yang cocok dari [GitHub Releases](https://github.com/helbicode/helbicode/releases) terbaru.
3. Memverifikasi unduhan dengan `SHA256SUMS`.
4. Memasangnya ke `~/.local/bin/helbicode` dan menambahkan folder itu ke PATH lewat `~/.bashrc`, `~/.zshrc`, atau `~/.profile`.
5. Meminta API key Helbi, memverifikasinya ke `https://api.helbi.id/v1/models`, lalu menyimpannya sebagai provider bernama `helbi` di `~/.helbicode/providers.json` dengan izin `600`.

Untuk instalasi tanpa prompt, set key lebih dulu:

```sh
export HELBICODE_API_KEY="<API_KEY_ANDA>"
curl -fsSL https://raw.githubusercontent.com/helbicode/helbicode/main/install.sh | sh
```

Installer membutuhkan `curl` atau `wget`, `sha256sum` atau `shasum`, dan `python3` (opsional, untuk menggabungkan config yang sudah ada).

Jika endpoint tidak menyediakan `GET /models`, lewati setup provider dan jalankan `helbicode connect` setelah instalasi.

### Manual

Pilih asset sesuai mesin:

| Sistem | Arsitektur | Nama asset |
|---|---|---|
| Linux | x86-64 | `helbicode-linux-amd64` |
| Linux | ARM64 | `helbicode-linux-arm64` |
| macOS | Intel | `helbicode-darwin-amd64` |
| macOS | Apple Silicon | `helbicode-darwin-arm64` |
| Termux / Android | ARM64 | `helbicode-android-arm64` |
| Emulator Android | x86-64 | `helbicode-android-amd64` |
| Windows | x86-64 | `helbicode-windows-amd64.exe` |

```sh
BASE=https://github.com/helbicode/helbicode/releases/latest/download
ASSET=helbicode-linux-amd64
curl -fL -o "$ASSET" "$BASE/$ASSET"
curl -fL -o SHA256SUMS "$BASE/SHA256SUMS"
sha256sum -c SHA256SUMS --ignore-missing   # macOS: shasum -a 256 -c SHA256SUMS --ignore-missing
sudo install -m 755 "$ASSET" /usr/local/bin/helbicode
helbicode --version
```

Untuk Termux, pakai asset Android dan taruh di `$PREFIX/bin/helbicode`, lalu `chmod +x`. Binary Linux tidak bisa dipakai di Termux karena resolver DNS-nya berbeda.

### Windows

Unduh `helbicode-windows-amd64.exe`, lalu:

```powershell
$dir = "$env:LOCALAPPDATA\helbicode"
New-Item -ItemType Directory -Force $dir | Out-Null
Copy-Item helbicode-windows-amd64.exe "$dir\helbicode.exe"
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($userPath -notlike "*$dir*") { [Environment]::SetEnvironmentVariable("Path", "$userPath;$dir", "User") }
helbicode --version
```

Buka terminal baru agar PATH diperbarui. Windows Terminal atau PowerShell modern disarankan; `cmd` lama perlu `chcp 65001` untuk UTF-8.

### Dari source

```sh
go build -o helbicode ./cmd/helbicode   # butuh Go 1.26 atau lebih baru
make build                              # cross-compile ke folder dist/
make release                            # build + SHA256SUMS + arsip
```

## Mulai pakai

```sh
helbicode --version
helbicode
```

Saat dibuka, Helbi Code menampilkan lobby. Ketik tugas lalu Enter untuk langsung memulai sesi, atau ketik `/` untuk membuka palette perintah. Karena installer tidak menetapkan model default, buka `/models` dulu dan pilih satu model.

| Perintah | Fungsi |
|---|---|
| `/provider` | Tambah, ubah, atau hapus provider |
| `/models` | Pilih model dari provider yang tersedia |
| `/session` | Cari dan lanjutkan sesi di workspace ini |
| `/agents` | Ganti mode agent: `single`, `multi`, `auto` |
| `/mcp` | Status server MCP |
| `/new` | Sesi baru |
| `/help` | Bantuan |

Di dalam chat, `/` membuka palette lengkap. Shortcut yang sering dipakai: `Ctrl+M` daftar model, `Shift+Tab` mode plan (read-only), `Esc` membatalkan proses berjalan, `Esc` dua kali kembali ke lobby, `Ctrl+O` ke lobby, `Ctrl+R` reasoning, `@` menyisipkan file, dan `!command` menjalankan perintah shell.

## Provider dan model

### Cara tercepat

`helbicode connect` membuka form TUI: isi nama, base URL, dan API key, lalu `Ctrl+S` untuk menyimpan. Model dipilih terpisah lewat `/models`, atau ditambahkan manual lewat `/provider` → pilih provider → **Tambah model ke ...** (bisa beberapa ID, dipisah koma). Di lobby, `/provider` membuka form yang sama.

### Provider "helbi" dari installer

Installer mendaftarkan provider dengan:

```json
{
  "name": "helbi",
  "base_url": "https://api.helbi.id/v1",
  "api_key": "<API_KEY_ANDA>"
}
```

File disimpan di `~/.helbicode/providers.json` dengan izin `600`. API key tidak pernah ditampilkan installer.

### Provider lain lewat file

`~/.helbicode/providers.json` berlaku untuk semua proyek:

```json
{
  "providers": [
    {
      "name": "openrouter",
      "base_url": "https://openrouter.ai/api/v1",
      "api_key": "<API_KEY_ANDA>",
      "rpm": 20,
      "models": ["qwen/qwen3-coder"]
    },
    {
      "name": "lokal",
      "base_url": "http://localhost:11434/v1",
      "api_key": "local",
      "models": ["llama3.1"]
    }
  ]
}
```

Override per proyek bisa ditaruh di `.helbicode/models.json` (sebaiknya tanpa API key):

```json
{
  "providers": [
    { "name": "lokal", "base_url": "http://localhost:11434/v1", "models": ["qwen2.5-coder"] }
  ],
  "models": ["model-tambahan"]
}
```

Provider dengan `name` sama akan menimpa yang global; nama baru ditambahkan. Urutan pemilihan model: `.helbicode/config.json` → `current_model` global → `model` pada provider. Daftar di `/models` adalah gabungan `GET /models` dan daftar `models` di atas.

Provider harus kompatibel dengan OpenAI API: `GET /v1/models` dan streaming `POST /v1/chat/completions`. Dukungan tool calling tergantung model.

## MCP

Helbi Code adalah MCP client. Tool dari server didaftarkan sebagai `mcp_<nama_server>_<nama_tool>` dan mengikuti sistem izin yang sama seperti tool bawaan.

Contoh `~/.helbicode/mcp.json`:

```json
{
  "mcp": {
    "filesystem": {
      "type": "stdio",
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-filesystem", "."]
    },
    "context7": {
      "type": "http",
      "url": "https://mcp.context7.com/mcp",
      "headers": { "Authorization": "Bearer ${CONTEXT7_API_KEY}" }
    },
    "exa": {
      "type": "http",
      "url": "https://mcp.exa.ai/mcp"
    }
  }
}
```

Field utama:

| Field | Keterangan |
|---|---|
| `type` | `stdio` (alias: `local`) atau `http` |
| `command`, `args` | Perintah dan argumen untuk server stdio; `command` juga boleh array |
| `url`, `headers` | Endpoint dan header untuk server HTTP |
| `env` | Environment tambahan untuk proses server |

Semua nilai mendukung ekspansi `${NAMA_VAR}`. Header yang hasilnya kosong tidak dikirim, jadi file config aman di-commit tanpa secret. Set `CONTEXT7_API_KEY` di environment sebelum menjalankan `helbicode`.

Lokasi yang dibaca (nama sama: yang terakhir menang): `~/.helbicode/config.json` (key `mcp`), `~/.helbicode/mcp.json`, `<proyek>/.mcp.json`, `<proyek>/.helbicode/mcp.json`, lalu `<proyek>/.helbicode/config.json` (key `mcp`).

Setelah mengubah config, jalankan `/mcp reload` di chat atau restart. Cek status tiap server lewat `/mcp`. Ajakan menambah MCP juga bisa muncul otomatis lewat tool `suggest_mcp` saat agent membutuhkan kemampuan baru.

Windows: `npx` biasanya bernama `npx.cmd`; gunakan `"command": "npx.cmd"` atau `"command": "cmd", "args": ["/c", "npx", ...]`.

## Skill

Skill adalah instruksi tambahan yang dimuat saat dibutuhkan. Hanya nama dan deskripsi yang masuk ke prompt awal; isi lengkap dibaca lewat tool `skill`. Penempatan (v0.7): `~/.helbicode/skills/<nama>/SKILL.md`.

```markdown
---
name: react-best-practice
description: Panduan menulis komponen React yang rapi
---

# Instruksi

- Gunakan function component dan hooks.
- Pisahkan logic ke custom hook bila dipakai lebih dari satu komponen.
- Tambahkan test untuk perilaku baru.
```

Restart `helbicode` setelah menambah skill, lalu cek `/skills`. Agent akan memanggilnya sendiri bila deskripsinya relevan, atau Anda bisa memintanya eksplisit:

```
Pakai skill react-best-practice untuk merapikan komponen di src/components.
```

Jangan simpan API key di skill. Hanya pasang skill dari sumber yang dipercaya.

## Instruksi proyek

Dua file opsional dibaca ulang setiap turn:

| File | Isi |
|---|---|
| `AGENTS.md` | Cara agent bekerja di repo: perintah, arsitektur, konvensi, gotcha. Menang bila konflik soal perilaku. |
| `HELBICODE.md` | Konteks produk: tujuan, stack, struktur, batasan. |

Buat keduanya dengan:

```sh
helbicode init
```

Contoh dan penjelasan ada di [`docs/instructions.md`](docs/instructions.md).

## Mode agent

`/agents off` memakai satu agent (paling hemat token). `/agents on` membuat pipeline 2–6 langkah yang dijalankan **berurutan**, dengan QC di akhir. `/agents auto` memilih otomatis berdasarkan tugas. `/agents status` menampilkan mode aktif. Mode disimpan di `.helbicode/config.json` sehingga bertahan setelah restart.

Panel "Sub-agen" menampilkan status `antre`, `jalan`, `selesai`, `gagal`. Progres tersimpan di `.helbicode/pipeline.json`; jika run terhenti, prompt `lanjutkan` atau `continue` melanjutkan sisa langkah tanpa merencanakan ulang.

## Headless dan scripting

```sh
helbicode -p "Ringkas README ini"
cat laporan.txt | helbicode -p "Ringkas isinya"
helbicode -p "Jelaskan modul ini" --output-format json
helbicode run "Tulis unit test untuk parser"
helbicode --continue
helbicode --resume
helbicode -p "Cek file" --allowed-tools read_file,grep --disallowed-tools bash
```

`--output-format json` menghasilkan `result`, `provider`, `model`, dan `error` bila ada. `--allowed-tools` / `--disallowed-tools` membatasi tool untuk sesi tersebut. Prompt headless juga bisa diterima dari stdin.

## Lokasi konfigurasi

Jalankan `helbicode paths` (atau `/paths` di chat) untuk melihat path persis di mesin Anda.

| File | Fungsi |
|---|---|
| `~/.helbicode/providers.json` | Daftar provider + API key (izin `600`) |
| `~/.helbicode/config.json` | Provider/model aktif, mode, MCP global, pengaturan lain |
| `~/.helbicode/mcp.json` | Server MCP global |
| `~/.helbicode/skills/` | Skill global |
| `<proyek>/.helbicode/config.json` | Model aktif, mode, izin, MCP proyek |
| `<proyek>/.helbicode/models.json` | Override provider/model per proyek |
| `<proyek>/.helbicode/` | Sesi, pipeline, transcript JSONL |

Di Linux/macOS/Termux folder globalnya `~/.helbicode`; di Windows `%USERPROFILE%\.helbicode`.

## Variabel environment

| Variable | Default | Fungsi |
|---|---|---|
| `HELBICODE_API_KEY` | - | Dipakai installer untuk setup otomatis provider `helbi` |
| `HELBICODE_MAX_TURNS` | `120` | Maksimum turn tool/model per request |
| `HELBICODE_MAX_CONTINUATIONS` | `12` | Maksimum lanjutan otomatis |
| `HELBICODE_MAX_CONTEXT_CHARS` | `200000` | Ukuran history sebelum dipangkas |
| `HELBICODE_AUTO_COMPACT_TOKENS` | `80000` | Estimasi token sebelum kompaksi otomatis |
| `HELBICODE_FPS` | `60` (`30` di SSH) | Batas frame renderer |
| `HELBICODE_MOUSE` | `on` | Set `off` bila terminal bermasalah dengan mouse |
| `HELBICODE_THEME` | `dark` | `dark` atau `light`, tanpa query warna terminal |
| `HELBICODE_ASCII` | `off` | Paksa rendering ASCII |
| `HELBICODE_MD_STYLE` | `auto` | `dark`, `light`, atau `notty` |

Variabel untuk MCP (misalnya `CONTEXT7_API_KEY`) ditentukan di environment dan dirujuk dari file config dengan `${NAMA_VAR}`.

## Keamanan

- API key disimpan di `~/.helbicode/providers.json` dengan izin `600`. Jangan commit file ini atau `.helbicode/models.json` bila berisi key.
- Untuk MCP, simpan secret di environment dan pakai `${NAMA_VAR}` di header/`env`, bukan nilai literal.
- Jangan membagikan transcript sesi yang mungkin berisi kode atau data proyek Anda.
- Tool yang menulis file atau menjalankan perintah meminta izin: `y` sekali, `s` untuk sesi, `n` menolak. File tool dibatasi di dalam workspace saat ini.
- Server MCP dan skill menjalankan instruksi/kode di mesin Anda. Pasang hanya dari sumber yang dipercaya.

## Uninstall

```sh
helbicode --uninstall
```

Perintah ini menghapus binary dan membersihkan entri PATH yang ditambahkan installer. Folder `~/.helbicode/` sengaja dibiarkan agar provider, MCP, skill, dan riwayat sesi tidak hilang. Hapus manual bila ingin bersih total:

```sh
rm -rf ~/.helbicode
```

## Dokumentasi lain

- [`docs/README.md`](docs/README.md) — indeks dokumentasi
- [`docs/models.md`](docs/models.md) — provider dan model
- [`docs/mcp.md`](docs/mcp.md) — konfigurasi dan troubleshooting MCP
- [`docs/skills.md`](docs/skills.md) — format skill
- [`docs/instructions.md`](docs/instructions.md) — AGENTS.md dan HELBICODE.md
- [`docs/agents.md`](docs/agents.md) — mode multi-agent
- [`examples/`](examples/) — contoh config siap salin
- [`BUILD.md`](BUILD.md) — build dari source dan cross-compile
