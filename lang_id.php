<?php
$cols = collect(DB::select('SHOW COLUMNS FROM languages'))->pluck('Field')->all();
echo 'kolom: ' . implode(',', $cols) . PHP_EOL;
$en = DB::table('languages')->where('code', 'en')->first() ?: DB::table('languages')->first();
if (! $en) { echo "tidak ada baris sumber\n"; return; }
$data = (array) $en;
unset($data['id']);
foreach ($cols as $c) {
    if (in_array($c, ['id', 'created_at', 'updated_at'], true)) { continue; }
    $l = strtolower($c);
    if (str_contains($l, 'code') || $l === 'iso' || str_contains($l, 'locale')) { $data[$c] = 'id'; }
    elseif (str_contains($l, 'native') || str_contains($l, 'own')) { $data[$c] = 'Bahasa Indonesia'; }
    elseif ($l === 'name' || str_contains($l, 'title')) { $data[$c] = 'Indonesian'; }
    elseif (str_contains($l, 'rtl')) { $data[$c] = 0; }
    elseif (str_contains($l, 'direction')) { $data[$c] = 'ltr'; }
    elseif (str_contains($l, 'enable') || str_contains($l, 'active')) { $data[$c] = 1; }
    elseif ($c === 'deleted_at') { $data[$c] = null; }
}
$data['updated_at'] = now();
if (DB::table('languages')->where('code', 'id')->exists()) {
    DB::table('languages')->where('code', 'id')->update($data);
    echo "bahasa id: diperbarui\n";
} else {
    if (in_array('created_at', $cols, true)) { $data['created_at'] = now(); }
    DB::table('languages')->insert($data);
    echo "bahasa id: ditambahkan\n";
}
foreach (DB::table('languages')->get() as $r) {
    echo json_encode($r) . PHP_EOL;
}
