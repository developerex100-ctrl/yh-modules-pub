#!/bin/sh
# Bobot, dasar, dan konstruktor CashbackCurve: bahan untuk menghitung peluang pasti.
C=appgo-appgo-app-1
F=/app/Modules/LuckyCashback/Support/CashbackCurve.php
echo "== 1. yang membuat kurva =="
docker exec $C sh -c "grep -rn 'new CashbackCurve\|CashbackCurve::make\|CashbackCurve(' /app/Modules/LuckyCashback --include=*.php | grep -v 'Support/CashbackCurve.php' | head -3"
echo "== 2. konstruktor =="
docker exec $C sh -c "sed -n '/function __construct/,/^    }/p' $F"
echo "== 3. weights() =="
docker exec $C sh -c "sed -n '/function weights/,/^    }/p' $F"
echo "== 4. baseAverage() =="
docker exec $C sh -c "sed -n '/function baseAverage/,/^    }/p' $F"
