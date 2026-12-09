#!/bin/sh
# Pasang logo LV.11 - LV.20 (versi kecil 17-20 KB) langsung ke tangga level wealth,
# sekaligus membuat baris level 3-20 yang belum ada.
set -e
C=appgo-appgo-app-1
BASE=https://raw.githubusercontent.com/developerex100-ctrl/yh-modules-pub/HEAD/logos-lv
echo "== level sekarang (type 2 = wealth)"
docker exec $C php artisan tinker --execute="foreach(DB::table('level_tiers')->where('type',2)->orderBy('level')->get(['level','exp','img']) as \$r){echo 'L'.\$r->level.' exp='.\$r->exp.' img='.(\$r->img ?: '-').PHP_EOL;}"
echo "== siapkan folder gambar"
docker exec $C sh -c "mkdir -p /app/storage/app/public/files"
docker exec $C sh -c "ls -ld /app/public/storage 2>/dev/null || (php artisan storage:link >/dev/null 2>&1 && echo 'storage:link dibuat')"
echo "== salin logo"
for n in 11 12 13 14 15 16 17 18 19 20; do
  f="logo_lv_${n}.png"
  curl -fsSL "$BASE/LV.$n.png" -o "/tmp/$f"
  docker cp "/tmp/$f" "$C:/app/storage/app/public/files/$f" >/dev/null
  echo "LV.$n -> files/$f ($(( $(stat -c %s /tmp/$f) / 1024 )) KB)"
done
docker exec $C sh -c "chmod 644 /app/storage/app/public/files/logo_lv_*.png; chown www-data:www-data /app/storage/app/public/files/logo_lv_*.png 2>/dev/null || true"
echo "== pasang ke tangga level"
docker exec $C php artisan tinker --execute="
\$exps = [3=>2000000, 4=>5000000, 5=>10000000, 6=>17000000, 7=>27000000, 8=>42000000, 9=>63000000, 10=>92000000, 11=>133000000, 12=>188000000, 13=>260000000, 14=>355000000, 15=>480000000, 16=>640000000, 17=>845000000, 18=>1105000000, 19=>1430000000, 20=>1830000000];
\$fallback = DB::table('level_tiers')->where('type',2)->orderByDesc('level')->value('img');
foreach (\$exps as \$lv => \$exp) {
    \$ada = DB::table('level_tiers')->where('type',2)->where('level',\$lv)->exists();
    \$img = \$lv >= 11 ? 'files/logo_lv_'.\$lv.'.png' : null;
    if (\$ada) {
        if (\$img) { DB::table('level_tiers')->where('type',2)->where('level',\$lv)->update(['img'=>\$img,'updated_at'=>now()]); echo 'L'.\$lv.' gambar diganti'.PHP_EOL; }
        else { echo 'L'.\$lv.' sudah ada'.PHP_EOL; }
        continue;
    }
    DB::table('level_tiers')->insert(['type'=>2,'level'=>\$lv,'exp'=>\$exp,'img'=>\$img ?: \$fallback,'di'=>0,'co'=>0,'name'=>'LV.'.\$lv,'created_at'=>now(),'updated_at'=>now()]);
    echo 'L'.\$lv.' dibuat'.(\$img ? ' dengan gambar' : ' (gambar sementara)').PHP_EOL;
}
\Modules\Levels\Entities\LevelTier::flushLevelCaches();
echo 'cache level dibersihkan'.PHP_EOL;
"
echo "== hasil akhir"
docker exec $C php artisan tinker --execute="foreach(DB::table('level_tiers')->where('type',2)->orderBy('level')->get(['level','exp','img']) as \$r){echo 'L'.\$r->level.' = '.number_format(\$r->exp).' | '.\$r->img.PHP_EOL;}"
echo SELESAI
