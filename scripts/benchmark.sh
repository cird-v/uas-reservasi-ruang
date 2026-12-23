#!/usr/bin/env bash
# Benchmark k6: 1 replika vs N replika backend.
#
#   bash scripts/benchmark.sh            # default 1 2 3 replika
#   bash scripts/benchmark.sh 1 3        # replika tertentu
#   PEAK_VU=80 bash scripts/benchmark.sh
#
# Hasil: results/k6_<N>_replika.json + tabel markdown di results/benchmark.md
set -euo pipefail
cd "$(dirname "$0")/.."

REPLICA_LIST=("$@")
[ ${#REPLICA_LIST[@]} -eq 0 ] && REPLICA_LIST=(1 2 3)
PEAK_VU="${PEAK_VU:-60}"
WRITE_RATIO="${WRITE_RATIO:-0.1}"
K6_IMAGE="${K6_IMAGE:-grafana/k6:1.0.0}"
mkdir -p results

# Git Bash di Windows: cegah konversi path /scripts -> C:/Program Files/Git/scripts
export MSYS_NO_PATHCONV=1

for N in "${REPLICA_LIST[@]}"; do
  echo "=============================================="
  echo " Scale backend = $N replika"
  echo "=============================================="
  docker compose up -d --build --scale backend="$N"

  echo "Menunggu $N replika healthy..."
  for i in $(seq 1 40); do
    healthy=$(docker compose ps backend --format '{{.Health}}' | grep -c '^healthy$' || true)
    [ "$healthy" -ge "$N" ] && break
    sleep 2
  done
  docker compose ps
  sleep 6   # beri waktu resolver Nginx (valid=5s) mendaftarkan replika baru

  docker run --rm --network app-net \
    -v "$PWD/tests:/scripts:ro" \
    -v "$PWD/results:/results" \
    -e REPLICAS="$N" -e PEAK_VU="$PEAK_VU" -e WRITE_RATIO="$WRITE_RATIO" \
    "$K6_IMAGE" run /scripts/stress_test.js || echo "(threshold k6 tidak terpenuhi untuk $N replika - tetap dicatat)"
done

python3 scripts/k6_table.py results 2>/dev/null || python scripts/k6_table.py results
