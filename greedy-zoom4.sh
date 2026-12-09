#!/bin/sh
# Greedy di room: titik tumpu BAWAH. Bawah tidak pernah bergeser, tarik ke atas diatur skala.
#   argumen 1 = skala (1.00 = asli, 1.05 = naik 5% ke atas, 0.90 = turun dari atas)
#   argumen 2 = geser halus dalam piksel (positif turun, negatif naik, 0 = bawah tetap)
# Contoh: sh greedy-zoom4.sh 1.05 0
SKALA=${1:-1.00}
GESER=${2:-0}
C=appgo-appgo-app-1
F=/app/public/mini-game/greedy/index.html
echo "skala=$SKALA geser=${GESER}px (titik tumpu bawah)"
docker exec $C sh -c "test -f $F" || { echo "berkas tidak ada"; exit 1; }
docker exec $C sh -c "test -f $F.bak && cp $F.bak $F"
docker cp "$C:$F" /tmp/greedy.html >/dev/null
python3 - /tmp/greedy.html /tmp/greedy.new.html "$SKALA" "$GESER" <<'PY'
import sys, re
src, dst, S, T = sys.argv[1:5]
h = open(src, encoding='utf-8', errors='surrogateescape').read()
for pat in (r'<style id="gkzoom[0-9]?-style">.*?</script>\s*', r'<style id="gk[0-9]-style">.*?</script>\s*',
            r'<style id="gkfit2?-style">.*?</script>\s*', r'<style id="gkTinggi">.*?</script>\s*',
            r'<script>\s*// Di WebView Android, 100dvh/100vh kadang bernilai 0.*?</script>\s*'):
    h = re.sub(pat, '', h, flags=re.S)
blok = '''<style id="gkzoom4-style">
html,body{margin:0;padding:0;background:#000;overflow:hidden}
#root{transform-origin:bottom center!important}
</style>
<script id="gkzoom4-script">
(function(){
  var S=%(S)s, T=%(T)s;
  function fit(){
    var r=document.getElementById('root');
    if(!r) return;
    if(window.innerHeight>=700){ r.style.transform=''; r.style.transformOrigin=''; return; }
    r.style.transformOrigin='bottom center';
    r.style.transform='translateY('+T+'px) scale('+S+')';
  }
  window.addEventListener('resize',fit);
  window.addEventListener('orientationchange',fit);
  fit();
  var n=0,t=setInterval(function(){ fit(); if(++n>40) clearInterval(t); },250);
  window.addEventListener('load',fit);
})();
</script>
''' % {'S': S, 'T': T}
h = h.replace('</body>', blok + '</body>', 1) if '</body>' in h else h + blok
open(dst,'w',encoding='utf-8',errors='surrogateescape').write(h)
print('  titik tumpu bawah dipasang')
PY
docker cp /tmp/greedy.new.html "$C:$F" >/dev/null && docker exec $C sh -c "chown www-data:www-data $F; chmod 644 $F"
docker exec $C sh -c "grep -c gkzoom4-script $F | sed 's/^/greedy zoom4: /'"
echo SELESAI
