#!/bin/sh
# lucky-diag10.sh  (hanya membaca) - potongan pendek
APP=appgo-appgo-app-1
S=/app/Modules/LuckyCashback/Services/LuckyCashbackRoundService.php
C=/app/Modules/LuckyCashback/Support/CashbackCurve.php

echo "== A. potongan undian (baris 118-150) =="
docker exec "$APP" sh -lc "sed -n '118,150p' $S"

echo
echo "== B. fungsi affordable (baris 166-200) =="
docker exec "$APP" sh -lc "sed -n '166,200p' $C"
