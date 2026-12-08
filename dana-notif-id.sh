#!/bin/sh
set -e
C=appgo-appgo-app-1
docker exec $C sh -c 'ls -d /app/lang >/dev/null 2>&1 && echo /app/lang || echo /app/resources/lang' > /tmp/basepath
BASE=$(cat /tmp/basepath)
echo "folder bahasa: $BASE"
docker exec $C sh -c "mkdir -p $BASE/vendor/paymentgateways/id"
cat > /tmp/api_id.php <<'PHP'
<?php
return [
    'got_coin' => 'Selamat :name! :coins :unit sudah masuk ke akunmu dari :admin',
];
PHP
docker cp /tmp/api_id.php $C:$BASE/vendor/paymentgateways/id/api.php
docker exec $C sh -c "php -l $BASE/vendor/paymentgateways/id/api.php"
docker exec $C php artisan optimize:clear
docker exec $C php artisan octane:reload
docker exec $C php artisan tinker --execute="echo 'ID: '.__('paymentgateways::api.got_coin', ['coins'=>3000000,'name'=>'test','admin'=>'DANA','unit'=>'coins'], 'id').PHP_EOL; echo 'EN: '.__('paymentgateways::api.got_coin', ['coins'=>3000000,'name'=>'test','admin'=>'DANA','unit'=>'coins'], 'en').PHP_EOL;"
echo SELESAI
