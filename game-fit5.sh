#!/bin/sh
# Versi 5: halaman dikembalikan ke ASLI, lalu diperkecil sedikit dengan skala visual.
#   argumen 1 = skala (0.88 = 12% lebih kecil, 1.00 = asli)
#   argumen 2 = tinggi logis opsional dalam px (kosongkan untuk otomatis)
# Contoh: sh game-fit5.sh 0.88
#         sh game-fit5.sh 0.85 844
SKALA=${1:-0.88}
TINGGI=${2:-0}
C=appgo-appgo-app-1
echo "skala=$SKALA tinggi_logis=$TINGGI"
for g in greedy crazyfruit; do
  F="/app/public/mini-game/$g/index.html"
  docker exec $C sh -c "test -f $F" || { echo "tidak ada: $F"; continue; }
  # pulihkan berkas asli lebih dulu
  docker exec $C sh -c "if [ -f $F.bak ]; then cp $F.bak $F; echo '  $g: dipulihkan dari .bak'; else echo '  $g: .bak tidak ada, pakai berkas sekarang'; fi"
  docker cp "$C:$F" "/tmp/$g.html" >/dev/null
  python3 - "/tmp/$g.html" "/tmp/$g.new.html" "$SKALA" "$TINGGI" <<'PY'
import sys, re
src, dst, S, TH = sys.argv[1:5]
h = open(src, encoding='utf-8', errors='surrogateescape').read()
for pat in (r'<style id="gk5-style">.*?</script>\s*', r'<style id="gk4-style">.*?</script>\s*',
            r'<style id="gk3-style">.*?</script>\s*', r'<style id="gkfit2?-style">.*?</script>\s*',
            r'<style id="gkTinggi">.*?</script>\s*',
            r'<script>\s*// Di WebView Android, 100dvh/100vh kadang bernilai 0.*?</script>\s*'):
    h = re.sub(pat, '', h, flags=re.S)
blok = '''<style id="gk5-style">
html,body{margin:0;padding:0;overflow:hidden;background:#000}
html{transform-origin:top left}
#root,.h-dvh,.h-svh,.h-screen{height:100%%!important}
.min-h-dvh,.min-h-svh,.min-h-screen{min-height:100%%!important}
</style>
<script id="gk5-script">
(function(){
  var S=%(S)s, TH=%(TH)s;
  function fit(){
    var w=Math.round(window.innerWidth/S);
    var h=TH>0?TH:Math.round(window.innerHeight/S);
    var de=document.documentElement;
    de.style.width=w+'px'; de.style.height=h+'px';
    if(document.body){document.body.style.width=w+'px'; document.body.style.height=h+'px';}
    var r=document.getElementById('root');
    if(r){r.style.width=w+'px'; r.style.height=h+'px'; r.style.minHeight=h+'px';}
    de.style.transform='scale('+S+')';
  }
  window.addEventListener('resize',fit);
  window.addEventListener('orientationchange',fit);
  fit();
  var n=0, t=setInterval(function(){ fit(); if(++n>60) clearInterval(t); },250);
  window.addEventListener('load',fit);
})();
</script>
''' % {'S': S, 'TH': TH}
h = h.replace('</body>', blok + '</body>', 1) if '</body>' in h else h + blok
open(dst,'w',encoding='utf-8',errors='surrogateescape').write(h)
print('  ditambal v5')
PY
  docker cp "/tmp/$g.new.html" "$C:$F" >/dev/null && docker exec $C sh -c "chown www-data:www-data $F; chmod 644 $F" && echo "  $g selesai"
done
echo "== cek"
for g in greedy crazyfruit; do docker exec $C sh -c "grep -c 'gk5-script' /app/public/mini-game/$g/index.html | sed 's/^/$g v5: /'; grep -c 'gkTinggi\|gk4\|gkfit' /app/public/mini-game/$g/index.html | sed 's/^/$g tambalan lama: /'"; done
echo SELESAI
