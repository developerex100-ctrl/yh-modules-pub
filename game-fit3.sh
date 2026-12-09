#!/bin/sh
# Versi 3: ukuran desain dikunci (390x844) lalu diskalakan utuh ke dalam kotak.
# Tidak memakai zoom, tidak mengubah tata letak, jadi PiP dan room sama-sama pas.
C=appgo-appgo-app-1
W=390; H=844
for g in greedy crazyfruit; do
  F="/app/public/mini-game/$g/index.html"
  docker exec $C sh -c "test -f $F" || { echo "tidak ada: $F"; continue; }
  docker exec $C sh -c "cp $F $F.pre3.bak"
  docker cp "$C:$F" "/tmp/$g.html" >/dev/null
  python3 - "/tmp/$g.html" "/tmp/$g.new.html" "$W" "$H" <<'PY'
import sys, re
src, dst, W, H = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
h = open(src, encoding='utf-8', errors='surrogateescape').read()
# buang tambalan lama (gkfit, gkfit2) dan skrip gkTinggi yang memaksa tinggi layar
h = re.sub(r'<style id="gkfit2?-style">.*?</script>\s*', '', h, flags=re.S)
h = re.sub(r'<style id="gkTinggi">.*?</script>\s*', '', h, flags=re.S)
h = re.sub(r'<script>\s*// Di WebView Android, 100dvh/100vh kadang bernilai 0.*?</script>\s*', '', h, flags=re.S)
blok = '''<style id="gk3-style">
html,body{margin:0;padding:0;height:100%%;overflow:hidden;background:#000}
#root{position:absolute!important;left:50%%!important;top:50%%!important;width:%(W)spx!important;height:%(H)spx!important;
  min-height:0!important;max-height:none!important;transform-origin:center center!important;transform:translate(-50%%,-50%%) scale(var(--gk3s,1))!important;overflow:hidden}
#root .h-dvh,#root .h-svh,#root .h-screen{height:%(H)spx!important}
#root .min-h-dvh,#root .min-h-svh,#root .min-h-screen{min-height:%(H)spx!important}
</style>
<script id="gk3-script">
(function(){
  var W=%(W)s, H=%(H)s;
  function fit(){
    var s=Math.min(window.innerWidth/W, window.innerHeight/H);
    if(!isFinite(s)||s<=0) return;
    document.documentElement.style.setProperty('--gk3s', String(s));
  }
  window.addEventListener('resize',fit);
  window.addEventListener('orientationchange',fit);
  fit();
  var n=0, t=setInterval(function(){ fit(); if(++n>60) clearInterval(t); },250);
  window.addEventListener('load',fit);
})();
</script>
''' % {'W': W, 'H': H}
h = h.replace('</body>', blok + '</body>', 1) if '</body>' in h else h + blok
open(dst,'w',encoding='utf-8',errors='surrogateescape').write(h)
print('  ditambal versi 3 (%sx%s)' % (W,H))
PY
  docker cp "/tmp/$g.new.html" "$C:$F" >/dev/null && docker exec $C sh -c "chown www-data:www-data $F; chmod 644 $F" && echo "  $F diperbarui"
done
echo "== cek"
for g in greedy crazyfruit; do docker exec $C sh -c "grep -c 'gk3-script' /app/public/mini-game/$g/index.html 2>/dev/null | sed 's/^/$g blok v3: /'; grep -c 'gkTinggi\|gkfit' /app/public/mini-game/$g/index.html 2>/dev/null | sed 's/^/$g sisa tambalan lama: /'"; done
echo SELESAI
