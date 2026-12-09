#!/bin/sh
# lucky-diag18.sh  (hanya membaca) - penentu terakhir
APP=appgo-appgo-app-1

echo "== A. kapan kemenangan terakhir =="
docker exec "$APP" php artisan tinker --execute='$t="f_lucky_cashback__rounds"; $w=DB::table($t)->where("multiplier",">",0)->orderByDesc("id")->first(["id","number","multiplier","created_at"]); echo "menang_terakhir: ".json_encode($w)."\n"; if($w){ echo "ronde_setelah: ".DB::table($t)->where("id",">",$w->id)->count()." undian_kena: ".DB::table($t)->where("id",">",$w->id)->where("drawn_multiplier",">",0)->count()."\n"; } echo "ronde_terakhir: ".json_encode(DB::table($t)->orderByDesc("id")->first(["id","created_at"]))."\n";'

echo
echo "== B. uji kurva 2000 kocokan =="
docker exec "$APP" php artisan tinker --execute='$c=Modules\LuckyCashback\Support\LuckyCashbackSettings::curve(Modules\LuckyCashback\Support\LuckyCashbackSettings::all()); $hit=0; for($i=0;$i<2000;$i++){ if($c->pick(random_int(0, Modules\LuckyCashback\Support\CashbackCurve::SCALE-1))>0){ $hit++; } } echo "kena ".$hit." dari 2000\n";'

echo
echo "== C. ada yang memaksa hasil kocokan? =="
docker exec "$APP" sh -lc "grep -rn 'roll =' /app/Modules/LuckyCashback /app/app --include=*.php 2>/dev/null | head -8"
