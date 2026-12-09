#!/bin/sh
# lucky-diag12.sh  (hanya membaca) - nama tabel dideteksi sendiri
APP=appgo-appgo-app-1
docker exec "$APP" php artisan tinker --execute='$t=null; foreach(DB::select("show tables") as $x){ $n=array_values((array)$x)[0]; if(stripos($n,"cashback")!==false && stripos($n,"round")!==false) $t=$n; } echo "tabel=".$t."\n"; if(!$t){ exit; } foreach(DB::table($t)->select("number")->selectRaw("count(*) as c")->selectRaw("sum(case when drawn_multiplier>0 then 1 else 0 end) as d")->selectRaw("sum(case when multiplier>0 then 1 else 0 end) as m")->groupBy("number")->orderBy("number")->get() as $g){ echo "JML ".$g->number." kirim=".$g->c." undian=".$g->d." bayar=".$g->m."\n"; }'
