#!/bin/sh
# Di mana modul LuckyCashback menyimpan setelan kurva.
C=appgo-appgo-app-1
run() { docker exec $C php artisan tinker --execute="$1" 2>/dev/null; }

echo "== 1. berkas yang menyebut returnPercent =="
docker exec $C sh -c "grep -rln 'returnPercent' /app/Modules/LuckyCashback | head -6"

echo "== 2. cara menyimpan =="
docker exec $C sh -c "grep -rn 'file_put_contents\|Storage::put\|->updateOrCreate\|->update(' /app/Modules/LuckyCashback | head -6"

echo "== 3. berkas setelan =="
docker exec $C sh -c "find /app/storage /app/Modules/LuckyCashback -iname '*lucky*' -o -iname '*cashback*' 2>/dev/null | grep -v '\.php$' | head -8"

echo "== 4. tabel lain =="
run "foreach (DB::select('SHOW TABLES LIKE \"%lucky%\"') as \$r) { \$a=(array)\$r; echo reset(\$a), PHP_EOL; }"
