#!/bin/sh
# lucky-diag9.sh  (hanya membaca) - keluaran pendek
APP=appgo-appgo-app-1
S=/app/Modules/LuckyCashback/Services/LuckyCashbackRoundService.php

echo "== A. pool modul cashback =="
docker exec "$APP" php artisan tinker --execute='$p=null; foreach(DB::select("show tables") as $x){$n=array_values((array)$x)[0]; if(stripos($n,"cashback")!==false && stripos($n,"pool")!==false)$p=$n;} echo "pool_table=".$p."\n"; if($p){ echo json_encode(DB::table($p)->first())."\n"; }'

echo
echo "== B. baris undian di service =="
docker exec "$APP" sh -lc "grep -n 'payable\|drawn\|win\|number' $S | tail -22"

echo
echo "== C. CashbackSplit =="
docker exec "$APP" sh -lc "sed -n '1,70p' /app/Modules/LuckyCashback/Support/CashbackSplit.php"
