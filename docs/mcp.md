# MCP (Model Context Protocol)

Helbi Code bisa menjadi MCP client: server MCP menyediakan tool tambahan yang otomatis didaftarkan sebagai `mcp_<server>_<tool>`.

## Konfigurasi

Tambahkan blok `mcp` di `.helbicode/config.json`:

```json
{
  "mcp": {
    "filesystem": {
      "type": "stdio",
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-filesystem", "."]
    },
    "docs": {
      "type": "http",
      "url": "https://example.com/mcp",
      "headers": {
        "Authorization": "Bearer TOKEN"
      }
    }
  }
}
```

Field per server:

| Field | Wajib | Keterangan |
|---|---|---|
| `type` | ya | `stdio` atau `http` |
| `command` | stdio | Perintah yang dijalankan |
| `args` | tidak | Argumen perintah |
| `env` | tidak | Environment tambahan untuk proses server |
| `url` | http | Endpoint MCP |
| `headers` | tidak | Header HTTP tambahan (mis. Authorization) |

`type: "local"` diterima sebagai alias `stdio`. `command` juga dapat berupa array, misalnya `["npx", "-y", "@playwright/mcp@latest"]`; elemen pertama menjadi executable dan sisanya menjadi argumen. Pada Windows, executable `npx` otomatis dijalankan melalui `cmd /d /c`.

## Lokasi file yang dibaca

Helbi Code menggabungkan server MCP dari semua lokasi berikut (nama yang sama: yang lebih bawah menang):

1. `~/.helbicode/config.json` → key `"mcp"`
   `~/.helbicode/mcp.json` juga dibaca setelah config global.
2. `<workspace>/.mcp.json` → `{"mcpServers": {...}}`
3. `<workspace>/.helbicode/mcp.json` → `{"mcpServers": {...}}` atau map langsung
4. `<workspace>/.helbicode/config.json` → key `"mcp"` (prioritas tertinggi)

Jadi kamu tidak harus menaruhnya di satu tempat saja. Cek status dengan `/mcp`, lalu muat ulang tanpa restart dengan `/mcp reload`.

`~/.helbicode/config.json` juga bisa menyimpan `"mcp"`, berguna untuk server yang dipakai di semua proyek.

Setelah mengubah konfigurasi, jalankan `/mcp reload` di chat atau restart `helbicode`.

## Variabel environment

Semua nilai (`url`, `command`, `args`, `env`, `headers`) mendukung ekspansi `${NAMA_VAR}`. Header yang hasil ekspansinya kosong (atau hanya `Bearer`) otomatis tidak dikirim, jadi file config aman di-commit tanpa rahasia.

```json
{
  "mcp": {
    "context7": {
      "type": "http",
      "url": "https://mcp.context7.com/mcp",
      "headers": { "Authorization": "Bearer ${CONTEXT7_API_KEY}" }
    }
  }
}
```

Set `CONTEXT7_API_KEY` di environment sebelum menjalankan `helbicode`. Jika tidak diset, header dilewati dan server akan melaporkan gagal autentikasi di `/mcp`.

## Contoh: Exa dan Context7

```json
{
  "mcp": {
    "exa": {
      "type": "http",
      "url": "https://mcp.exa.ai/mcp"
    },
    "context7": {
      "type": "http",
      "url": "https://mcp.context7.com/mcp",
      "headers": { "Authorization": "Bearer ${CONTEXT7_API_KEY}" }
    }
  }
}
```

- Exa: `https://mcp.exa.ai/mcp` bisa dipakai tanpa API key (rate limit gratis). Untuk limit lebih tinggi, tambahkan `"x-api-key": "${EXA_API_KEY}"`.
- Context7: butuh API key dari context7.com; kirim lewat header `Authorization: Bearer ...`.
- Contoh lengkap ada di `test/.helbicode/config.json` pada repo ini.


## Cara kerja

1. Saat start, Helbi Code menjalankan/menghubungi server, melakukan handshake `initialize` + `notifications/initialized`.
2. Tool dari server diambil lewat `tools/list` (mendukung pagination) dan di-cache.
3. Tool didaftarkan sebagai `mcp_<server>_<tool>` dan melewati sistem izin yang sama dengan tool bawaan.
4. `/mcp` di chat menampilkan status tiap server.
5. Saat aplikasi ditutup, proses server dihentikan.

## Contoh pemakaian

Setelah `filesystem` terpasang:

```
Gunakan mcp_filesystem_read_file untuk membaca package.json.
```

Agent juga bisa memanggilnya sendiri saat butuh.

## Windows

`npx` biasanya berupa `npx.cmd`, yang tidak selalu bisa dieksekusi langsung. Gunakan salah satu:

```json
{
  "mcp": {
    "filesystem": {
      "type": "stdio",
      "command": "cmd",
      "args": ["/c", "npx", "-y", "@modelcontextprotocol/server-filesystem", "."]
    }
  }
}
```

atau

```json
"command": "npx.cmd"
```

## Troubleshooting

| Gejala | Penyebab umum | Perbaikan |
|---|---|---|
| `command not found` | PATH / `npx.cmd` | Pakai `cmd /c npx ...`, cek `where npx` |
| Status gagal handshake | Server lambat / arg salah | Coba jalankan command manual di terminal |
| Tool tidak muncul | `tools/list` error | Cek stderr server; pastikan server mengimplementasi MCP |
| HTTP 401/403 | Header kurang | Tambahkan `headers.Authorization` |
| Tool call timeout | Server menggantung | Cek log server; naikkan waktu atau perbaiki server |

Status terakhir tiap server bisa dilihat lewat `/mcp` di chat, atau dari log startup.

## Keamanan

- Server MCP menjalankan kode/proses di mesinmu. Hanya tambahkan server yang kamu percaya.
- Jangan menaruh token MCP di repositori publik; gunakan `headers` dengan secret dari environment atau file yang tidak di-commit.
- MCP tool tetap mengikuti aturan izin: tool yang menulis/menjalankan perintah akan meminta persetujuan sesuai policy.

## Contoh siap pakai

Lihat `examples/mcp.json` dan gabungkan blok `mcp` ke `.helbicode/config.json`.
