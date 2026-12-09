#!/bin/sh
# Mengembalikan Greedy dan Crazy Fruit ke berkas ASLI tanpa tambalan apa pun.
C=appgo-appgo-app-1
for g in greedy crazyfruit; do
  F="/app/public/mini-game/$g/index.html"
  docker exec $C sh -c "test -f $F.bak && cp $F.bak $F && echo '$g: asli dipulihkan dari .bak'"
  docker exec $C sh -c "chown www-data:www-data $F; chmod 644 $F"
done
echo "== sisa tambalan (harus 0 semua)"
for g in greedy crazyfruit; do docker exec $C sh -c "grep -c 'gk5\|gk4\|gk3\|gkfit' /app/public/mini-game/$g/index.html | sed 's/^/$g: /'"; done
echo SELESAI
