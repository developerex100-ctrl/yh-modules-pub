#!/bin/sh
# Mencari alamat sebenarnya halaman mini game dan membandingkan dengan bikini.
C=appgo-appgo-app-1
echo "== rute yang memuat mini"
docker exec $C php artisan route:list 2>/dev/null | grep -i "mini\|game" | head -25
echo "== isi tabel all_games"
docker exec $C php artisan tinker --execute="
foreach(DB::select('SHOW COLUMNS FROM all_games') as \$c){echo \$c->Field.' ';}
echo PHP_EOL;
foreach(DB::table('all_games')->get() as \$r){echo json_encode(\$r, JSON_UNESCAPED_SLASHES|JSON_UNESCAPED_UNICODE).PHP_EOL;}
" 2>&1 | tail -20
echo "== uji alamat"
for u in /mini-game/greedy/ /mini-game/greedy/index.html /mini-game/crazyfruit/index.html /mini-game/bikini/ /mini-game/bikini/index.html; do
  printf "%-40s %s\n" "$u" "$(curl -s -o /dev/null -w '%{http_code}' "https://api.yahllaachat.my.id$u")"
done
echo "== isi folder"
docker exec $C sh -c "for g in bikini greedy crazyfruit; do echo \"-- \$g\"; ls -1 /app/public/mini-game/\$g 2>/dev/null | head -6; done"
echo SELESAI
