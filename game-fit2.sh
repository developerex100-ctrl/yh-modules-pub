#!/bin/sh
# Versi 2: menampilkan diagnosa sekaligus memasang skala berbasis zoom (lebih tahan
# terhadap elemen position:fixed) pada halaman mini game.
C=appgo-appgo-app-1
echo "== berkas game yang ada"
docker exec $C sh -c "ls -1 /app/public/mini-game 2>/dev/null"
for g in greedy crazyfruit; do
  F="/app/public/mini-game/$g/index.html"
  docker exec $C sh -c "test -f $F" || { echo "tidak ada: $F"; continue; }
  echo "== $g"
  docker exec $C sh -c "wc -c $F; grep -c gkfit-script $F 2>/dev/null; grep -o '<head>.\{0,200\}' $F | head -1"
  docker exec $C sh -c "cp $F $F.v1.bak"
  docker cp "$C:$F" "/tmp/$g.html" >/dev/null
  python3 - "/tmp/$g.html" "/tmp/$g.new.html" <<'PY'
import sys, re
src, dst = sys.argv[1], sys.argv[2]
h = open(src, encoding='utf-8', errors='surrogateescape').read()
# buang tambalan versi 1 kalau ada, supaya tidak menumpuk
h = re.sub(r'<style id="gkfit-style">.*?</script>\s*', '', h, flags=re.S)
blok = '''<style id="gkfit2-style">html,body{margin:0;background:#000}body{overflow:hidden}</style>
<script id="gkfit2-script">
(function(){
  function fit(){
    var d=document.documentElement;
    document.body.style.zoom='1';
    var vw=d.clientWidth, vh=d.clientHeight;
    var w=document.body.scrollWidth, h=document.body.scrollHeight;
    if(!w||!h||!vw||!vh) return;
    var s=Math.min(vw/w, vh/h);
    if(!isFinite(s)||s<=0) return;
    document.body.style.zoom=String(s);
    document.body.style.width=(w*s)+'px';
    document.body.style.height=(h*s)+'px';
    document.body.style.transformOrigin='top left';
    document.body.style.position='absolute';
    document.body.style.left=((vw-w*s)/2)+'px';
    document.body.style.top=((vh-h*s)/2)+'px';
  }
  window.addEventListener('resize',fit); window.addEventListener('orientationchange',fit);
  window.addEventListener('load',function(){setTimeout(fit,80)});
  setTimeout(fit,150); setTimeout(fit,800); setTimeout(fit,2000);
})();
</script>
'''
h = h.replace('</body>', blok + '</body>', 1) if '</body>' in h else h + blok
if 'name="viewport"' not in h:
    vp = '<meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no,viewport-fit=cover">'
    h = h.replace('</head>', vp + '</head>', 1) if '</head>' in h else vp + h
open(dst,'w',encoding='utf-8',errors='surrogateescape').write(h)
print('  ditambal versi 2')
PY
  docker cp "/tmp/$g.new.html" "$C:$F" >/dev/null && docker exec $C sh -c "chown www-data:www-data $F; chmod 644 $F" && echo "  $F diperbarui"
done
echo "== alamat publik"
docker exec $C sh -c "grep -rn 'mini-game' /app/routes/*.php 2>/dev/null | head -5"
curl -s -o /dev/null -w "greedy http:%{http_code}\n" "https://api.yahllaachat.my.id/mini-game/greedy/"
echo SELESAI
