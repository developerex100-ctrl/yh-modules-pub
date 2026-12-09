#!/bin/sh
# Greedy di room: mengecilkan game supaya muat utuh di sheet, lalu menggeser
# HANYA sebesar sisa ruang yang benar-benar ada (tidak ditebak).
#   sh greedy-zoom6.sh 0.90    -> skala 0.90, geser dihitung sendiri
#   sh greedy-zoom6.sh asli    -> hapus tambalan, kembalikan halaman apa adanya
C=appgo-appgo-app-1
F=/app/public/mini-game/greedy/index.html
ARG=${1:-0.90}
echo "mode=$ARG"
docker exec $C sh -c "test -f $F" || { echo "berkas tidak ada: $F"; exit 1; }
docker cp "$C:$F" /tmp/greedy.cur.html >/dev/null
python3 - /tmp/greedy.cur.html /tmp/greedy.new.html "$ARG" <<'PY'
import sys, re
src, dst, arg = sys.argv[1:4]
h = open(src, encoding='utf-8', errors='surrogateescape').read()
# Buang semua tambalan gk lama, sisanya (termasuk perbaikan lain) dibiarkan.
h = re.sub(r'\n?<style id="gk[^"]*">.*?</script>\s*', '\n', h, flags=re.S)
if arg == 'asli':
    open(dst, 'w', encoding='utf-8', errors='surrogateescape').write(h)
    print('  tambalan dihapus, halaman kembali asli')
    raise SystemExit
S = arg
blok = '''<style id="gkzoom6-style">
html,body{margin:0;padding:0;background:#000;overflow:hidden}
#root{transform-origin:top center!important}
</style>
<script id="gkzoom6-script">
(function(){
  var S=%(S)s;
  function fit(){
    var r=document.getElementById('root');
    if(!r) return;
    if(window.innerHeight>=700){ r.style.transform=''; r.style.transformOrigin=''; return; }
    r.style.transformOrigin='top center';
    r.style.transform='scale('+S+')';
    var gap=window.innerHeight-r.getBoundingClientRect().height;
    var ty=gap>0?(gap>60?60:gap):0;
    r.style.transform='translateY('+ty+'px) scale('+S+')';
  }
  window.addEventListener('resize',fit);
  window.addEventListener('orientationchange',fit);
  window.addEventListener('load',fit);
  fit();
  var n=0,t=setInterval(function(){ fit(); if(++n>40) clearInterval(t); },250);
})();
</script>
''' % {'S': S}
h = h.replace('</body>', blok + '</body>', 1) if '</body>' in h else h + blok
open(dst, 'w', encoding='utf-8', errors='surrogateescape').write(h)
print('  blok gkzoom6 dipasang, skala', S)
PY
docker cp /tmp/greedy.new.html "$C:$F" >/dev/null && docker exec $C sh -c "chown www-data:www-data $F; chmod 644 $F"
docker exec $C sh -c "grep -c 'gkzoom6-script' $F | sed 's/^/blok terpasang: /'"
echo SELESAI
