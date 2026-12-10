#!/bin/sh
# Peluang asli tiap multiplier pada modul LuckyCashback.
C=appgo-appgo-app-1
run() { docker exec $C php artisan tinker --execute="$1" 2>/dev/null; }

echo "== A. tabel modul =="
run "foreach (DB::select('SHOW TABLES LIKE \"f_lucky_cashback%\"') as \$r) { \$a=(array)\$r; echo reset(\$a), PHP_EOL; }"

echo "== B. sebaran multiplier di rounds =="
run "foreach (DB::table('f_lucky_cashback__rounds')->select('multiplier', DB::raw('COUNT(*) c'))->groupBy('multiplier')->orderBy('multiplier')->get() as \$r) echo 'x'.\$r->multiplier.' : '.\$r->c.PHP_EOL;"

echo "== C. fungsi chances() =="
F=$(docker exec $C sh -c "grep -rl 'function chances' /app/Modules/LuckyCashback | head -1" | tr -d '\r')
echo "berkas: $F"
docker exec $C sh -c "sed -n '/function chances/,/^    }/p' $F" | head -40
