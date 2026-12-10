#!/bin/sh
# Isi setelan lucky cashback di settings.json.
C=appgo-appgo-app-1
echo "== 1. kunci lucky =="
docker exec $C php -r '$f="/app/storage/app/settings.json"; $d=json_decode((string)@file_get_contents($f), true); if(!is_array($d)){ echo "tidak terbaca".PHP_EOL; exit; } foreach($d as $k=>$v){ if(stripos((string)$k,"lucky")!==false){ echo $k." = ".substr(json_encode($v),0,420).PHP_EOL; } }'
echo "== 2. nama kunci lain =="
docker exec $C php -r '$f="/app/storage/app/settings.json"; $d=json_decode((string)@file_get_contents($f), true); echo implode(", ", array_slice(array_keys((array)$d),0,20)).PHP_EOL;'
