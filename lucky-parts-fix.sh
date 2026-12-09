#!/bin/sh
# lucky-parts-fix.sh
# Lucky gift: semua kemenangan dipecah dari daftar klip, supaya x5 ke atas ikut beranimasi.
# Jalankan sekali di VPS. Aman diulang.
set -e

APP=appgo-appgo-app-1
RAW=https://raw.githubusercontent.com/developerex100-ctrl/yh-modules-pub/HEAD/lucky-gift-parts.php

echo "1/5 unduh berkas"
curl -fsSL -o /tmp/LuckyGift.new.php "$RAW"
wc -c < /tmp/LuckyGift.new.php

echo "2/5 cari lokasi di container"
F=$(docker exec "$APP" sh -lc 'find / -name LuckyGift.php -path "*app/Lucky/*" 2>/dev/null | head -1')
[ -z "$F" ] && { echo "LuckyGift.php tidak ketemu di container"; exit 1; }
echo "   $F"

echo "3/5 cadangkan"
docker cp "$APP:$F" /tmp/LuckyGift.php.bak
echo "   cadangan: /tmp/LuckyGift.php.bak"

echo "4/5 pasang dan cek sintaks"
docker cp /tmp/LuckyGift.new.php "$APP:$F"
docker exec "$APP" php -l "$F"

echo "5/5 mulai ulang app"
docker restart "$APP" >/dev/null
sleep 4
echo -n "sisa cabang lama: "
docker exec "$APP" sh -lc "grep -c 'total > 50000' $F || true"
echo "selesai. 0 = cabang lama sudah hilang."
