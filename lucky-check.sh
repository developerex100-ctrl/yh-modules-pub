#!/bin/sh
# Cek kenapa gift Lucky jadi "gift not found": modul LuckyCashback/Gifts dan rute lucky-nya.
C=appgo-appgo-app-1
echo "== module:list"
docker exec $C sh -c "php artisan module:list 2>/dev/null | grep -iE 'lucky|gifts' || echo '(tidak ada baris)'"
echo "== folder modul"
docker exec $C sh -c "ls /app/Modules | grep -i lucky || echo '(tidak ada folder lucky)'"
echo "== rute lucky"
docker exec $C sh -c "php artisan route:list --path=lucky 2>/dev/null | head -20 || true"
echo "== status fitur"
docker exec $C php artisan tinker --execute="foreach(DB::table('app_features')->where('slug','like','%lucky%')->get() as \$f){echo \$f->slug.' status='.(\$f->status ?? '-').PHP_EOL;}" 2>/dev/null || true
echo "== perbaikan"
docker exec $C php artisan module:enable LuckyCashback 2>&1 | tail -2 || true
docker exec $C php artisan module:enable Gifts 2>&1 | tail -2 || true
docker exec $C php artisan optimize:clear >/dev/null 2>&1 || true
docker exec $C php artisan appgo:sync 2>&1 | tail -2 || true
docker exec $C php artisan octane:reload 2>&1 | tail -2 || true
echo "== module:list sesudah"
docker exec $C sh -c "php artisan module:list 2>/dev/null | grep -iE 'lucky|gifts' || true"
echo "== rute lucky sesudah"
docker exec $C sh -c "php artisan route:list --path=lucky 2>/dev/null | head -20 || true"
echo SELESAI
