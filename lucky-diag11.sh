#!/bin/sh
# lucky-diag11.sh  (hanya membaca) - tiga baris saja
APP=appgo-appgo-app-1
docker exec "$APP" php artisan tinker --execute='$t="f_lucky_cashback_rounds"; foreach(DB::table($t)->select("number")->selectRaw("count(*) as c")->selectRaw("sum(case when drawn_multiplier > 0 then 1 else 0 end) as d")->selectRaw("sum(case when multiplier > 0 then 1 else 0 end) as m")->selectRaw("max(drawn_multiplier) as top")->groupBy("number")->orderBy("number")->get() as $g){ echo "JML ".$g->number.": kirim=".$g->c." undian_kena=".$g->d." dibayar=".$g->m." tertinggi=".$g->top."\n"; }'
