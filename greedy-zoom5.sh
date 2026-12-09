#!/bin/sh
# Greedy di room: zoom seperti versi 0.90, ditambah tarik ke bawah.
#   argumen 1 = skala (0.90 = seperti foto yang kamu kirim)
#   argumen 2 = tarik ke bawah dalam piksel
#   argumen 3 = tarik ke ATAS dalam piksel (dikurangkan dari tarik bawah)
# Contoh: sh greedy-zoom5.sh 0.90 40 0
SKALA=${1:-0.90}
TURUN=${2:-40}
NAIK=${3:-0}
C=appgo-appgo-app-1
F=/app/public/mini-game/greedy/index.html
echo "skala=$SKALA turun=${TURUN}px naik=${NAIK}px"
docker exec $C sh -c "test -f $F" || { echo "berkas tidak ada"; exit 1; }
docker exec $C sh -c "test -f $F.bak && cp $F.bak $F"
docker cp "$C:$F" /tmp/greedy.html >/dev/null
python3 - /tmp/greedy.html /tmp/greedy.new.html "$SKALA" "$TURUN" "$NAIK" <<'PY'
import sys, re
src, dst, S, T, N = sys.argv[1:6]
T = int(T) - int(N)
h = open(src, encoding='utf-8', errors='surrogateescape').read()
for pat in (r'<style id="gkzoom5?-style">.*?</script>\s*', r'<style id="gk9-style">.*?</script>\s*',
            r'<style id="gk8-style">.*?</script>\s*', r'<style id="gk7-style">.*?</script>\s*',
            r'<style id="gk6-style">.*?</script>\s*', r'<style id="gk5-style">.*?</script>\s*',
            r'<style id="gk4-style">.*?</script>\s*', r'<style id="gk3-style">.*?</script>\s*',
            r'<style id="gkfit2?-style">.*?</script>\s*', r'<style id="gkTinggi">.*?</script>\s*',
            r'<script>\s*// Di WebView Android, 100dvh/100vh kadang bernilai 0.*?</script>\s*'):
    h = re.sub(pat, '', h, flags=re.S)
blok = '''<style id="gkzoom5-style">
html,body{margin:0;padding:0;background:#000}
#root{transform-origin:top center!important}
</style>
<script id="gkzoom5-script">
(function(){
  var S=%(S)s, T=%(T)s;
  function fit(){
    var r=document.getElementById('root');
    if(!r) return;
    if(window.innerHeight>=700){ r.style.transform=''; r.style.transformOrigin=''; return; }
    r.style.transformOrigin='top center';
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
print('  zoom + tarik bawah dipasang')
PY
docker cp /tmp/greedy.new.html "$C:$F" >/dev/null && docker exec $C sh -c "chown www-data:www-data $F; chmod 644 $F"
docker exec $C sh -c "grep -c gkzoom5-script $F | sed 's/^/greedy zoom3: /'"
echo SELESAI
