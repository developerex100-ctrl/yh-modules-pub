#!/bin/sh
# lucky-diag6.sh  (hanya membaca)
APP=appgo-appgo-app-1
D=/app/Modules/LuckyCashback

echo "== A. sisa LuckyCashbackRoundService =="
docker exec "$APP" sh -lc "tail -c +7001 $D/Services/LuckyCashbackRoundService.php"

echo
echo "== B. CashbackSplit =="
docker exec "$APP" sh -lc "cat $D/Support/CashbackSplit.php"

echo
echo "== C. defaults =="
docker exec "$APP" sh -lc "cat $D/Config/defaults.php"
