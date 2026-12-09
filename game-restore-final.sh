#!/bin/sh
# Mengembalikan total: Greedy dan Crazy Fruit kembali ke berkas asli,
# semua tambalan skala dibuang, fit.html dihapus, dan alamat all_games dikembalikan.
C=appgo-appgo-app-1
for g in greedy crazyfruit; do
  F="/app/public/mini-game/$g/index.html"
  docker exec $C sh -c "if [ -f $F.bak ]; then cp $F.bak $F; echo '$g: index.html asli dipulihkan'; else echo '$g: .bak tidak ada'; fi"
  docker exec $C sh -c "rm -f /app/public/mini-game/$g/fit.html; chown www-data:www-data $F; chmod 644 $F"
done
docker exec $C php artisan tinker --execute="
DB::table('all_games')->where('id',12)->update(['url'=>'https://api.yahllaachat.my.id/mini-game/greedy/index.html']);
DB::table('all_games')->where('id',13)->update(['url'=>'https://api.yahllaachat.my.id/mini-game/crazyfruit/index.html']);
foreach(DB::table('all_games')->whereIn('id',[11,12,13])->get(['id','name','url']) as \$r){echo \$r->id.' '.\$r->name.' '.\$r->url.PHP_EOL;}
" 2>&1 | tail -5
echo "== sisa tambalan (harus 0)"
for g in greedy crazyfruit; do docker exec $C sh -c "grep -c 'gk5\|gk4\|gk3\|gkfit\|gk-frame' /app/public/mini-game/$g/index.html | sed 's/^/$g: /'"; done
echo "== ukuran berkas"
for g in greedy crazyfruit; do docker exec $C sh -c "wc -c /app/public/mini-game/$g/index.html | sed 's/^/$g /'"; done
echo SELESAI
