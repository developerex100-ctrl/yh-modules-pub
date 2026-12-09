#!/bin/sh
# Greedy: memasang badge angka ukuran layar di pojok kiri bawah halaman game,
# supaya kelihatan berapa ukuran webview yang sebenarnya di dalam sheet room.
#   sh greedy-diag.sh        -> pasang badge
#   sh greedy-diag.sh asli   -> hapus semua tambalan, kembali bersih
C=appgo-appgo-app-1
F=/app/public/mini-game/greedy/index.html
ARG=${1:-pasang}
echo "mode=$ARG"
docker exec $C sh -c "test -f $F" || { echo "berkas tidak ada: $F"; exit 1; }
docker cp "$C:$F" /tmp/greedy.cur.html >/dev/null
python3 - /tmp/greedy.cur.html /tmp/greedy.new.html "$ARG" <<'PY'
import sys, re
src, dst, arg = sys.argv[1:4]
h = open(src, encoding='utf-8', errors='surrogateescape').read()
h = re.sub(r'\n?<style id="gk[^"]*">.*?</script>\s*', '\n', h, flags=re.S)
h = re.sub(r'\n?<div id="gkdiag".*?</div>\s*', '\n', h, flags=re.S)
if arg == 'asli':
    open(dst, 'w', encoding='utf-8', errors='surrogateescape').write(h)
    print('  bersih, halaman kembali asli')
    raise SystemExit
blok = '''<div id="gkdiag" style="position:fixed;left:6px;bottom:6px;z-index:2147483647;background:rgba(0,0,0,.85);color:#33ff66;font:12px/1.4 monospace;padding:6px 8px;border-radius:6px;white-space:pre;pointer-events:none">...</div>
<script id="gkdiag-script">
(function(){
  var d=document.getElementById('gkdiag');
  function t(){
    var r=document.getElementById('root');
    var vv=window.visualViewport?window.visualViewport.height:0;
    d.textContent='ih='+window.innerHeight+' vv='+vv+'\\niw='+window.innerWidth+' dpr='+window.devicePixelRatio+'\\nroot='+(r?Math.round(r.getBoundingClientRect().height):0)+' scr='+(window.screen?screen.height:0);
  }
  setInterval(t,500); t();
})();
</script>
'''
h = h.replace('</body>', blok + '</body>', 1) if '</body>' in h else h + blok
open(dst, 'w', encoding='utf-8', errors='surrogateescape').write(h)
print('  badge dipasang')
PY
docker cp /tmp/greedy.new.html "$C:$F" >/dev/null && docker exec $C sh -c "chown www-data:www-data $F; chmod 644 $F"
docker exec $C sh -c "grep -c 'gkdiag-script' $F | sed 's/^/badge terpasang: /'"
echo SELESAI
