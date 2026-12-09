#!/bin/sh
# lucky-diag7.sh  (hanya membaca) - tabel milik modul cashback yang baru
APP=appgo-appgo-app-1

echo "== A. tabel lucky di database =="
docker exec "$APP" php artisan tinker --execute='foreach(DB::select("show tables") as $x){ $n=array_values((array)$x)[0]; if(stripos($n,"lucky")!==false) echo $n."\n"; }'

echo "== B. 8 ronde terakhir modul cashback =="
docker exec "$APP" php artisan tinker --execute='$t=null; foreach(DB::select("show tables") as $x){ $n=array_values((array)$x)[0]; if(stripos($n,"cashback")!==false && stripos($n,"round")!==false) $t=$n; } echo "table=".$t."\n"; if($t){ foreach(DB::table($t)->orderByDesc("id")->limit(8)->get() as $r){ echo json_encode($r)."\n"; } }'

echo "== C. pool dan setelan =="
docker exec "$APP" php artisan tinker --execute='$p=null; foreach(DB::select("show tables") as $x){ $n=array_values((array)$x)[0]; if(stripos($n,"cashback")!==false && stripos($n,"pool")!==false) $p=$n; } echo "pool_table=".$p."\n"; if($p){ echo json_encode(DB::table($p)->first())."\n"; } echo json_encode(Modules\LuckyCashback\Support\LuckyCashbackSettings::all())."\n";'
