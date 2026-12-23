# Alur Kerja Kelompok

## Pembagian folder

| Folder / berkas | Penanggung jawab | Branch |
|---|---|---|
| `docker-compose.yml`, `nginx/`, `tests/`, `scripts/`, `README.md` | Hatta (`@flakesss`) | `feature/infra` |
| `backend/` | Fakhri (`@zepunnn`) | `feature/backend` |
| `frontend/` | Alifia (`@alifiaanjelita49-jpg`) | `feature/frontend` |
| `Jenkinsfile`, `jenkins/` | Edric (`@cird-v`) | `feature/jenkins` |

## Langkah

```bash
git clone https://github.com/flakesss/uas-reservasi-ruang.git
cd uas-reservasi-ruang
git checkout -b feature/<bagian>
# ... kerjakan bagian sendiri ...
git add <berkas-bagian-sendiri>
git commit -m "backend: tambah endpoint POST /reservations"
git push -u origin feature/<bagian>
```

Lalu buka Pull Request ke `main`. Setelah di-merge, Jenkins otomatis deploy.

## Aturan

- Commit dari akun GitHub **masing-masing** (riwayat commit tiap anggota dinilai).
  Cek identitas: `git config user.name` dan `git config user.email`.
- Pesan commit diawali nama bagian: `backend:`, `frontend:`, `infra:`, `jenkins:`, `docs:`.
- Jangan mengubah folder anggota lain tanpa bilang di grup.
- Sebelum push, tes lokal: `docker compose up -d --build --scale backend=2` lalu buka `http://localhost:8080`.
