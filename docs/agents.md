# Multi-agent & `/agents`

Helbi Code dapat berjalan sebagai satu agent (paling hemat) atau pipeline multi-agent berurutan.

## Command

| Command | Aksi |
|---|---|
| `/agents` | Picker mode (single / multi / auto) |
| `/agents off` | Mode single: 1 agent, tanpa planner |
| `/agents on` | Mode multi: planner membuat pipeline berurutan |
| `/agents auto` | Planner memilih single/multi menurut tugas |
| `/agents status` | Tampilkan mode aktif |

Mode disimpan di `.helbicode/config.json` (`"mode"`) sehingga bertahan setelah restart. Di lobby, `/agents` memutar mode single → multi → auto.

## Perilaku mode

- **single** — agent tunggal, tanpa panggilan planner. Paling hemat token.
- **multi** — planner membuat 2–6 langkah dengan nama agent (proton, neutron, electron, photon, quark, gluon, …), lalu dijalankan **berurutan** (bukan paralel) agar aman terhadap RPM dan konflik file. QC berjalan terakhir.
- **auto** — heuristik lokal memeriksa permintaan; frasa seperti “semua subfolder/fitur”, “setiap folder”, atau banyak path memicu multi. Selain itu single.

## Hemat token

- Planner hanya mengembalikan JSON ringkas.
- Worker hanya menerima tugasnya + **handoff terakhir** (≤2 KB), bukan seluruh riwayat.
- Worker multi-agen berjalan tanpa batas turn/continuation (powerful mode); hentikan manual dengan `Esc` bila perlu. Mode single tetap memakai batas default.
- Token budget default 400k per pipeline dibagi ke worker, tetapi bersifat **lunak**: bila terlampaui, agen merangkum konteks lama dan tetap melanjutkan. Pipeline tidak dihentikan.
- Output mentah planner (JSON rencana dan reasoning-nya) tidak ditampilkan ke chat; hanya panel sub-agen dan catatan singkat yang terlihat.
- QC menerima ringkasan, bukan transkrip penuh.

## Panel sub-agen

Saat mode multi/auto berjalan, panel kecil di atas kolom input menampilkan semua sub-agen dari rencana planner beserta deskripsi tugasnya dan statusnya: `antre`, `jalan`, `selesai`, atau `gagal`, plus hitungan selesai. Panel hilang setelah run selesai.

## Melanjutkan pipeline

- Rencana dan progres disimpan di `.helbicode/pipeline.json` setelah planner selesai dan setiap langkah yang berhasil.
- Jika run berhenti (error, `Esc`, atau koneksi putus) setelah 3/4 langkah, prompt seperti `lanjutkan` / `continue` akan **melanjutkan sisa langkah** tanpa memanggil planner lagi. QC juga dilanjutkan hanya jika belum selesai.
- Prompt baru yang bukan lanjutan akan menyusun rencana baru dan menimpa state lama.
- `pipeline.json` dihapus otomatis setelah semua langkah dan QC selesai.
- Jika planner tidak mengembalikan JSON yang valid, Helbi Code memakai rencana satu langkah (dengan catatan di chat) alih-alih gagal.

## Batasan saat ini

- Pipeline berjalan berurutan; belum ada eksekusi paralel.
- Nama agent bersifat label (role tetap frontend/backend/database/devops).
- `/agents` mengubah mode untuk prompt berikutnya; run yang sedang aktif tidak dihentikan.
