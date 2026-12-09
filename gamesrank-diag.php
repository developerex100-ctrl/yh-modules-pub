<?php
require '/app/vendor/autoload.php';
$app = require '/app/bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Modules\Ranking\Services\RankingScoreService;

$svc = app(RankingScoreService::class);
$periods = ['hourly', 'daily', 'weekly', 'monthly'];

echo "== 1. PAPAN SEKARANG ==" . PHP_EOL;
foreach (['games', 'lucky'] as $section) {
    foreach ($periods as $p) {
        $rows = $svc->topN($section, $p, 3);
        $top = $rows ? array_map(fn ($r) => $r['member'] . '=' . (int) $r['score'], array_slice($rows, 0, 2)) : [];
        echo str_pad("$section/$p", 16) . ': ' . count($rows) . ' anggota' . ($top ? ' | ' . implode(' ', $top) : '') . PHP_EOL;
    }
}

echo "== 2. TABEL MENANG GAME ==" . PHP_EOL;
foreach (['coin_game_users', 'coin_game_users_archive', 'coin_game_users_daily_aggregated'] as $t) {
    if (! Schema::hasTable($t)) { echo str_pad($t, 32) . ": TIDAK ADA" . PHP_EOL; continue; }
    $line = str_pad($t, 32) . ': ' . DB::table($t)->count() . ' baris';
    if ($t !== 'coin_game_users_daily_aggregated') {
        $line .= ' | type1 7h: ' . DB::table($t)->where('type', 1)->where('created_at', '>=', now()->subDays(7))->count();
        $last = DB::table($t)->max('created_at');
        $line .= ' | terakhir: ' . ($last ?: '-');
    } else {
        $line .= ' | date terakhir: ' . (DB::table($t)->max('date') ?: '-');
    }
    echo $line . PHP_EOL;
}

echo "== 3. BACKFILL GAMES ==" . PHP_EOL;
Artisan::call('ranking:backfill', ['section' => 'games']);
echo trim(Artisan::output()) . PHP_EOL;

echo "== 4. PAPAN GAMES SESUDAH BACKFILL ==" . PHP_EOL;
foreach ($periods as $p) {
    $rows = $svc->topN('games', $p, 3);
    $top = $rows ? array_map(fn ($r) => $r['member'] . '=' . (int) $r['score'], array_slice($rows, 0, 2)) : [];
    echo str_pad("games/$p", 16) . ': ' . count($rows) . ' anggota' . ($top ? ' | ' . implode(' ', $top) : '') . PHP_EOL;
}

echo "== 5. JADWAL RANKING ==" . PHP_EOL;
Artisan::call('schedule:list');
$out = Artisan::output();
$found = 0;
foreach (explode("\n", $out) as $l) {
    if (stripos($l, 'ranking') !== false) { echo trim($l) . PHP_EOL; $found++; }
}
if ($found === 0) { echo "ranking:backfill TIDAK terjadwal" . PHP_EOL; }
