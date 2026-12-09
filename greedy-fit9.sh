#!/bin/sh
# Greedy di room: dua pengatur.
#   argumen 1 = F  : ruang logis vertikal (1.15 = ruang 15% lebih tinggi, tampilan 87%)
#   argumen 2 = K  : pembesaran tampilan (1.00 = pas, 1.08 = 8% lebih lebar/besar)
# Contoh: sh greedy-fit9.sh 1.15 1.08
F=${1:-1.15}
K=${2:-1.00}
C=appgo-appgo-app-1
G=/app/public/mini-game/greedy/index.html
echo "F=$F K=$K"
docker exec $C sh -c "test -f $G" || { echo "berkas tidak ada"; exit 1; }
docker exec $C sh -c "test -f $G.bak && cp $G.bak $G"
docker cp "$C:$G" /tmp/greedy.html >/dev/null
python3 - /tmp/greedy.html /tmp/greedy.new.html "$F" "$K" <<'PY'
import sys, re
src, dst, F, K = sys.argv[1:5]
h = open(src, encoding='utf-8', errors='surrogateescape').read()
for pat in (r'<style id="gk9-style">.*?</script>\s*', r'<style id="gk8-style">.*?</script>\s*',
            r'<style id="gkzoom2?-style">.*?</script>\s*', r'<style id="gk7-style">.*?</script>\s*',
            r'<style id="gk6-style">.*?</script>\s*', r'<style id="gk5-style">.*?</script>\s*',
            r'<style id="gk4-style">.*?</script>\s*', r'<style id="gk3-style">.*?</script>\s*',
            r'<style id="gkfit2?-style">.*?</script>\s*', r'<style id="gkTinggi">.*?</script>\s*',
            r'<script>\s*// Di WebView Android, 100dvh/100vh kadang bernilai 0.*?</script>\s*'):
    h = re.sub(pat, '', h, flags=re.S)
blok = '''<style id="gk9-style">
html,body{margin:0;padding:0;overflow:hidden}
html.gk9 #root{position:absolute!important;left:0!important;top:0!important;overflow:hidden;transform-origin:top center!important}
html.gk9 #root .h-dvh,html.gk9 #root .h-svh,html.gk9 #root .h-screen{height:100%%!important}
html.gk9 #root .min-h-dvh,html.gk9 #root .min-h-svh,html.gk9 #root .min-h-screen{min-height:100%%!important}
</style>
<script id="gk9-script">
(function(){
  var F=%(F)s, K=%(K)s;
  function asli(){
    var de=document.documentElement, r=document.getElementById('root');
    de.classList.remove('gk9');
    if(r){r.style.transform='';r.style.transformOrigin='';r.style.width='';r.style.height='';r.style.minHeight='';r.style.position='';r.style.left='';r.style.top='';}
  }
  function fit(){
    var r=document.getElementById('root');
    if(!r) return;
    if(window.innerHeight>=700){ asli(); return; }
    var iw=window.innerWidth, ih=window.innerHeight;
    var w=Math.round(iw*F), h=Math.round(ih*F);
    document.documentElement.classList.add('gk9');
    r.style.width=w+'px'; r.style.height=h+'px'; r.style.minHeight=h+'px';
    r.style.position='absolute'; r.style.left='0px'; r.style.top='0px';
    r.style.transformOrigin='top center';
    r.style.transform='scale('+(K/F)+')';
  }
  window.addEventListener('resize',fit);
  window.addEventListener('orientationchange',fit);
  fit();
  var n=0,t=setInterval(function(){ fit(); if(++n>40) clearInterval(t); },250);
  window.addEventListener('load',fit);
})();
</script>
''' % {'F': F, 'K': K}
h = h.replace('</body>', blok + '</body>', 1) if '</body>' in h else h + blok
open(dst,'w',encoding='utf-8',errors='surrogateescape').write(h)
print('  gk9 dipasang')
PY
docker cp /tmp/greedy.new.html "$C:$G" >/dev/null && docker exec $C sh -c "chown www-data:www-data $G; chmod 644 $G"
docker exec $C sh -c "grep -c gk9-script $G | sed 's/^/greedy v9: /'"
echo SELESAI
