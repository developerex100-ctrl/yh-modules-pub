<?php
require '/app/vendor/autoload.php';
$app = require '/app/bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

echo "== 1. coin_game_users per tipe ==" . PHP_EOL;
foreach ([0, 1] as $type) {
    $all = DB::table('coin_game_users')->where('type', $type)->count();
    $d1 = DB::table('coin_game_users')->where('type', $type)->where('created_at', '>=', now()->subDay())->count();
    $d7 = DB::table('coin_game_users')->where('type', $type)->where('created_at', '>=', now()->subDays(7))->count();
    echo ($type === 0 ? 'taruhan ' : 'menang  ') . ": total $all | 24 jam $d1 | 7 hari $d7" . PHP_EOL;
}

echo "== 2. baris terakhir ==" . PHP_EOL;
foreach (DB::table('coin_game_users')->orderByDesc('id')->limit(6)->get() as $r) {
    echo "id {$r->id} | user {$r->user_id} | tipe {$r->type} | koin {$r->coins} | game " . ($r->game_id ?? '-') . " | {$r->created_at}" . PHP_EOL;
}

echo "== 3. penanda menang game web ==" . PHP_EOL;
if (Schema::hasTable('f_games_utd__game_win_marks')) {
    echo 'total: ' . DB::table('f_games_utd__game_win_marks')->count()
        . ' | 7 hari: ' . DB::table('f_games_utd__game_win_marks')->where('created_at', '>=', now()->subDays(7))->count() . PHP_EOL;
    foreach (DB::table('f_games_utd__game_win_marks')->orderByDesc('id')->limit(3)->get() as $r) {
        echo "user {$r->user_id} | koin {$r->coins} | game " . ($r->game_id ?? '-') . " | {$r->created_at}" . PHP_EOL;
    }
} else {
    echo "tabel tidak ada" . PHP_EOL;
}

echo "== 4. daftar game ==" . PHP_EOL;
foreach (DB::table('games')->select('id', 'name', 'status')->orderBy('id')->limit(12)->get() as $g) {
    echo "id {$g->id} | " . (is_string($g->name) ? $g->name : json_encode($g->name)) . " | status " . ($g->status ?? '-') . PHP_EOL;
}
