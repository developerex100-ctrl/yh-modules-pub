#!/bin/sh
set -e
C=appgo-appgo-app-1
docker exec $C sh -c 'ls -d /app/lang >/dev/null 2>&1 && echo /app/lang || echo /app/resources/lang' > /tmp/basepath
BASE=$(cat /tmp/basepath)
echo "folder bahasa: $BASE"
if [ -f "/tmp/en_dummy" ]; then :; fi
docker exec $C sh -c "test -f $BASE/id.json || cp $BASE/en.json $BASE/id.json; ls -l $BASE/id.json"
docker cp /tmp/pub2/lang_id.php $C:/tmp/lang_id.php
docker exec $C php artisan tinker --execute="require '/tmp/lang_id.php';"
docker exec $C php artisan optimize:clear
docker exec $C php artisan octane:reload
echo SELESAI
