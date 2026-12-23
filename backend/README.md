# Backend REST API — Fakhri Muhammad Al Hisyam

Penanggung jawab folder ini: **Fakhri** (`@zepunnn`). Branch kerja: `feature/backend`.

## Berkas yang dibuat di folder ini

| Berkas | Isi |
|---|---|
| `app.py` | Flask REST API |
| `requirements.txt` | Dependensi Python (mis. `flask`) |
| `Dockerfile` | Image berbasis `python:3.x-slim` (wajib ada `python`, dipakai healthcheck Compose) |
| `tests/` | Unit test (dipakai Jenkins Stage 2) |

## Aturan yang sudah dipakai infrastruktur (jangan diubah tanpa diskusi)

- Listen di `0.0.0.0`, port dari env `PORT` (default `5000`).
- Database SQLite di path env `DB_PATH` (default `/data/reservations.db`) → Named Volume `room-reservation-data`.
- Path **tanpa** prefix `/api` (Nginx yang membuang prefix: `/api/rooms` → `/rooms`).
- Setiap respons JSON berisi `container_id` (`socket.gethostname()`) dan header `X-Container-Id: <hostname>`
  (diteruskan Nginx sebagai `X-Handled-By`).
- Respons `POST /reservations` berisi id reservasi baru di `data.id` (dipakai stress test k6).
- Seed minimal 4 ruang dengan id `1`–`4` (dipakai stress test k6).

## Checklist

- [ ] `GET /health` → `200 {"status":"ok","container_id":...}`
- [ ] `GET /rooms` (ruang rapat & studio: id, name, type, capacity)
- [ ] `GET /reservations` (+ filter opsional `?room_id=&date=`), `GET /reservations/{id}`
- [ ] `POST /reservations` → `201`
- [ ] `PUT /reservations/{id}` (ubah data / status `Pending → Confirmed → Selesai` atau `Dibatalkan`)
- [ ] `DELETE /reservations/{id}` → `200`
- [ ] Validasi input → `400` (field wajib, format `YYYY-MM-DD` / `HH:MM`, `start_time < end_time`)
- [ ] `room_id` / reservasi tidak ada → `404`
- [ ] Cek bentrok jadwal → `409`: ruang sama, tanggal sama, `start < end_lama AND end > start_lama`
- [ ] Cek bentrok + insert dalam **satu transaksi** (`BEGIN IMMEDIATE`) agar replika berbeda tidak bisa
      lolos bersamaan
- [ ] Unit test di `tests/`

Kontrak lengkap: lihat bagian **Kontrak API** di [README utama](../README.md#kontrak-api).
