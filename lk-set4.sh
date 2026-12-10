#!/bin/sh
# Cara LuckyCashbackSettings membaca/menyimpan angka kurva.
C=appgo-appgo-app-1
echo "== 1. baris penyimpanan di kelasnya =="
docker exec $C sh -c "grep -n 'storage_path\|file_get_contents\|file_put_contents\|json_decode\|json_encode\|DB::\|config(\|->where\|const ' /app/Modules/LuckyCashback/Support/LuckyCashbackSettings.php | head -20"
echo "== 2. isi /app/storage/app =="
docker exec $C sh -c "ls /app/storage/app 2>/dev/null"
