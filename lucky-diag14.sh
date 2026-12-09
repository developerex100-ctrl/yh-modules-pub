#!/bin/sh
# lucky-diag14.sh  (hanya membaca) - kocokan dan kurva
APP=appgo-appgo-app-1
S=/app/Modules/LuckyCashback/Services/LuckyCashbackRoundService.php
C=/app/Modules/LuckyCashback/Support/CashbackCurve.php

echo "== A. rollOnce =="
docker exec "$APP" sh -lc "grep -n -A12 'function rollOnce' $S"

echo
echo "== B. pick =="
docker exec "$APP" sh -lc "grep -n -A14 'function pick' $C"

echo
echo "== C. chances =="
docker exec "$APP" sh -lc "grep -n -A16 'function chances' $C"

echo
echo "== D. penyimpanan hasil =="
docker exec "$APP" sh -lc "sed -n '155,172p' $S"
