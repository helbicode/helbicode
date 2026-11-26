# Model & Provider

## Tambah provider lewat TUI

Jalankan `helbicode`, lalu `/provider` di lobby membuka form TUI:

- `Tab`/`Shift+Tab` pindah kolom (Nama, Base URL, API key, Model).
- `Ctrl+T` memuat daftar model dari provider, `↑/↓` memilih, `Enter` mengisi kolom model.
- `Ctrl+S` menyimpan ke `~/.helbicode/providers.json`, `Esc` batal.

## Multi-provider

Semua provider tersimpan dibaca sekaligus. `/models` di lobby maupun chat menampilkan kolom provider berwarna (setiap provider punya warna berbeda) diikuti nama model. Memilih model milik provider lain otomatis mengganti provider aktif dan menyimpannya ke config global + project.

## Model & provider via JSON

Selain wizard `helbicode connect`, kamu bisa menambah/mengganti provider dan model lewat file proyek `.helbicode/models.json`. File ini dibaca setiap start.

## Skema

```json
{
  "providers": [
    {
      "name": "openrouter",
      "base_url": "https://openrouter.ai/api/v1",
      "api_key": "sk-or-...",
      "rpm": 20,
      "model": "qwen/qwen3-coder",
      "models": ["openrouter/auto", "qwen/qwen3-coder"]
    },
    {
      "name": "local",
      "base_url": "http://localhost:11434/v1",
      "api_key": "local",
      "models": ["llama3.1", "qwen2.5-coder"]
    }
  ],
  "models": ["gpt-4o-mini", "claude-3-5-sonnet"]
}
```

| Field | Keterangan |
|---|---|
| `providers[].name` | Nama unik provider; harus sama dengan nama global untuk menimpa |
| `base_url` | Endpoint OpenAI-compatible sampai `/v1` |
| `api_key` | API key provider |
| `rpm` | Batas request per menit (opsional) |
| `model` | Model default provider ini (opsional) |
| `models` | Daftar model tambahan milik provider ini (opsional) |
| `models` (root) | Model tambahan yang selalu muncul di pemilih model |

## Prioritas

1. Provider global di `~/.helbicode/providers.json`.
2. Provider di `.helbicode/models.json` menimpa global bila `name` sama, atau ditambahkan bila baru.
3. Model default dipilih dari: `.helbicode/config.json` → `model`, lalu `current_model` global, lalu `provider.model`.
4. Daftar model di pemilih = hasil `GET /models` provider + semua `models` tambahan (tanpa duplikat).

## Cara memakai

1. Buat `.helbicode/models.json` seperti contoh di atas.
2. Jalankan `helbicode`, lalu di lobby ketik `/models` untuk memilih model.
3. Pilih model dengan panah + Enter; pilihan disimpan ke config.
4. Di dalam chat, `/models` atau `Ctrl+M` juga bisa mengganti model tanpa keluar.

## Contoh

- `examples/models.json` — dua provider + model tambahan.
- `examples/helbicode.config.json` — contoh config proyek lengkap (model, mode, izin, MCP).

## Keamanan

> **Penting:** `models.json` dapat memuat `api_key`. Jangan commit file ini bila berisi rahasia.

- Cara aman: simpan key di `~/.helbicode/providers.json` (izin 0600) dan gunakan `models.json` hanya untuk daftar `models`.
- Bila tetap memakai key di `models.json`, tambahkan baris `models.json` ke `.helbicode/.gitignore`.
- Jangan mengirim `models.json` ke layanan eksternal atau AI.

## Troubleshooting

| Gejala | Penyebab umum | Perbaikan |
|---|---|---|
| Provider baru tidak terpakai | `current_provider` global lain | Jalankan `helbicode connect` atau set provider aktif |
| Model tambahan tidak muncul | JSON tidak valid | Validasi dengan `python -m json.tool` atau editor JSON |
| Model dipakai tapi error | Base URL salah / model tidak ada | Pastikan `base_url` sampai `/v1` dan model benar |
| Override tidak jalan | `name` berbeda | Samakan `name` dengan provider global |
