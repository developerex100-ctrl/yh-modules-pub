#!/bin/sh
# Kembalikan kurva lucky cashback ke setelan awal.
C=appgo-appgo-app-1
curl -fsSL -o /tmp/lk-restore.php https://raw.githubusercontent.com/developerex100-ctrl/yh-modules-pub/main/lk-restore.php || { echo "gagal ambil lk-restore.php"; exit 1; }
docker cp /tmp/lk-restore.php "$C:/app/lk-restore.php"
docker exec $C php artisan tinker --execute="require '/app/lk-restore.php';"
docker exec $C php artisan optimize:clear >/dev/null 2>&1 && echo "cache dibersihkan"
echo SELESAI
