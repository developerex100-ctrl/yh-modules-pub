#!/bin/sh
# lucky-diag5.sh  (hanya membaca)
APP=appgo-appgo-app-1
D=/app/Modules/LuckyCashback

echo "== A. berkas modul + ukuran =="
docker exec "$APP" sh -lc "find $D -name '*.php' -printf '%s %p\n' 2>/dev/null | sort -rn | head -20"

echo
echo "== B. berkas yang memutuskan kemenangan =="
F=$(docker exec "$APP" sh -lc "grep -rln 'multiplier' $D --include=*.php | xargs -r ls -S 2>/dev/null | head -1" | tr -d '\r')
echo "file: $F"
docker exec "$APP" sh -lc "cat $F" | head -c 7000
