# CI/CD Jenkins — Edric Wijaya

Penanggung jawab: **Edric** (`@cird-v`). Branch kerja: `feature/jenkins`.
Berkas utama: `Jenkinsfile` di root repo (folder ini untuk catatan & screenshot).

## Stage wajib (minimal 4)

| Stage | Perintah inti | Kriteria |
|---|---|---|
| 1. Checkout SCM | `checkout scm` | Kode terbaru ditarik otomatis saat push ke `main` |
| 2. Syntax & Integrity Test | `python3 -m py_compile backend/*.py`, unit test, `docker compose config --quiet` | Pipeline berhenti jika error |
| 3. Build & Scale Deploy | `docker compose up -d --build --scale backend=2` | Minimal 2 replika backend jalan |
| 4. Health Check Verification | `curl -f http://host.docker.internal:${APP_PORT}/api/health` | Sistem aktif via Nginx |

## Catatan teknis

- Dari dalam kontainer Jenkins, `localhost` = kontainer Jenkins sendiri → gunakan `host.docker.internal`.
- Port 8080 di laptop Hatta terpakai → set `APP_PORT=8088` di `environment {}` Jenkinsfile bila deploy di sana.
- Jangan pakai `docker compose down -v` (menghapus Named Volume `room-reservation-data`).

## Checklist

- [ ] `Jenkinsfile` 4 stage
- [ ] Credential PAT GitHub di Jenkins
- [ ] Trigger `githubPush()` + GitHub Webhook ke `https://<url-publik>/github-webhook/` (ngrok bila Jenkins lokal)
- [ ] Bukti build otomatis "Started by GitHub push" (screenshot di folder ini)
- [ ] Isi bagian **CI/CD Jenkins** di README utama
