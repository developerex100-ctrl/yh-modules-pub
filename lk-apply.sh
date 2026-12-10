#!/bin/sh
# Pasang tiers baru lucky cashback lalu tampilkan peluangnya.
C=appgo-appgo-app-1
curl -fsSL -o /tmp/lk-apply.php https://raw.githubusercontent.com/developerex100-ctrl/yh-modules-pub/main/lk-apply.php || { echo "gagal ambil lk-apply.php"; exit 1; }
docker cp /tmp/lk-apply.php "$C:/app/lk-apply.php"
docker exec $C php artisan tinker --execute="require '/app/lk-apply.php';"
docker exec $C php artisan optimize:clear >/dev/null 2>&1 && echo "cache dibersihkan"
echo SELESAI
