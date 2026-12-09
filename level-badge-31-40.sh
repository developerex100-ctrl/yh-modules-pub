#!/bin/sh
# Pasang logo LV.31 - LV.40 ke tangga level wealth (type 2) dan buat barisnya bila belum ada.
C=appgo-appgo-app-1
BASE=https://raw.githubusercontent.com/developerex100-ctrl/yh-modules-pub/HEAD/logos-lv
echo "== level sekarang (type 2 = wealth)"
docker exec $C php artisan tinker --execute="\$r=DB::table('level_tiers')->where('type',2)->orderBy('level')->get(['level','exp','img']); echo 'jumlah baris: '.\$r->count().' | level tertinggi: '.(\$r->max('level') ?: 0).PHP_EOL;"
echo "== tipe kolom exp"
docker exec $C php artisan tinker --execute="
\$t = DB::select('SHOW COLUMNS FROM level_tiers LIKE \'exp\'')[0]->Type ?? '';
if (stripos(\$t, 'bigint') === false) { DB::statement('ALTER TABLE level_tiers MODIFY exp BIGINT NOT NULL'); echo 'kolom exp dilebarkan ke BIGINT (sebelumnya '.\$t.')'.PHP_EOL; }
else { echo 'kolom exp sudah bigint'.PHP_EOL; }
"
echo "== salin logo"
docker exec $C sh -c "mkdir -p /app/storage/app/public/files"
for n in 31 32 33 34 35 36 37 38 39 40; do
  f="logo_lv_${n}.png"
  curl -fsSL "$BASE/LV.$n.png" -o "/tmp/$f" || { echo "LV.$n gagal diunduh"; continue; }
  docker cp "/tmp/$f" "$C:/app/storage/app/public/files/$f" >/dev/null && echo "LV.$n -> files/$f ($(( $(stat -c %s /tmp/$f) / 1024 )) KB)"
done
docker exec $C sh -c "chmod 644 /app/storage/app/public/files/logo_lv_*.png; chown www-data:www-data /app/storage/app/public/files/logo_lv_*.png 2>/dev/null || true"
echo "== pasang ke tangga level"
docker exec $C php artisan tinker --execute="
\$exps = [31=>31170000000,32=>40490000000,33=>52610000000,34=>68360000000,35=>88840000000,36=>115460000000,37=>150070000000,38=>195070000000,39=>253570000000,40=>329620000000];
\$fallback = DB::table('level_tiers')->where('type',2)->orderByDesc('level')->value('img');
foreach (\$exps as \$lv => \$exp) {
    \$img = 'files/logo_lv_'.\$lv.'.png';
    if (DB::table('level_tiers')->where('type',2)->where('level',\$lv)->exists()) {
        DB::table('level_tiers')->where('type',2)->where('level',\$lv)->update(['img'=>\$img,'updated_at'=>now()]);
        echo 'L'.\$lv.' gambar diganti'.PHP_EOL;
    } else {
        DB::table('level_tiers')->insert(['type'=>2,'level'=>\$lv,'exp'=>\$exp,'img'=>\$img ?: \$fallback,'di'=>0,'co'=>0,'name'=>'LV.'.\$lv,'created_at'=>now(),'updated_at'=>now()]);
        echo 'L'.\$lv.' dibuat (exp '.number_format(\$exp).')'.PHP_EOL;
    }
}
\Modules\Levels\Entities\LevelTier::flushLevelCaches();
echo 'cache level dibersihkan'.PHP_EOL;
"
echo "== hasil akhir"
docker exec $C php artisan tinker --execute="foreach(DB::table('level_tiers')->where('type',2)->orderBy('level')->get(['level','exp','img']) as \$r){echo 'L'.\$r->level.' = '.number_format(\$r->exp).' | '.\$r->img.PHP_EOL;}"
echo SELESAI
