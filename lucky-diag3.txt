#!/bin/sh
# lucky-diag3.sh  (hanya membaca)
APP=appgo-appgo-app-1
echo "== A. pool + 6 ronde terakhir =="
docker exec "$APP" php artisan tinker --execute='$p=DB::table("lucky_gift_pool")->where("id",1)->first(); echo "pool=".($p->balance??"-")." cap=".($p->daily_win_cap??"-")."\n"; foreach(DB::table("lucky_gift_rounds")->orderByDesc("id")->limit(6)->get() as $r){echo $r->id."|bet".$r->bet_total."|x".round($r->multiplier_bps/10000,2)."|win".$r->win_total."\n";}'
echo "== B. lokasi modul cashback =="
docker exec "$APP" sh -lc 'find / -type d -name "LuckyCashback" 2>/dev/null | head -5'
find /opt /var/www -type d -name "LuckyCashback" 2>/dev/null | head -5
echo "== C. aturan kemenangan di modul =="
D=$(docker exec "$APP" sh -lc 'find / -type d -name "LuckyCashback" 2>/dev/null | head -1' | tr -d '\r')
if [ -n "$D" ]; then
  echo "dir: $D"
  docker exec "$APP" sh -lc "grep -rn 'multiplier' $D --include=*.php | head -30"
else
  echo "modul tidak ada di container, cek di host"
  H=$(find /opt /var/www -type d -name "LuckyCashback" 2>/dev/null | head -1)
  echo "host dir: $H"
  [ -n "$H" ] && grep -rn 'multiplier' "$H" --include=*.php | head -30
fi
