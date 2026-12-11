# QuizLab V6.0 — Ultimate Gamification Edition

**Tagline:** LEARN. PROGRESS. COMPETE. EVOLVE.

Aplikasi pembelajaran web mobile-first untuk kelas 1–6 dengan bank soal 960 item, materi, Practice Mode, Exam Mode, review, XP, level, coins, skill tree lokal, quest, achievement, inventory kosmetik, season progress, analytics, backup/restore, dan PWA.

## Bank soal yang disertakan

- 6 kelas × 4 mata pelajaran × 40 soal = **960 soal**.
- Setiap kombinasi kelas–mata pelajaran berisi 20 pilihan ganda, 10 benar/salah, dan 10 matching pairs.
- Total: 480 pilihan ganda, 240 benar/salah, 240 matching.
- Mata pelajaran: Matematika, Bahasa Indonesia, IPAS, Pendidikan Pancasila.
- Laporan distribusi: `BANK_SOAL_REPORT.json`.

> Catatan kualitas konten: bank ini merupakan set awal 960 soal dengan penjelasan singkat. Lakukan peninjauan guru/kurikulum sebelum digunakan sebagai penilaian resmi. Pertanyaan Matematika, khususnya materi yang lintas jenjang, perlu ditinjau agar sesuai urutan kurikulum sekolah.

## Jalankan lokal

Jangan membuka `index.html` sebagai `file://` karena browser dapat memblokir pemuatan JSON. Jalankan melalui server HTTP.

Contoh dengan Python:

```bash
python -m http.server 8000
```

Lalu buka `http://localhost:8000` di browser.

Contoh dengan Termux:

```bash
pkg update
pkg install python
cd /path/ke/QuizLab-V6.0
python -m http.server 8000
```

Buka alamat `http://127.0.0.1:8000`.

## Deploy ke GitHub Pages

1. Buat repository baru atau gunakan repository proyek QuizLab yang memang ingin diganti.
2. Upload **isi folder** `QuizLab-V6.0` ke root repository. Pastikan `index.html`, `manifest.json`, `sw.js`, folder `css`, `js`, `assets`, dan `supabase` berada di root yang sama seperti struktur ZIP.
3. Buka Settings → Pages.
4. Pilih Deploy from a branch, branch `main`, folder `/ (root)`, lalu Save.
5. Tunggu proses deployment selesai, kemudian buka alamat GitHub Pages.
6. Bila halaman putih, periksa DevTools/console dan pastikan `./js/data/questions.json`, `./js/data/materials.json`, CSS, dan semua modul tidak 404.

## Instal sebagai PWA

1. Buka URL HTTPS GitHub Pages dari Chrome Android.
2. Pilih menu browser → Install app / Add to Home screen.
3. Pastikan ikon QuizLab tampil. File `manifest.json`, ikon 192/512, dan service worker sudah tersedia.

Proyek ini adalah PWA/web app, **bukan APK Android**. APK perlu proses packaging terpisah menggunakan layanan pembungkus PWA/Android dan proses penandatanganan yang sesuai.

## Penyimpanan dan fitur aktif

Fitur yang dapat berjalan langsung tanpa backend:
- Pilih kelas dan mapel sebelum soal ditampilkan.
- Practice Mode (10 soal) dan Exam Mode (20 soal, timer 15 menit).
- Pilihan ganda, benar/salah, matching pairs, navigasi, flag, penilaian, pembahasan, dan pengulangan.
- Materi ringkas (72 entri), progress lokal, XP/level, coins, skill XP, quest lokal, achievement, shop kosmetik lokal, inventory, season/battle-pass progress lokal, statistik, profil, backup/restore.
- PWA cache statis dan cache data awal untuk penggunaan offline setelah instalasi/cache berhasil.

Data progres disimpan di Local Storage browser pada perangkat tersebut. Hapus data browser dapat menghapus progres; gunakan backup JSON secara berkala.

## Fitur yang belum aktif (butuh backend)

Supabase Auth/sinkronisasi akun, online leaderboard, data sosial, quiz battle multiplayer, tim, validasi skor server, transaksi XP/Coins yang aman, notifikasi server, AI Tutor, AI Question Generator, dan admin panel produksi memerlukan konfigurasi Supabase, Edge Functions, otorisasi server, dan pengujian keamanan. UI memberi label fitur online sebagai perlu backend; template function saat ini mengembalikan status 501 secara sengaja dan **tidak boleh dianggap sebagai fitur aktif**.

## Setup Supabase

1. Buat project Supabase.
2. Jalankan `supabase/schema.sql` pada SQL Editor setelah ditinjau.
3. Audit seluruh RLS policy sebelum memasukkan data pengguna sesungguhnya. Schema ini adalah fondasi awal; kebijakan friend/group/battle/admin belum lengkap untuk produksi.
4. Buat Auth providers dan alur registrasi/login.
5. Implementasikan Edge Functions + transaksi database atomik untuk reward, XP, coin, quiz result, battle score, streak, serta idempotency/rate-limit.
6. Masukkan Supabase URL dan publishable/anon key ke konfigurasi frontend setelah RLS dan policies siap. **Jangan pernah memasukkan `service_role`/secret key ke file browser.**
7. Implementasikan AI melalui backend saja, dengan batas penggunaan dan grounding materi sesuai kelas.

File `js/services/supabase.js` masih placeholder. Aplikasi tidak berpura-pura sudah login/sinkronisasi sebelum konfigurasi selesai.

## Struktur penting

```text
index.html
manifest.json
sw.js
css/style.css
js/app.js
js/core/store.js
js/modules/gamification.js
js/modules/quiz-engine.js
js/data/questions.json
js/data/materials.json
js/services/supabase.js
assets/icons/icon-192.png
assets/icons/icon-512.png
supabase/schema.sql
supabase/functions/...
```

## Pengembangan lanjutan

- Tambahkan halaman Auth + sinkronisasi setelah Supabase disiapkan.
- Implementasikan RPC transaksional untuk reward dan hasil kuis (idempotency key, batas percobaan, validasi waktu, validasi jawaban di server).
- Lengkapi friend/group/battle RLS dan moderasi sebelum membuka interaksi pengguna.
- Tambahkan admin panel dengan role server-side; jangan mengandalkan tombol tersembunyi di frontend.
- Perluas pengujian aksesibilitas, kurikulum, browser, offline sync, dan beban data.

## Credits

QuizLab V6.0 · Dibuat Oleh Luthfi.
