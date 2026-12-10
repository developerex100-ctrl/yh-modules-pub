#!/bin/sh
# Sumber angka kurva lucky cashback: siapa pembuatnya dan di mana disimpan.
C=appgo-appgo-app-1
run() { docker exec $C php artisan tinker --execute="$1" 2>/dev/null; }

echo "== 1. pemakai CashbackCurve =="
docker exec $C sh -c "grep -rn 'CashbackCurve' /app/Modules/LuckyCashback --include=*.php | grep -v 'Support/CashbackCurve.php' | head -5"

echo "== 2. baris configs berisi lucky =="
run "foreach (DB::table('configs')->get() as \$r) { \$v = json_encode(\$r); if (stripos(\$v, 'lucky') !== false) echo substr(\$v, 0, 240), PHP_EOL; }"

echo "== 3. berkas json di storage =="
docker exec $C sh -c "find /app/storage -name '*.json' 2>/dev/null | head -6"

echo "== 4. kelas Settings modul =="
docker exec $C sh -c "ls /app/Modules/LuckyCashback/Support /app/Modules/LuckyCashback/Config 2>/dev/null"
