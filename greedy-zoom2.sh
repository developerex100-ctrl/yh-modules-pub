#!/bin/sh
# Greedy di room: skala dengan titik tumpu BAWAH, plus geser turun.
#   argumen 1 = skala (0.95 = 5% lebih kecil, 1.00 = penuh)
#   argumen 2 = geser turun dalam piksel
# Contoh: sh greedy-zoom2.sh 0.95 0
#         sh greedy-zoom2.sh 1.00 0
SKALA=${1:-0.95}
TURUN=${2:-0}
C=appgo-appgo-app-1
F=/app/public/mini-game/greedy/index.html
echo "skala=$SKALA turun=${TURUN}px"
docker exec $C sh -c "test -f $F" || { echo "berkas tidak ada"; exit 1; }
docker exec $C sh -c "test -f $F.bak && cp $F.bak $F"
docker cp "$C:$F" /tmp/greedy.html >/dev/null
python3 - /tmp/greedy.html /tmp/greedy.new.html "$SKALA" "$TURUN" <<'PY'
import sys, re
src, dst, S, T = sys.argv[1:5]
h = open(src, encoding='utf-8', errors='surrogateescape').read()
for pat in (r'<style id="gkzoom2?-style">.*?</script>\s*', r'<style id="gk7-style">.*?</script>\s*',
            r'<style id="gk6-style">.*?</script>\s*', r'<style id="gk5-style">.*?</script>\s*',
            r'<style id="gk4-style">.*?</script>\s*', r'<style id="gk3-style">.*?</script>\s*',
            r'<style id="gkfit2?-style">.*?</script>\s*', r'<style id="gkTinggi">.*?</script>\s*',
            r'<script>\s*// Di WebView Android, 100dvh/100vh kadang bernilai 0.*?</script>\s*'):
    h = re.sub(pat, '', h, flags=re.S)
blok = '''<style id="gkzoom2-style">
html,body{margin:0;padding:0;background:#000}
#root{transform-origin:bottom center!important}
</style>
<script id="gkzoom2-script">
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
print('  dipasang: origin bawah')
PY
docker cp /tmp/greedy.new.html "$C:$F" >/dev/null && docker exec $C sh -c "chown www-data:www-data $F; chmod 644 $F"
docker exec $C sh -c "grep -c gkzoom2-script $F | sed 's/^/greedy zoom2: /'"
echo SELESAI
