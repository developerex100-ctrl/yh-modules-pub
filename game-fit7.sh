#!/bin/sh
# Versi 7: HANYA bekerja di dalam sheet room. Di layar penuh tidak disentuh sama sekali.
#   argumen 1 = skala tambahan agar sedikit lebih kecil (0.95 = 5% lebih kecil)
# Contoh: sh game-fit7.sh 0.95
SKALA=${1:-0.95}
C=appgo-appgo-app-1
echo "skala room=$SKALA (layar penuh tidak diubah)"
for g in greedy crazyfruit; do
  F="/app/public/mini-game/$g/index.html"
  docker exec $C sh -c "test -f $F" || continue
  docker exec $C sh -c "test -f $F.bak && cp $F.bak $F"
  docker cp "$C:$F" "/tmp/$g.html" >/dev/null
  python3 - "/tmp/$g.html" "/tmp/$g.new.html" "$SKALA" <<'PY'
import sys, re
src, dst, K = sys.argv[1:4]
h = open(src, encoding='utf-8', errors='surrogateescape').read()
for pat in (r'<style id="gk7-style">.*?</script>\s*', r'<style id="gk6-style">.*?</script>\s*',
            r'<style id="gk5-style">.*?</script>\s*', r'<style id="gk4-style">.*?</script>\s*',
            r'<style id="gk3-style">.*?</script>\s*', r'<style id="gkfit2?-style">.*?</script>\s*',
            r'<style id="gkTinggi">.*?</script>\s*',
            r'<script>\s*// Di WebView Android, 100dvh/100vh kadang bernilai 0.*?</script>\s*'):
    h = re.sub(pat, '', h, flags=re.S)
blok = '''<style id="gk7-style">
html.gk7,html.gk7 body{margin:0;padding:0;overflow:hidden;background:#000}
html.gk7 #root{position:absolute!important;left:0!important;top:0!important;overflow:hidden;transform-origin:top left!important}
html.gk7 #root .h-dvh,html.gk7 #root .h-svh,html.gk7 #root .h-screen{height:100%%!important}
html.gk7 #root .min-h-dvh,html.gk7 #root .min-h-svh,html.gk7 #root .min-h-screen{min-height:100%%!important}
</style>
<script id="gk7-script">
(function(){
  var DW=412, DH=915, K=%(K)s;
  try{var st=localStorage.getItem('gk7design');
    if(st){var p=st.split('x'); if(p.length==2){DW=+p[0]||DW; DH=+p[1]||DH;}}}catch(e){}
  function asli(){
    var de=document.documentElement, b=document.body, r=document.getElementById('root');
    de.classList.remove('gk7');
    [b,r].forEach(function(e){ if(!e) return; e.style.transform=''; e.style.width=''; e.style.height='';
      e.style.minHeight=''; e.style.position=''; e.style.left=''; e.style.top=''; });
  }
  function fit(){
    var vw=window.innerWidth, vh=window.innerHeight;
    // layar penuh: catat acuan lalu JANGAN sentuh apa pun
    if(vw*vh >= DW*DH*0.9){
      if(vw>DW||vh>DH){ DW=Math.max(DW,vw); DH=Math.max(DH,vh);
        try{localStorage.setItem('gk7design', DW+'x'+DH);}catch(e){} }
      asli(); return;
    }
    var s=Math.min(vw/DW, vh/DH)*K;
    if(!isFinite(s)||s<=0||s>=0.999){ asli(); return; }
    var de=document.documentElement, b=document.body, r=document.getElementById('root');
    de.classList.add('gk7');
    [b,r].forEach(function(e){ if(!e) return;
      e.style.width=DW+'px'; e.style.height=DH+'px'; e.style.minHeight=DH+'px';
      e.style.transform='scale('+s+')'; });
    if(r){ r.style.position='absolute';
      r.style.left=Math.round((vw-DW*s)/2)+'px';
      r.style.top=Math.round((vh-DH*s)/2)+'px'; }
  }
  window.addEventListener('resize',fit);
  window.addEventListener('orientationchange',fit);
  fit();
  var n=0, t=setInterval(function(){ fit(); if(++n>40) clearInterval(t); },250);
  window.addEventListener('load',fit);
})();
</script>
''' % {'K': K}
h = h.replace('</body>', blok + '</body>', 1) if '</body>' in h else h + blok
open(dst,'w',encoding='utf-8',errors='surrogateescape').write(h)
print('  v7 dipasang')
PY
  docker cp "/tmp/$g.new.html" "$C:$F" >/dev/null && docker exec $C sh -c "chown www-data:www-data $F; chmod 644 $F" && echo "  $g selesai"
done
echo "== cek"; for g in greedy crazyfruit; do docker exec $C sh -c "grep -c gk7-script /app/public/mini-game/$g/index.html | sed 's/^/$g v7: /'"; done; echo SELESAI
