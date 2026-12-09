<?php
require '/app/vendor/autoload.php';
$app = require '/app/bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

$tables = array_map(fn ($r) => array_values((array) $r)[0], DB::select("show tables like '%game%'"));
echo "== TABEL GAME ==" . PHP_EOL . implode(', ', $tables) . PHP_EOL . PHP_EOL;

foreach ($tables as $t) {
    $cols = Schema::getColumnListing($t);
    if (! in_array('url', $cols, true)) { continue; }
    echo "== $t ==" . PHP_EOL;
    echo 'kolom: ' . implode(', ', array_slice($cols, 0, 18)) . PHP_EOL;
    $rows = DB::table($t)->select(array_values(array_intersect(['id', 'name', 'title', 'url', 'screen_mode', 'status', 'type'], $cols)))->limit(12)->get();
    foreach ($rows as $r) {
        $line = [];
        foreach ((array) $r as $k => $v) {
            if ($k === 'url') { $v = mb_substr((string) $v, 0, 90); }
            $line[] = $k . '=' . (is_scalar($v) ? $v : json_encode($v));
        }
        echo implode(' | ', $line) . PHP_EOL;
    }
    echo PHP_EOL;
}
