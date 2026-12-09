#!/bin/sh
# lucky-diag15.sh  (hanya membaca) - bandingkan ronde jumlah besar dan jumlah 1
APP=appgo-appgo-app-1
docker exec "$APP" php artisan tinker --execute='$t="f_lucky_cashback__rounds"; echo "id jml harga biaya pool_in undian bayar menang dasar\n"; foreach(DB::table($t)->where("number",">=",5)->orderByDesc("id")->limit(5)->get(["id","number","gift_price","cost","pool_in","drawn_multiplier","multiplier","win","base_win"]) as $r){ $a=(array)$r; echo implode(" ",$a)."\n"; } echo "--\n"; foreach(DB::table($t)->where("number",1)->orderByDesc("id")->limit(3)->get(["id","number","gift_price","cost","pool_in","drawn_multiplier","multiplier","win","base_win"]) as $r){ $a=(array)$r; echo implode(" ",$a)."\n"; }'
