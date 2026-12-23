#!/usr/bin/env bash
# Bukti Round Robin: kirim beberapa request lewat Nginx, tampilkan header X-Handled-By.
#   bash scripts/lb_check.sh            # 12 request ke /api/health
#   APP_PORT=8088 bash scripts/lb_check.sh 20
set -euo pipefail
COUNT="${1:-12}"
URL="http://localhost:${APP_PORT:-8080}/api/health"

echo "Mengirim $COUNT request ke $URL"
for i in $(seq 1 "$COUNT"); do
  handled=$(curl -s -D - -o /dev/null "$URL" | tr -d '\r' | awk -F': ' 'tolower($1)=="x-handled-by"{print $2}' || true)
  [ -z "$handled" ] && handled="(gagal / tidak ada header)"
  printf "request %2d -> X-Handled-By: %s\n" "$i" "$handled"
  echo "$handled" >> /tmp/lb_check_$$.txt
done

echo
echo "Distribusi request per kontainer:"
sort /tmp/lb_check_$$.txt | uniq -c
rm -f /tmp/lb_check_$$.txt
