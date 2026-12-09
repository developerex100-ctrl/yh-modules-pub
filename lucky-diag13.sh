#!/bin/sh
# lucky-diag13.sh  (hanya membaca) - setelan + jalur kode
APP=appgo-appgo-app-1

echo "== A. setelan modul =="
docker exec "$APP" php artisan tinker --execute='echo json_encode(Modules\LuckyCashback\Support\LuckyCashbackSettings::all(), JSON_PRETTY_PRINT)."\n";'

echo
echo "== B. siapa yang menulis ronde =="
docker exec "$APP" sh -lc "grep -rn 'LuckyCashbackRound::create\|->pick(\|->play(\|->affordable(' /app/Modules/LuckyCashback --include=*.php | head -15"

echo
echo "== C. apakah ada batas jumlah =="
docker exec "$APP" sh -lc "grep -rn 'number' /app/Modules/LuckyCashback/Http/Controllers/Api/LuckyCashbackController.php | head -15"
