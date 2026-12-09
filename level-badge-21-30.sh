#!/bin/sh
# Pasang logo LV.11 - LV.30 ke tangga level wealth (type 2) dan buat baris level yang belum ada.
# Tidak memakai set -e: setiap langkah dicetak supaya kelihatan kalau ada yang gagal.
C=appgo-appgo-app-1
BASE=https://raw.githubusercontent.com/developerex100-ctrl/yh-modules-pub/HEAD/logos-lv
echo "== level sekarang (type 2 = wealth)"
docker exec $C php artisan tinker --execute="\$r=DB::table('level_tiers')->where('type',2)->orderBy('level')->get(['level','exp','img']); echo 'jumlah baris: '.\$r->count().' | level tertinggi: '.(\$r->max('level') ?: 0).PHP_EOL; foreach(\$r as \$x){echo 'L'.\$x->level.' exp='.\$x->exp.' img='.(\$x->img ?: '-').PHP_EOL;}"
echo "== tipe kolom exp"
docker exec $C php artisan tinker --execute="foreach(DB::select('SHOW COLUMNS FROM level_tiers LIKE \'exp\'') as \$c){echo \$c->Type.PHP_EOL;}"
docker exec $C php artisan tinker --execute="
\$t = DB::select('SHOW COLUMNS FROM level_tiers LIKE \'exp\'')[0]->Type ?? '';
if (stripos(\$t, 'bigint') === false) {
    DB::statement('ALTER TABLE level_tiers MODIFY exp BIGINT NOT NULL');
    echo 'kolom exp dilebarkan ke BIGINT (sebelumnya '.\$t.')'.PHP_EOL;
} else { echo 'kolom exp sudah bigint'.PHP_EOL; }
"
echo "== salin logo"
docker exec $C sh -c "mkdir -p /app/storage/app/public/files"
for n in 21 22 23 24 25 26 27 28 29 30; do
  f="logo_lv_${n}.png"
  curl -fsSL "$BASE/LV.$n.png" -o "/tmp/$f" || { echo "LV.$n gagal diunduh"; continue; }
  docker cp "/tmp/$f" "$C:/app/storage/app/public/files/$f" >/dev/null && echo "LV.$n -> files/$f ($(( $(stat -c %s /tmp/$f) / 1024 )) KB)"
done
docker exec $C sh -c "chmod 644 /app/storage/app/public/files/logo_lv_*.png; chown www-data:www-data /app/storage/app/public/files/logo_lv_*.png 2>/dev/null || true"
echo "== pasang ke tangga level"
docker exec $C php artisan tinker --execute="
\$exps = [3=>2000000,4=>5000000,5=>10000000,6=>17000000,7=>27000000,8=>42000000,9=>63000000,10=>92000000,11=>133000000,12=>188000000,13=>260000000,14=>355000000,15=>480000000,16=>640000000,17=>845000000,18=>1105000000,19=>1430000000,20=>1830000000,21=>2350000000,22=>3026000000,23=>3905000000,24=>5048000000,25=>6534000000,26=>8465000000,27=>10975000000,28=>14239000000,29=>18482000000,30=>23998000000];
\$fallback = DB::table('level_tiers')->where('type',2)->orderByDesc('level')->value('img');
foreach (\$exps as \$lv => \$exp) {
    \$ada = DB::table('level_tiers')->where('type',2)->where('level',\$lv)->exists();
    \$img = \$lv >= 11 ? 'files/logo_lv_'.\$lv.'.png' : null;
    if (\$ada) {
        if (\$img) { DB::table('level_tiers')->where('type',2)->where('level',\$lv)->update(['img'=>\$img,'updated_at'=>now()]); echo 'L'.\$lv.' gambar diganti'.PHP_EOL; }
        continue;
    }
    DB::table('level_tiers')->insert(['type'=>2,'level'=>\$lv,'exp'=>\$exp,'img'=>\$img ?: \$fallback,'di'=>0,'co'=>0,'name'=>'LV.'.\$lv,'created_at'=>now(),'updated_at'=>now()]);
    echo 'L'.\$lv.' dibuat (exp '.number_format(\$exp).')'.PHP_EOL;
}
\Modules\Levels\Entities\LevelTier::flushLevelCaches();
echo 'cache level dibersihkan'.PHP_EOL;
"
echo "== hasil akhir"
docker exec $C php artisan tinker --execute="foreach(DB::table('level_tiers')->where('type',2)->orderBy('level')->get(['level','exp','img']) as \$r){echo 'L'.\$r->level.' = '.number_format(\$r->exp).' | '.\$r->img.PHP_EOL;}"
echo SELESAI
