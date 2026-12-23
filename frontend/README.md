# Frontend UI — Alifia Anjelita

Penanggung jawab folder ini: **Alifia** (`@alifiaanjelita49-jpg`). Branch kerja: `feature/frontend`.

## Berkas yang dibuat di folder ini

| Berkas | Isi |
|---|---|
| `index.html` | Halaman utama |
| `style.css` | Tampilan |
| `app.js` | Logika Vanilla JS dengan `fetch()` (tanpa framework) |

Semua berkas di folder ini otomatis di-COPY ke image Nginx (`nginx/Dockerfile`) dan disajikan di
`http://localhost:8080/`. Setelah mengubah berkas, jalankan `docker compose up -d --build nginx`.

## Aturan

- Panggil API dengan path relatif berprefix `/api`, contoh `fetch('/api/rooms')` — jangan pakai
  `http://localhost:5000` (backend tidak punya port host).
- Baca header `X-Handled-By` dari setiap respons: `res.headers.get('X-Handled-By')`.

## Checklist

- [ ] Daftar ruang (`GET /api/rooms`): nama, jenis (rapat/studio), kapasitas
- [ ] Form reservasi: ruang, nama pemesan, tanggal, jam mulai, jam selesai, keperluan (`POST /api/reservations`)
- [ ] Tabel reservasi (`GET /api/reservations`) + filter ruang/tanggal
- [ ] Edit reservasi & ubah status (`PUT /api/reservations/{id}`)
- [ ] Hapus reservasi (`DELETE /api/reservations/{id}`)
- [ ] Tampilkan pesan error dari API, terutama `409` "jadwal bentrok" dan `400` validasi
- [ ] Badge "Dilayani oleh: <X-Handled-By>" yang berubah setiap request (bukti load balancing di video)
- [ ] Tampilan rapi & responsif

Kontrak lengkap: lihat bagian **Kontrak API** di [README utama](../README.md#kontrak-api).
