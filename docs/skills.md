# Skills

Skill adalah instruksi tambahan yang dimuat sesuai kebutuhan. Hanya `name` dan `description` yang masuk ke konteks awal; isi lengkap baru dibaca saat agent memanggil tool `skill`. Ini menghemat token.

## Lokasi

| Cakupan | Path |
|---|---|
| Proyek | `.helbicode/skills/<nama>/SKILL.md` |
| Global | `~/.helbicode/skills/<nama>/SKILL.md` |

Bila nama sama, **skill proyek menang** atas skill global.

## Format `SKILL.md`

```markdown
---
name: react-best-practice
description: Panduan menulis komponen React yang rapi
---

# Instruksi

- Gunakan function component dan hooks.
- Pisahkan logic ke custom hook bila lebih dari satu komponen memakainya.
- Selalu tambahkan test untuk perilaku baru.
```

Aturan frontmatter:

- Harus berada di antara dua baris `---` di awal file.
- `name` opsional; jika kosong, dipakai nama folder.
- `description` mendukung satu baris atau blok:

```yaml
description: >
  Panduan menulis komponen
  React yang rapi
```

Isi setelah frontmatter adalah instruksi lengkap yang dikirim ke model saat skill dipanggil.

## Cara memakai

1. Buat folder dan file seperti contoh di atas.
2. Jalankan ulang `helbicode` (skill dibaca saat start).
3. Agent melihat daftar skill di system prompt, lalu memanggil:
   - `skill` dengan `action: "list"` untuk daftar.
   - `skill` dengan `action: "get"` dan `name` untuk memuat isi.
4. Di chat, `/skills` menampilkan daftar skill yang terdeteksi.

Contoh prompt agar agent memakai skill:

```
Pakai skill react-best-practice untuk merapikan komponen di src/components.
```

## Contoh siap pakai

Lihat `examples/skills/react-best-practice/SKILL.md`. Salin foldernya ke `.helbicode/skills/`.

## Tips

- Buat `description` singkat dan spesifik; itu yang menentukan apakah agent tahu kapan memakainya.
- Tulis instruksi yang bisa langsung dieksekusi (perintah, konvensi, checklist).
- Jangan menaruh API key atau rahasia di skill; gunakan environment variable.
- Satu skill untuk satu topik agar mudah dipanggil.

## Troubleshooting

| Gejala | Penyebab umum | Perbaikan |
|---|---|---|
| Skill tidak muncul | Path salah | Pastikan `.helbicode/skills/<nama>/SKILL.md` |
| Deskripsi aneh / kosong | Frontmatter rusak | Pastikan `---` pembuka dan penutup ada |
| Skill global tertimpa | Nama sama | Ganti nama atau hapus salah satu |
| Isi tidak dipakai | Agent tidak memanggil tool | Sebut nama skill di prompt |

## Keamanan

Skill adalah instruksi yang dipercaya agent. Hanya tambahkan skill dari sumber yang kamu percaya; skill berbahaya dapat menyuruh agent menjalankan perintah merusak.
