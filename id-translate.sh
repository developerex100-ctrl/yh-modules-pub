#!/bin/sh
set -e
C=appgo-appgo-app-1
cd /tmp
curl -sLO https://raw.githubusercontent.com/developerex100-ctrl/yh-modules-pub/HEAD/id_translate.py
docker exec $C sh -c 'ls -d /app/lang >/dev/null 2>&1 && echo /app/lang || echo /app/resources/lang' > /tmp/basepath
BASE=$(cat /tmp/basepath)
echo "folder bahasa: $BASE"
docker cp $C:$BASE/en.json /tmp/en.json
python3 /tmp/id_translate.py
docker cp /tmp/id.json $C:$BASE/id.json
docker exec $C php artisan optimize:clear
docker exec $C php artisan octane:reload
echo "SELESAI. Cek panel Languages -> App texts -> Bahasa Indonesia."
