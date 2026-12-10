#!/bin/sh
# Biaya dan menang pada putaran lucky cashback: bukti dan rumusnya.
C=appgo-appgo-app-1
run() { docker exec $C php artisan tinker --execute="$1" 2>/dev/null; }

echo "== 1. enam putaran terakhir =="
run "foreach (DB::table('f_lucky_cashback__rounds')->orderByDesc('id')->limit(6)->get() as \$r) echo 'id '.\$r->id.' | harga '.\$r->gift_price.' | qty '.\$r->number.' | penerima '.\$r->receivers_count.' | biaya '.\$r->cost.' | x'.\$r->multiplier.' | menang '.\$r->win.PHP_EOL;"

echo "== 2. rumus biaya dan menang =="
docker exec $C sh -c "grep -n 'cost\|receivers\|win' /app/Modules/LuckyCashback/Support/CashbackSplit.php | head -18"
