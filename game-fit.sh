#!/bin/sh
# Menambal halaman mini game (greedy, crazyfruit) agar seluruh layar game mengecil utuh
# dan tidak terpotong di room. Ukuran desain dideteksi otomatis, tidak perlu diisi manual.
C=appgo-appgo-app-1
for g in greedy crazyfruit; do
  F="/app/public/mini-game/$g/index.html"
  if ! docker exec $C sh -c "test -f $F"; then echo "lewat: $F tidak ada"; continue; fi
  docker exec $C sh -c "test -f $F.bak || cp $F $F.bak"
  docker cp "$C:$F" "/tmp/$g.html" >/dev/null
  python3 - "/tmp/$g.html" "/tmp/$g.new.html" <<'PY'
import sys, re
src, dst = sys.argv[1], sys.argv[2]
h = open(src, encoding='utf-8', errors='surrogateescape').read()
if 'gkfit-script' in h:
    print('  sudah ditambal, dilewati'); open(dst,'w',encoding='utf-8',errors='surrogateescape').write(h); sys.exit(0)
vp = '<meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no,viewport-fit=cover">'
if 'name="viewport"' not in h:
    h = h.replace('</head>', vp + '</head>', 1) if '</head>' in h else vp + h
blok = '''<style id="gkfit-style">html,body{margin:0;height:100%;overflow:hidden;background:#000}</style>
<script id="gkfit-script">
(function(){
  function el(){return document.querySelector('#app')||document.querySelector('#root')||document.body.firstElementChild||document.body;}
  function fit(){
    var e=el(); if(!e) return;
    e.style.transform='none'; e.style.position='static';
    var w=e.scrollWidth||Math.round(e.getBoundingClientRect().width);
    var h=e.scrollHeight||Math.round(e.getBoundingClientRect().height);
    if(!w||!h) return;
    var s=Math.min(window.innerWidth/w, window.innerHeight/h);
    e.style.transformOrigin='center center';
    e.style.position='absolute'; e.style.left='50%'; e.style.top='50%';
    e.style.width=w+'px'; e.style.height=h+'px';
    e.style.transform='translate(-50%,-50%) scale('+s+')';
  }
  window.addEventListener('resize',fit); window.addEventListener('orientationchange',fit);
  window.addEventListener('load',function(){setTimeout(fit,80)});
  setTimeout(fit,120); setTimeout(fit,700); setTimeout(fit,1800);
})();
</script>
'''
h = h.replace('</body>', blok + '</body>', 1) if '</body>' in h else h + blok
open(dst,'w',encoding='utf-8',errors='surrogateescape').write(h)
print('  ditambal')
PY
  docker cp "/tmp/$g.new.html" "$C:$F" >/dev/null && echo "  $F diperbarui (cadangan .bak)"
  docker exec $C sh -c "chown www-data:www-data $F; chmod 644 $F" 2>/dev/null
done
echo "== cek"
for g in greedy crazyfruit; do docker exec $C sh -c "grep -c gkfit-script /app/public/mini-game/$g/index.html 2>/dev/null | sed 's/^/$g blok: /'"; done
echo SELESAI
