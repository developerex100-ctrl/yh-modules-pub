#!/bin/sh
# lucky-diag4.sh  (hanya membaca)
APP=appgo-appgo-app-1
D=/app/Modules/LuckyCashback

echo "== A. modul lama masih hidup? =="
docker exec "$APP" php artisan tinker --execute='foreach(DB::table("configs")->whereIn("name",["lucky_gift_ids","lucky_gift_active"])->get() as $c){ echo $c->name."=".$c->value."\n"; }'

echo "== B. tabel yang ada kata lucky =="
docker exec "$APP" php artisan tinker --execute='foreach(DB::select("show tables") as $t){ $n=array_values((array)$t)[0]; if(stripos($n,"lucky")!==false) echo $n."\n"; }'

echo "== C. berkas modul cashback =="
docker exec "$APP" sh -lc "find $D -name '*.php' | sed 's|$D/||' | head -40"

echo "== D. fungsi payable =="
docker exec "$APP" sh -lc "sed -n '168,200p' $D/Support/CashbackCurve.php"

echo "== E. cara hitung cost dan win =="
docker exec "$APP" sh -lc "grep -rn 'cost\|units\|num' $D/Services/*.php 2>/dev/null | head -30"
