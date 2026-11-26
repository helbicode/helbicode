# Dokumentasi Helbi Code

| Panduan | Isi |
|---|---|
| [instructions.md](instructions.md) | `AGENTS.md` + `HELBICODE.md`: isi yang disarankan, precedence, `/init` |
| [skills.md](skills.md) | Menambah skill, format `SKILL.md`, prioritas global/proyek, tool `skill` |
| [mcp.md](mcp.md) | Konfigurasi server MCP stdio/HTTP, penamaan tool, izin, troubleshooting |
| [models.md](models.md) | Menambah provider dan model lewat `.helbicode/models.json` |

Contoh siap salin ada di folder [`examples/`](../examples/):

```
examples/
├── helbicode.config.json   # contoh .helbicode/config.json
├── mcp.json                # contoh blok "mcp"
├── models.json             # contoh .helbicode/models.json
└── skills/
    └── react-best-practice/
        └── SKILL.md
```

Alur singkat:

1. **Skill**: salin `examples/skills/react-best-practice` ke `.helbicode/skills/`, lalu minta agent memakai skill tersebut. Agent melihat daftar skill dan memuat isinya lewat tool `skill`.
2. **MCP**: gabungkan `examples/mcp.json` ke `.helbicode/config.json`, sesuaikan command/URL, lalu restart. Tool muncul sebagai `mcp_<server>_<tool>`.
3. **Model**: salin `examples/models.json` ke `.helbicode/models.json`, sesuaikan provider/model, lalu pilih lewat `/models` di lobby atau chat.
