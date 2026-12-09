#!/bin/sh
# Menambah tangga level wealth (type 2) level 3 sampai 20.
# Ambang exp kumulatif; level 1 = 1 dan level 2 = 500.000 dibiarkan apa adanya.
set -e
C=appgo-appgo-app-1
echo "== level sekarang (type 2 = wealth)"
docker exec $C php artisan tinker --execute="foreach(DB::table('level_tiers')->where('type',2)->orderBy('level')->get(['level','exp','img']) as \$r){echo 'L'.\$r->level.' exp='.\$r->exp.' img='.(\$r->img ?: '-').PHP_EOL;}"
echo "== tipe kolom exp"
docker exec $C php artisan tinker --execute="print_r(DB::select('SHOW COLUMNS FROM level_tiers LIKE \'exp\''));"
echo "== menambah level 3-20"
docker exec $C php artisan tinker --execute="
\$exps = [3=>2000000, 4=>5000000, 5=>10000000, 6=>17000000, 7=>27000000, 8=>42000000, 9=>63000000, 10=>92000000, 11=>133000000, 12=>188000000, 13=>260000000, 14=>355000000, 15=>480000000, 16=>640000000, 17=>845000000, 18=>1105000000, 19=>1430000000, 20=>1830000000];
\$img = DB::table('level_tiers')->where('type',2)->orderByDesc('level')->value('img');
\$max = (int) DB::table('level_tiers')->where('type',2)->max('exp');
foreach (\$exps as \$lv => \$exp) {
    if (DB::table('level_tiers')->where('type',2)->where('level',\$lv)->exists()) { echo 'L'.\$lv.' sudah ada, dilewati'.PHP_EOL; continue; }
    if (\$exp <= \$max) { echo 'L'.\$lv.' dilewati: exp harus di atas '.\$max.PHP_EOL; continue; }
    DB::table('level_tiers')->insert(['type'=>2,'level'=>\$lv,'exp'=>\$exp,'img'=>\$img,'di'=>0,'co'=>0,'name'=>'LV.'.\$lv,'created_at'=>now(),'updated_at'=>now()]);
    echo 'L'.\$lv.' = '.number_format(\$exp).PHP_EOL;
}
\Modules\Levels\Entities\LevelTier::flushLevelCaches();
echo 'cache level dibersihkan'.PHP_EOL;
"
echo "== hasil akhir"
docker exec $C php artisan tinker --execute="foreach(DB::table('level_tiers')->where('type',2)->orderBy('level')->get(['level','exp']) as \$r){echo 'L'.\$r->level.' = '.number_format(\$r->exp).PHP_EOL;}"
echo SELESAI
