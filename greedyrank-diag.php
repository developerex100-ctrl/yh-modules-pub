<?php
require '/app/vendor/autoload.php';
$app = require '/app/bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

foreach (['mini_game_greedy_bets', 'mini_game_greedy_rounds'] as $t) {
    echo "== $t ==" . PHP_EOL;
    if (! Schema::hasTable($t)) { echo "tidak ada" . PHP_EOL; continue; }
    echo 'kolom: ' . implode(', ', Schema::getColumnListing($t)) . PHP_EOL;
    echo 'baris: ' . DB::table($t)->count() . ' | 7 hari: ' . DB::table($t)->where('created_at', '>=', now()->subDays(7))->count() . PHP_EOL;
    foreach (DB::table($t)->orderByDesc('id')->limit(2)->get() as $r) {
        echo mb_substr(json_encode($r, JSON_UNESCAPED_UNICODE), 0, 230) . PHP_EOL;
    }
}

echo "== menang gredy di coin_game_users ==" . PHP_EOL;
echo 'game 12/greedy: ' . DB::table('coin_game_users')->whereIn('game_id', ['12', 'greedy'])->count() . PHP_EOL;

echo "== kode yang menulis gredy ==" . PHP_EOL;
$hits = [];
foreach (['/app/app', '/app/Modules', '/app/routes'] as $dir) {
    if (! is_dir($dir)) { continue; }
    $it = new RecursiveIteratorIterator(new RecursiveDirectoryIterator($dir, FilesystemIterator::SKIP_DOTS));
    foreach ($it as $f) {
        if ($f->getExtension() !== 'php') { continue; }
        if (strpos((string) file_get_contents($f->getPathname()), 'mini_game_greedy') !== false) { $hits[] = $f->getPathname(); }
    }
}
echo $hits ? implode(PHP_EOL, $hits) : 'tidak ditemukan' . PHP_EOL;
echo PHP_EOL;
