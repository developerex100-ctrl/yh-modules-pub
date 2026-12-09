#!/bin/sh
# lucky-diag16.sh  (hanya membaca) - jalur lain untuk kiriman besar
APP=appgo-appgo-app-1

echo "== A. rute api modul =="
docker exec "$APP" sh -lc "cat /app/Modules/LuckyCashback/Routes/api.php"

echo
echo "== B. penulis ronde di luar modul =="
docker exec "$APP" sh -lc "grep -rln 'LuckyCashbackRound\|lucky_cashback__rounds' /app/app /app/routes 2>/dev/null | head -10"

echo
echo "== C. tempat kiriman besar vs kecil =="
docker exec "$APP" php artisan tinker --execute='$t="f_lucky_cashback__rounds"; foreach(DB::table($t)->where("number",">=",5)->orderByDesc("id")->limit(3)->get(["id","number","place_kind","place_id","gift_id"]) as $r){ echo "besar ".implode(" ",(array)$r)."\n"; } foreach(DB::table($t)->where("number",1)->orderByDesc("id")->limit(3)->get(["id","number","place_kind","place_id","gift_id"]) as $r){ echo "kecil ".implode(" ",(array)$r)."\n"; }'
