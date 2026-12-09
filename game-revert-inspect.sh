#!/bin/sh
# 1) Mengembalikan index.html Greedy dan Crazy Fruit ke versi asli (sebelum tambalan skala).
# 2) Menyalin berkasnya ke folder publik agar bisa saya periksa langsung.
C=appgo-appgo-app-1
for g in greedy crazyfruit; do
  F="/app/public/mini-game/$g/index.html"
  docker exec $C sh -c "if [ -f $F.bak ]; then cp $F.bak $F; echo '$g: dipulihkan dari index.html.bak'; else echo '$g: tidak ada .bak'; fi"
  docker exec $C sh -c "mkdir -p /app/public/gk-inspect/$g && cp $F /app/public/gk-inspect/$g/index.html"
  docker exec $C sh -c "cp -r /app/public/mini-game/$g/assets /app/public/gk-inspect/$g/ 2>/dev/null; ls -1 /app/public/gk-inspect/$g; ls -1 /app/public/gk-inspect/$g/assets 2>/dev/null | head -8"
done
docker exec $C sh -c "chmod -R 755 /app/public/gk-inspect; chown -R www-data:www-data /app/public/gk-inspect" 2>/dev/null
echo "== cek tambalan sudah hilang"
for g in greedy crazyfruit; do docker exec $C sh -c "grep -c 'gkfit' /app/public/mini-game/$g/index.html 2>/dev/null | sed 's/^/$g sisa gkfit: /'"; done
echo "== ukuran berkas publik"
for g in greedy crazyfruit; do printf "%s index.html %s byte\n" "$g" "$(curl -s -o /dev/null -w '%{size_download}' https://api.yahllaachat.my.id/gk-inspect/$g/index.html)"; done
echo SELESAI
