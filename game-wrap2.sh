#!/bin/sh
# Menulis ulang fit.html dengan ukuran desain sesuai argumen.
#   argumen 1 = lebar desain, argumen 2 = tinggi desain
# Contoh: sh game-wrap2.sh 340 452
W=${1:-340}
H=${2:-452}
C=appgo-appgo-app-1
echo "desain=${W}x${H}"
for g in greedy crazyfruit; do
  docker exec $C sh -c "test -d /app/public/mini-game/$g" || { echo "tidak ada folder $g"; continue; }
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
  echo "  $g/fit.html ditulis ${W}x${H}"
done
echo "== alamat"
for g in greedy crazyfruit; do printf "%-34s %s\n" "/mini-game/$g/fit.html" "$(curl -s -o /dev/null -w '%{http_code}' https://api.yahllaachat.my.id/mini-game/$g/fit.html)"; done
docker exec $C sh -c "grep -o 'width:[0-9]*px;height:[0-9]*px' /app/public/mini-game/crazyfruit/fit.html | head -1"
echo SELESAI
