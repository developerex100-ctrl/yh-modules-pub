<?php
require '/app/vendor/autoload.php';
$app = require '/app/bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

function out($k, $v) { echo str_pad($k, 16) . ': ' . (is_scalar($v) ? $v : json_encode($v)) . PHP_EOL; }

echo "== 1. MODUL TERPASANG ==" . PHP_EOL;
$dirs = array_values(array_filter(scandir('/app/Modules'), fn ($d) => $d !== '.' && $d !== '..'));
out('modul', implode(', ', $dirs));

echo "== 2. RANKING 'lucky' ==" . PHP_EOL;
$hist = app(\Modules\Ranking\Ports\ScoreHistories::class);
out('ada penyedia', $hist->serves('lucky') ? 'YA' : 'TIDAK');
$ref = new ReflectionClass($hist);
$p = $ref->getStaticProperties();
$list = [];
foreach (($p['histories'] ?? []) as $h) { $list[] = class_basename($h) . ' => ' . implode('|', $h->sections()); }
out('penyedia', $list ? implode(' ; ', $list) : 'kosong');

echo "== 3. TABEL LUCKY ==" . PHP_EOL;
$tables = array_map(fn ($r) => array_values((array) $r)[0], DB::select("show tables like '%lucky%'"));
out('tabel', implode(', ', $tables));
$rounds = null;
foreach ($tables as $t) { if (stripos($t, 'round') !== false) { $rounds = $t; break; } }
out('tabel round', $rounds ?: 'tidak ada');

if ($rounds) {
    out('kolom', implode(', ', Schema::getColumnListing($rounds)));
    out('total baris', DB::table($rounds)->count());
    $since = now()->subDays(7);
    out('7 hari', DB::table($rounds)->where('created_at', '>=', $since)->count());
    $col = null;
    foreach (['user_id', 'uid', 'sender_id', 'member_id'] as $c) {
        if (in_array($c, Schema::getColumnListing($rounds), true)) { $col = $c; break; }
    }
    out('kolom user', $col ?: '?');
    if ($col) {
        out('pengirim 7h', DB::table($rounds)->where('created_at', '>=', $since)->distinct()->count($col));
        out('top3 biaya', DB::table($rounds)->select($col, DB::raw('SUM(biaya) as total'))
            ->where('created_at', '>=', $since)->groupBy($col)->orderByDesc('total')->limit(3)->get()->toArray());
    }
    out('contoh', DB::table($rounds)->orderByDesc('id')->limit(2)->get()->toArray());
}

echo "== 4. GIFT LOGS LUCKY ==" . PHP_EOL;
out('type 6 7hari', DB::table('gift_logs')->join('gifts', 'gifts.id', '=', 'gift_logs.giftId')
    ->where('gifts.type', 6)->where('gift_logs.created_at', '>=', now()->subDays(7))->count());
