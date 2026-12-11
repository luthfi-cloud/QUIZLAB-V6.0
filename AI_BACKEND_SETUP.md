# Integrasi AI yang aman (server-side)

QuizLab frontend tidak boleh menyimpan provider API secret. Untuk mengaktifkan AI Tutor, ringkasan, pembuatan soal, atau rekomendasi:

1. Buat endpoint server/Edge Function yang memeriksa autentikasi dan membatasi jumlah permintaan.
2. Simpan API key provider hanya pada environment secret di server.
3. Validasi input, kelas, mata pelajaran, panjang prompt, dan output JSON di server.
4. Kembalikan hasil terstruktur yang tervalidasi ke browser.
5. Terapkan rate limit, logging minimal, dan kebijakan moderasi.

Contoh kontrak endpoint yang disarankan:

- `POST /functions/v1/quizlab-ai`
- Body: `{ "task": "tutor|explain|generate|summary", "grade": 6, "subject": "ipas", "question": "..." }`
- Response: `{ "ok": true, "answer": "..." }`

Endpoint belum dikonfigurasi pada paket ini. Jangan tempel API key ke `app.js`, `config.js`, atau file lain yang dipublikasikan melalui GitHub Pages.
