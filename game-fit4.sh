#!/bin/sh
# Versi 4: sama seperti v3, tapi dua angka bisa diatur dari perintah:
#   argumen 1 = skala tambahan (1.00 = pas, 1.10 = 10% lebih besar/lebar)
#   argumen 2 = geser turun dalam piksel layar
# Contoh: sh game-fit4.sh 1.08 70
SKALA=${1:-1.08}
GESER=${2:-70}
W=390; H=844
C=appgo-appgo-app-1
echo "skala=$SKALA geser=${GESER}px desain=${W}x${H}"
for g in greedy crazyfruit; do
  F="/app/public/mini-game/$g/index.html"
  docker exec $C sh -c "test -f $F" || { echo "tidak ada: $F"; continue; }
  docker cp "$C:$F" "/tmp/$g.html" >/dev/null
  python3 - "/tmp/$g.html" "/tmp/$g.new.html" "$W" "$H" "$SKALA" "$GESER" <<'PY'
import sys, re
src, dst, W, H, K, G = sys.argv[1:7]
h = open(src, encoding='utf-8', errors='surrogateescape').read()
for pat in (r'<style id="gk4-style">.*?</script>\s*', r'<style id="gk3-style">.*?</script>\s*',
            r'<style id="gkfit2?-style">.*?</script>\s*', r'<style id="gkTinggi">.*?</script>\s*',
            r'<script>\s*// Di WebView Android, 100dvh/100vh kadang bernilai 0.*?</script>\s*'):
    h = re.sub(pat, '', h, flags=re.S)
blok = '''<style id="gk4-style">
html,body{margin:0;padding:0;height:100%%;overflow:hidden;background:#000}
#root{position:absolute!important;left:50%%!important;top:50%%!important;margin-top:%(G)spx!important;
  width:%(W)spx!important;height:%(H)spx!important;min-height:0!important;max-height:none!important;
  transform-origin:center center!important;transform:translate(-50%%,-50%%) scale(var(--gk4s,1))!important;overflow:hidden}
#root .h-dvh,#root .h-svh,#root .h-screen{height:%(H)spx!important}
#root .min-h-dvh,#root .min-h-svh,#root .min-h-screen{min-height:%(H)spx!important}
</style>
<script id="gk4-script">
(function(){
  var W=%(W)s, H=%(H)s, K=%(K)s;
  function fit(){
    var s=Math.min(window.innerWidth/W, window.innerHeight/H)*K;
    if(!isFinite(s)||s<=0) return;
    document.documentElement.style.setProperty('--gk4s', String(s));
  }
  window.addEventListener('resize',fit);
  window.addEventListener('orientationchange',fit);
  fit();
  var n=0, t=setInterval(function(){ fit(); if(++n>60) clearInterval(t); },250);
  window.addEventListener('load',fit);
})();
</script>
''' % {'W': W, 'H': H, 'K': K, 'G': G}
h = h.replace('</body>', blok + '</body>', 1) if '</body>' in h else h + blok
open(dst,'w',encoding='utf-8',errors='surrogateescape').write(h)
print('  ditambal v4')
PY
  docker cp "/tmp/$g.new.html" "$C:$F" >/dev/null && docker exec $C sh -c "chown www-data:www-data $F; chmod 644 $F" && echo "  $g diperbarui"
done
echo "== cek"
for g in greedy crazyfruit; do docker exec $C sh -c "grep -c 'gk4-script' /app/public/mini-game/$g/index.html 2>/dev/null | sed 's/^/$g blok v4: /'"; done
echo SELESAI
