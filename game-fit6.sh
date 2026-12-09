#!/bin/sh
# Versi 6: skala HANYA dipakai kalau kotaknya lebih kecil dari layar penuh.
# Di layar penuh tidak ada perubahan sama sekali (persis asli).
# Ukuran acuan diambil otomatis dari layar penuh yang pernah dipakai user.
C=appgo-appgo-app-1
for g in greedy crazyfruit; do
  F="/app/public/mini-game/$g/index.html"
  docker exec $C sh -c "test -f $F" || continue
  docker exec $C sh -c "test -f $F.bak && cp $F.bak $F"
  docker cp "$C:$F" "/tmp/$g.html" >/dev/null
  python3 - "/tmp/$g.html" "/tmp/$g.new.html" <<'PY'
import sys, re
src, dst = sys.argv[1], sys.argv[2]
h = open(src, encoding='utf-8', errors='surrogateescape').read()
for pat in (r'<style id="gk6-style">.*?</script>\s*', r'<style id="gk5-style">.*?</script>\s*',
            r'<style id="gk4-style">.*?</script>\s*', r'<style id="gk3-style">.*?</script>\s*',
            r'<style id="gkfit2?-style">.*?</script>\s*', r'<style id="gkTinggi">.*?</script>\s*',
            r'<script>\s*// Di WebView Android, 100dvh/100vh kadang bernilai 0.*?</script>\s*'):
    h = re.sub(pat, '', h, flags=re.S)
blok = '''<style id="gk6-style">
html.gk6,html.gk6 body{margin:0;padding:0;overflow:hidden;background:#000}
html.gk6 body,html.gk6 #root{transform-origin:top left!important}
html.gk6 #root{position:absolute!important;left:0!important;top:0!important;overflow:hidden}
html.gk6 #root .h-dvh,html.gk6 #root .h-svh,html.gk6 #root .h-screen{height:100%!important}
html.gk6 #root .min-h-dvh,html.gk6 #root .min-h-svh,html.gk6 #root .min-h-screen{min-height:100%!important}
</style>
<script id="gk6-script">
(function(){
  var DW=412, DH=915;
  try{var st=localStorage.getItem('gk6design'); if(st){var p=st.split('x'); if(p.length==2){DW=+p[0]||DW; DH=+p[1]||DH;}}}catch(e){}
  function clear(){
    var de=document.documentElement, b=document.body, r=document.getElementById('root');
    de.classList.remove('gk6');
    [de,b,r].forEach(function(e){ if(!e) return; e.style.transform=''; e.style.width=''; e.style.height=''; e.style.minHeight=''; e.style.position=''; e.style.left=''; e.style.top=''; });
  }
  function fit(){
    var vw=window.innerWidth, vh=window.innerHeight;
    // layar penuh: simpan ukuran acuan, jangan ubah apa pun
    if(vw*vh > DW*DH*0.98){
      if(vw>DW||vh>DH){ DW=Math.max(DW,vw); DH=Math.max(DH,vh);
        try{localStorage.setItem('gk6design', DW+'x'+DH);}catch(e){} }
      clear(); return;
    }
    var s=Math.min(vw/DW, vh/DH);
    if(!isFinite(s)||s<=0||s>=0.999){ clear(); return; }
    var de=document.documentElement, b=document.body, r=document.getElementById('root');
    de.classList.add('gk6');
    [b,r].forEach(function(e){ if(!e) return;
      e.style.width=DW+'px'; e.style.height=DH+'px'; e.style.minHeight=DH+'px';
      e.style.transform='scale('+s+')'; });
    if(r){ r.style.position='absolute'; r.style.left=Math.round((vw-DW*s)/2)+'px'; r.style.top=Math.round((vh-DH*s)/2)+'px'; }
  }
  window.addEventListener('resize',fit);
  window.addEventListener('orientationchange',fit);
  fit();
  var n=0, t=setInterval(function(){ fit(); if(++n>40) clearInterval(t); },250);
  window.addEventListener('load',fit);
})();
</script>
'''
h = h.replace('</body>', blok + '</body>', 1) if '</body>' in h else h + blok
open(dst,'w',encoding='utf-8',errors='surrogateescape').write(h)
print('  v6 dipasang')
PY
  docker cp "/tmp/$g.new.html" "$C:$F" >/dev/null && docker exec $C sh -c "chown www-data:www-data $F; chmod 644 $F" && echo "  $g selesai"
done
echo "== cek"; for g in greedy crazyfruit; do docker exec $C sh -c "grep -c gk6-script /app/public/mini-game/$g/index.html | sed 's/^/$g v6: /'"; done; echo SELESAI
