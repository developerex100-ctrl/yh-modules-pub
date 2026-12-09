#!/bin/sh
# Zoom ringan KHUSUS Greedy: hanya mengecilkan tampilan, tidak mengubah tata letak.
# Titik tumpu di ATAS, jadi bagian atas tidak terpotong.
#   argumen 1 = skala (0.90 = 10% lebih kecil)
# Contoh: sh greedy-zoom.sh 0.90
SKALA=${1:-0.90}
C=appgo-appgo-app-1
F=/app/public/mini-game/greedy/index.html
echo "skala=$SKALA (layar penuh tidak diubah)"
docker exec $C sh -c "test -f $F" || { echo "berkas tidak ada"; exit 1; }
docker exec $C sh -c "test -f $F.bak && cp $F.bak $F"
docker cp "$C:$F" /tmp/greedy.html >/dev/null
python3 - /tmp/greedy.html /tmp/greedy.new.html "$SKALA" <<'PY'
import sys, re
src, dst, S = sys.argv[1:4]
h = open(src, encoding='utf-8', errors='surrogateescape').read()
for pat in (r'<style id="gkzoom-style">.*?</script>\s*', r'<style id="gk7-style">.*?</script>\s*',
            r'<style id="gk6-style">.*?</script>\s*', r'<style id="gk5-style">.*?</script>\s*',
            r'<style id="gk4-style">.*?</script>\s*', r'<style id="gk3-style">.*?</script>\s*',
            r'<style id="gkfit2?-style">.*?</script>\s*', r'<style id="gkTinggi">.*?</script>\s*',
            r'<script>\s*// Di WebView Android, 100dvh/100vh kadang bernilai 0.*?</script>\s*'):
    h = re.sub(pat, '', h, flags=re.S)
blok = '''<style id="gkzoom-style">
html,body{margin:0;padding:0;background:#000}
#root{transform-origin:top center!important}
</style>
<script id="gkzoom-script">
(function(){
  var S=%(S)s;
  function fit(){
    var r=document.getElementById('root');
    if(!r) return;
    // layar penuh: jangan sentuh
    if(window.innerHeight>=700){ r.style.transform=''; r.style.transformOrigin=''; return; }
    r.style.transformOrigin='top center';
    r.style.transform='scale('+S+')';
  }
  window.addEventListener('resize',fit);
  window.addEventListener('orientationchange',fit);
  fit();
  var n=0,t=setInterval(function(){ fit(); if(++n>40) clearInterval(t); },250);
  window.addEventListener('load',fit);
})();
</script>
''' % {'S': S}
h = h.replace('</body>', blok + '</body>', 1) if '</body>' in h else h + blok
open(dst,'w',encoding='utf-8',errors='surrogateescape').write(h)
print('  zoom dipasang')
PY
docker cp /tmp/greedy.new.html "$C:$F" >/dev/null && docker exec $C sh -c "chown www-data:www-data $F; chmod 644 $F"
docker exec $C sh -c "grep -c gkzoom-script $F | sed 's/^/greedy zoom: /'"
echo SELESAI
