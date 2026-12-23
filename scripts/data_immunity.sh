#!/usr/bin/env bash
# Uji Data Immunity: data reservasi tetap utuh setelah SEMUA kontainer backend dihapus paksa.
#   bash scripts/data_immunity.sh
#   APP_PORT=8088 bash scripts/data_immunity.sh
set -euo pipefail
cd "$(dirname "$0")/.."
API="http://localhost:${APP_PORT:-8080}/api"
REPLICAS="${REPLICAS:-2}"

echo "== 1. Buat reservasi penanda =="
MARK="DataImmunity-$(date +%H%M%S)"
HOUR=$((RANDOM % 10 + 8))
curl -s -X POST "$API/reservations" -H 'Content-Type: application/json' -d "{
  \"room_id\": 1, \"booker_name\": \"$MARK\", \"date\": \"2098-12-$(printf '%02d' $((RANDOM % 28 + 1)))\",
  \"start_time\": \"$(printf '%02d' $HOUR):00\", \"end_time\": \"$(printf '%02d' $((HOUR + 1))):00\",
  \"purpose\": \"uji data immunity\"}"
echo

echo "== 2. Jumlah reservasi SEBELUM =="
BEFORE=$(curl -s "$API/reservations" | grep -o '"id"' | wc -l)
echo "total: $BEFORE"

echo "== 3. Hapus paksa semua kontainer backend (docker rm -f) =="
docker compose ps -q backend | xargs docker rm -f
docker compose ps

echo "== 4. Bangun ulang backend ($REPLICAS replika) =="
docker compose up -d --scale backend="$REPLICAS"
for i in $(seq 1 40); do
  curl -sf "$API/health" >/dev/null && break
  sleep 2
done

echo "== 5. Jumlah reservasi SESUDAH =="
AFTER=$(curl -s "$API/reservations" | grep -o '"id"' | wc -l)
echo "total: $AFTER"
curl -s "$API/reservations" | grep -o "\"booker_name\": *\"$MARK\"" && echo "Reservasi penanda $MARK masih ada"

echo "== 6. Isi Named Volume room-reservation-data =="
docker run --rm -v room-reservation-data:/data alpine ls -la /data

if [ "$BEFORE" = "$AFTER" ]; then
  echo "LULUS: data utuh ($BEFORE -> $AFTER) setelah docker rm -f"
else
  echo "GAGAL: jumlah data berubah ($BEFORE -> $AFTER)"; exit 1
fi
