#!/bin/sh
# Rincian putaran lucky cashback terakhir: harga, jumlah, penerima, biaya, multiplier, menang.
C=appgo-appgo-app-1
docker exec $C php artisan tinker --execute="
foreach (DB::table('f_lucky_cashback__rounds')->orderByDesc('id')->limit(6)->get() as \$r) {
  echo 'id '.\$r->id.' | harga '.\$r->gift_price.' | qty '.\$r->number.' | penerima '.\$r->receivers_count.' | biaya '.\$r->cost.' | x'.\$r->multiplier.' | menang '.\$r->win.PHP_EOL;
}" 2>/dev/null
