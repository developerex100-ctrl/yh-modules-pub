#!/bin/sh
# Solusi bersih: game TIDAK ditambal. Halaman aslinya dimuat di dalam iframe berukuran
# tetap 390x844, lalu iframe itu yang diskalakan utuh ke kotak sheet (pinggir hitam).
# Game melihat viewport 390x844, jadi 100dvh-nya benar dan aset tidak bertabrakan.
C=appgo-appgo-app-1
W=390; H=844
for g in greedy crazyfruit; do
  F="/app/public/mini-game/$g/index.html"
  docker exec $C sh -c "test -f $F.bak && cp $F.bak $F && echo '$g: index.html dipulihkan ke asli'"
  docker exec $C sh -c "cat > /app/public/mini-game/$g/fit.html <<'HTML'
<!doctype html><html lang=\"id\"><head><meta charset=\"utf-8\">
<meta name=\"viewport\" content=\"width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no,viewport-fit=cover\">
<title>$g</title>
<style>html,body{margin:0;padding:0;height:100%%;background:#000;overflow:hidden}
#gk-frame{position:absolute;left:50%%;top:50%%;width:${W}px;height:${H}px;border:0;background:#000;transform-origin:center center}</style>
</head><body>
<iframe id=\"gk-frame\" src=\"./index.html\" scrolling=\"no\" frameborder=\"0\" allow=\"autoplay; fullscreen\"></iframe>
<script>
(function(){var W=$W,H=$H,f=document.getElementById('gk-frame');
if(location.search||location.hash){f.src='./index.html'+location.search+location.hash;}
function fit(){var s=Math.min(window.innerWidth/W,window.innerHeight/H);
f.style.transform='translate(-50%%,-50%%) scale('+s+')';}
window.addEventListener('resize',fit);window.addEventListener('orientationchange',fit);fit();})();
</script></body></html>
HTML"
  docker exec $C sh -c "chown www-data:www-data /app/public/mini-game/$g/fit.html; chmod 644 /app/public/mini-game/$g/fit.html"
  echo "  $g: fit.html dibuat"
done
echo "== arahkan all_games ke fit.html"
docker exec $C php artisan tinker --execute="
DB::table('all_games')->whereIn('id',[12,13])->update(['url'=>'https://api.yahllaachat.my.id/mini-game/greedy/fit.html']);
DB::table('all_games')->where('id',13)->update(['url'=>'https://api.yahllaachat.my.id/mini-game/crazyfruit/fit.html']);
foreach(DB::table('all_games')->whereIn('id',[11,12,13])->get(['id','name','url']) as \$r){echo \$r->id.' '.\$r->name.' '.\$r->url.PHP_EOL;}
" 2>&1 | tail -6
echo "== uji alamat"
for u in /mini-game/greedy/fit.html /mini-game/crazyfruit/fit.html; do printf "%-36s %s\n" "$u" "$(curl -s -o /dev/null -w '%{http_code}' "https://api.yahllaachat.my.id$u")"; done
echo SELESAI
