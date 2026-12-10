#!/bin/sh
# Di mana panel admin menyimpan setelan kurva lucky cashback.
C=appgo-appgo-app-1
run() { docker exec $C php artisan tinker --execute="$1" 2>/dev/null; }

echo "== 1. returnPercent di luar modul =="
docker exec $C sh -c "grep -rln 'returnPercent' /app/app /app/config /app/resources /app/database 2>/dev/null | head -8"

echo "== 2. tabel penyimpan setelan =="
run "foreach (DB::select('SHOW TABLES') as \$r) { \$a = (array) \$r; \$n = reset(\$a); if (preg_match('/setting|option|config/i', \$n)) echo \$n, PHP_EOL; }"

echo "== 3. kunci lucky di tabel setelan =="
run "foreach (DB::table('settings')->get() as \$r) { \$k = \$r->key ?? ''; if (stripos(\$k, 'lucky') !== false) echo \$k, PHP_EOL; }"
