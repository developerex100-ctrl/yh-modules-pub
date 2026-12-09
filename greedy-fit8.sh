#!/bin/sh
# Greedy di room: kanvas logis diperbesar F kali, lalu diskalakan 1/F.
# Hasil: TANPA pinggir hitam, atas tetap di atas, bawah pas garis sheet,
# dan seluruh isi game kelihatan (tidak terpotong).
#   argumen 1 = F (1.15 = ruang 15% lebih tinggi, tampilan 87%)
# Contoh: sh greedy-fit8.sh 1.15
F=${1:-1.15}
C=appgo-appgo-app-1
G=/app/public/mini-game/greedy/index.html
echo "F=$F"
docker exec $C sh -c "test -f $G" || { echo "berkas tidak ada"; exit 1; }
docker exec $C sh -c "test -f $G.bak && cp $G.bak $G"
docker cp "$C:$G" /tmp/greedy.html >/dev/null
python3 - /tmp/greedy.html /tmp/greedy.new.html "$F" <<'PY'
import sys, re
src, dst, F = sys.argv[1:4]
h = open(src, encoding='utf-8', errors='surrogateescape').read()
for pat in (r'<style id="gk8-style">.*?</script>\s*', r'<style id="gkzoom2?-style">.*?</script>\s*',
            r'<style id="gk7-style">.*?</script>\s*', r'<style id="gk6-style">.*?</script>\s*',
            r'<style id="gk5-style">.*?</script>\s*', r'<style id="gk4-style">.*?</script>\s*',
            r'<style id="gk3-style">.*?</script>\s*', r'<style id="gkfit2?-style">.*?</script>\s*',
            r'<style id="gkTinggi">.*?</script>\s*',
            r'<script>\s*// Di WebView Android, 100dvh/100vh kadang bernilai 0.*?</script>\s*'):
    h = re.sub(pat, '', h, flags=re.S)
blok = '''<style id="gk8-style">
html,body{margin:0;padding:0;overflow:hidden}
html.gk8 body,html.gk8 #root{transform-origin:top left!important}
html.gk8 #root{position:absolute!important;left:0!important;top:0!important;overflow:hidden}
html.gk8 #root .h-dvh,html.gk8 #root .h-svh,html.gk8 #root .h-screen{height:100%%!important}
html.gk8 #root .min-h-dvh,html.gk8 #root .min-h-svh,html.gk8 #root .min-h-screen{min-height:100%%!important}
</style>
<script id="gk8-script">
(function(){
  var F=%(F)s;
  function asli(){
    var de=document.documentElement, r=document.getElementById('root');
    de.classList.remove('gk8');
    if(r){r.style.transform='';r.style.width='';r.style.height='';r.style.minHeight='';r.style.position='';}
  }
  function fit(){
    var r=document.getElementById('root');
    if(!r) return;
    // layar penuh di luar room: jangan disentuh
    if(window.innerHeight>=700){ asli(); return; }
    var iw=window.innerWidth, ih=window.innerHeight;
    var w=Math.round(iw*F), h=Math.round(ih*F);
    document.documentElement.classList.add('gk8');
    r.style.width=w+'px'; r.style.height=h+'px'; r.style.minHeight=h+'px';
    r.style.position='absolute'; r.style.left='0px'; r.style.top='0px';
    r.style.transformOrigin='top left';
    r.style.transform='scale('+(1/F)+')';
  }
  window.addEventListener('resize',fit);
  window.addEventListener('orientationchange',fit);
  fit();
  var n=0,t=setInterval(function(){ fit(); if(++n>40) clearInterval(t); },250);
  window.addEventListener('load',fit);
})();
</script>
''' % {'F': F}
h = h.replace('</body>', blok + '</body>', 1) if '</body>' in h else h + blok
open(dst,'w',encoding='utf-8',errors='surrogateescape').write(h)
print('  gk8 dipasang')
PY
docker cp /tmp/greedy.new.html "$C:$G" >/dev/null && docker exec $C sh -c "chown www-data:www-data $G; chmod 644 $G"
docker exec $C sh -c "grep -c gk8-script $G | sed 's/^/greedy v8: /'"
echo SELESAI
