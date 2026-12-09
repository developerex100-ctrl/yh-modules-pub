#!/bin/sh
# lucky-diag2.sh  (hanya membaca, tidak mengubah apa pun)
APP=appgo-appgo-app-1
echo "=== 1. pool dan 12 ronde terakhir ==="
docker exec "$APP" php artisan tinker --execute='$p=DB::table("lucky_gift_pool")->where("id",1)->first(); echo "pool=".($p->balance ?? "-")." cap=".($p->daily_win_cap ?? "-")."\n"; foreach(DB::table("lucky_gift_rounds")->orderByDesc("id")->limit(12)->get() as $r){ echo $r->id." bet=".$r->bet_total." x".round($r->multiplier_bps/10000,2)." win=".$r->win_total."\n"; }'
echo
echo "=== 2. modul cashback ada di server? ==="
docker exec "$APP" sh -lc 'ls /var/www/html/Modules 2>/dev/null | head -40'
echo
echo "=== 3. di mana kemenangan diputuskan ==="
docker exec "$APP" sh -lc 'grep -rln "multiplier" /var/www/html/Modules/LuckyCashback --include=*.php 2>/dev/null | head -20'
echo
echo "=== 4. aturan pool pada modul itu ==="
docker exec "$APP" sh -lc 'grep -rn "balance\|pool" /var/www/html/Modules/LuckyCashback --include=*.php 2>/dev/null | grep -i "win\|balance\|pool" | head -25'
