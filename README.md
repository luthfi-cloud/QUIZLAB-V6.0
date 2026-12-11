# QuizLab V6.0 — Flat Edition

**UI baru, struktur satu direktori, tanpa subfolder.** Semua file aplikasi berada langsung di direktori utama proyek. Tidak ada path `js/`, `css/`, `data/`, `core/`, `modules/`, atau `assets/`.

## Isi proyek

- `index.html` — halaman utama.
- `style.css` — UI responsif baru.
- `app.js` — aplikasi dan navigasi fitur.
- `store.js` — penyimpanan lokal, reset, ekspor, dan impor progres.
- `gamification.js` — level, skill tree, achievement, reward shop.
- `quiz-engine.js` — pengacakan soal, pilihan, pencocokan, dan penilaian.
- `questions.json` — bank 960 soal.
- `materials.json` — 72 ringkasan materi.
- `manifest.json`, `sw.js`, `icon-192.png`, `icon-512.png` — PWA.
- `BANK_SOAL_REPORT.json` — ringkasan distribusi soal.
- `supabase-schema.sql` — rancangan basis data fitur online.
- `AI_BACKEND_SETUP.md` — catatan integrasi AI yang aman.

## Distribusi bank soal

Terdapat 6 kelas × 4 mata pelajaran × 40 soal = 960 soal: 20 pilihan ganda, 10 benar/salah, dan 10 matching untuk setiap kombinasi kelas dan mata pelajaran. Materi pembelajaran berjumlah 72.

Bank soal merupakan bahan latihan edukatif. Tinjau kembali kesesuaiannya dengan kurikulum sekolah sebelum dipakai untuk penilaian resmi.

## Jalankan lokal di Termux

```bash
pkg update
pkg install python
cd ~/QuizLab-V6.0-Flat
python -m http.server 8000
```

Buka `http://127.0.0.1:8000` di browser. Jangan membuka `index.html` melalui `file://` karena browser dapat memblokir pemuatan JSON dan modul.

## Upload ke GitHub Pages

Ekstrak ZIP. Upload **semua isi ZIP** langsung ke root repositori (jangan membuat folder tambahan di dalam repositori). Pastikan file `index.html`, `app.js`, `style.css`, `questions.json`, `materials.json`, dan file pendukung terlihat sejajar pada halaman utama repositori. Aktifkan GitHub Pages dari branch `main`, folder `/ (root)`.

## Fitur yang berjalan lokal

Dashboard, Practice Mode, Exam Mode, timer ujian, 960 soal, tiga tipe soal, acak soal dan pilihan, review jawaban dan penjelasan, retry, mistake learning, materi, pencarian materi, bookmark, flashcards, learning path, adaptive suggestion berdasarkan hasil, XP, level, coins, skill tree, quests, achievements, inventory dan reward shop, season progress, streak, statistik, profil, tema UI, ukuran teks, reduced motion, ekspor/impor backup, dan PWA/offline cache.

## Fitur online

Login dan sinkronisasi lintas perangkat, leaderboard global, teman, grup belajar, quiz battle real-time, serta AI Tutor memerlukan proyek Supabase dan backend/Edge Functions yang dikonfigurasi. Proyek ini menyertakan rancangan skema dan panduan, tetapi tidak mengaku bahwa layanan online aktif tanpa konfigurasi. Jangan pernah memasukkan Supabase `service_role` key atau provider AI secret ke JavaScript browser.
