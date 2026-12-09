<?php
require '/app/vendor/autoload.php';
$app = require '/app/bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

echo "== pengaturan mini game ==" . PHP_EOL;
if (Schema::hasTable('mini_game_settings')) {
    echo 'kolom: ' . implode(', ', Schema::getColumnListing('mini_game_settings')) . PHP_EOL;
    foreach (DB::table('mini_game_settings')->get() as $r) {
        echo mb_substr(json_encode($r, JSON_UNESCAPED_UNICODE), 0, 260) . PHP_EOL;
    }
}

echo PHP_EOL . "== kode yang mengirim 'terlalu besar' ==" . PHP_EOL;
$hits = [];
foreach (['/app/app', '/app/Modules', '/app/routes', '/app/resources'] as $dir) {
    if (! is_dir($dir)) { continue; }
    $it = new RecursiveIteratorIterator(new RecursiveDirectoryIterator($dir, FilesystemIterator::SKIP_DOTS));
    foreach ($it as $f) {
        if (! in_array($f->getExtension(), ['php', 'json'], true)) { continue; }
        $c = (string) file_get_contents($f->getPathname());
        if (stripos($c, 'terlalu besar') !== false) { $hits[$f->getPathname()] = $c; }
    }
}
if (! $hits) { echo "tidak ditemukan" . PHP_EOL; }
foreach ($hits as $path => $c) {
    echo $path . PHP_EOL;
    $lines = explode("\n", $c);
    foreach ($lines as $i => $l) {
        if (stripos($l, 'terlalu besar') !== false) {
            for ($k = max(0, $i - 7); $k <= min(count($lines) - 1, $i + 1); $k++) {
                echo '  ' . ($k + 1) . ': ' . rtrim(mb_substr($lines[$k], 0, 150)) . PHP_EOL;
            }
            echo '  ----' . PHP_EOL;
        }
    }
}
