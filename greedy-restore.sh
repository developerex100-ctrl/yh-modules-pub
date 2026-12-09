#!/bin/sh
# Mengembalikan halaman Greedy King ke bentuk aslinya: menghapus semua tambalan
# (blok gk*, badge diagnosa, dan tautan gk-chip.css).
#   sh greedy-restore.sh
C=appgo-appgo-app-1
F=/app/public/mini-game/greedy/index.html
docker exec $C sh -c "test -f $F" || { echo "berkas tidak ada: $F"; exit 1; }
docker cp "$C:$F" /tmp/greedy.before.html >/dev/null
python3 - /tmp/greedy.before.html /tmp/greedy.clean.html <<'PY'
import re, sys
src, dst = sys.argv[1:3]
h = open(src, encoding='utf-8', errors='surrogateescape').read()
before = len(h)
# 1. buang setiap elemen ber-id gk... (script, style, div) beserta penutupnya
pat = re.compile(r'\n?<(?P<tag>script|style|div)\b[^>]*id="gk[^"]*"[^>]*>.*?</(?P=tag)>\s*', re.S)
for _ in range(8):
    new = pat.sub('\n', h)
    if new == h:
        break
    h = new
# 2. buang tautan gk-chip.css
h = re.sub(r'\n?[ \t]*<link[^>]*gk-chip\.css[^>]*>\s*', '\n', h)
# 3. rapikan baris kosong berlebih
h = re.sub(r'\n{3,}', '\n\n', h)
open(dst, 'w', encoding='utf-8', errors='surrogateescape').write(h)
print('  ukuran: %d -> %d byte' % (before, len(h)))
print('  sisa id gk :', h.count('id="gk'))
print('  sisa gk-chip:', h.count('gk-chip'))
PY
docker cp /tmp/greedy.clean.html "$C:$F" >/dev/null
docker exec $C sh -c "chown www-data:www-data $F; chmod 644 $F"
echo "--- hasil di server ---"
docker exec $C sh -c "wc -c < $F; grep -c 'id=\"gk\"' $F || true"
echo SELESAI
