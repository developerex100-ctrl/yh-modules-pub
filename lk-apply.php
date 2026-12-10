<?php
// Menulis tiers + tilt baru untuk lucky cashback, lalu membuktikan hasilnya lewat modul sendiri.
$tiers = [3 => 6, 5 => 13, 10 => 20, 20 => 29, 50 => 260, 100 => 1060, 200 => 4000];
$tilt = 0;
$ok = false;

try {
    settings()->set('lucky_cashback_tiers', json_encode($tiers));
    settings()->set('lucky_cashback_tilt', $tilt);
    settings()->set('lucky_cashback_update_at', time());
    echo 'setelan ditulis lewat settings()' . PHP_EOL;
    $ok = true;
} catch (\Throwable $e) {
    echo 'settings() gagal: ' . $e->getMessage() . PHP_EOL;
}

if (! $ok) {
    // cadangan: tulis settings.json langsung
    $f = '/app/storage/app/settings.json';
    $fp = fopen($f, 'c+');
    if ($fp && flock($fp, LOCK_EX)) {
        $isi = stream_get_contents($fp);
        $d = json_decode($isi, true);
        if (is_array($d)) {
            $d['lucky_cashback_tiers'] = json_encode($tiers);
            $d['lucky_cashback_tilt'] = $tilt;
            $d['lucky_cashback_update_at'] = time();
            ftruncate($fp, 0);
            rewind($fp);
            fwrite($fp, json_encode($d));
            echo 'setelan ditulis langsung ke settings.json' . PHP_EOL;
            $ok = true;
        }
        flock($fp, LOCK_UN);
    }
    if ($fp) { fclose($fp); }
}

echo 'tiers sekarang: ' . settings()->get('lucky_cashback_tiers') . PHP_EOL;
echo 'tilt sekarang: ' . settings()->get('lucky_cashback_tilt') . PHP_EOL;
echo '--- peluang menurut modul ---' . PHP_EOL;
try {
    $c = new \Modules\LuckyCashback\Support\CashbackCurve(
        json_decode((string) settings()->get('lucky_cashback_tiers'), true),
        (float) settings()->get('lucky_cashback_return_percent'),
        (bool) settings()->get('lucky_cashback_base_enabled'),
        (float) settings()->get('lucky_cashback_base_min_percent'),
        (float) settings()->get('lucky_cashback_base_max_percent'),
        (float) settings()->get('lucky_cashback_base_curve'),
        (int) settings()->get('lucky_cashback_tilt'),
    );
    $total = 0.0;
    $balik = 0.0;
    foreach ($c->chances() as $m => $p) {
        $total += $p;
        $balik += $p * $m;
        echo 'x' . $m . ' 1 banding ' . round(1 / $p) . PHP_EOL;
    }
    echo 'menang total 1 banding ' . round(1 / $total) . PHP_EOL;
    echo 'balik ke pengirim ' . round(($balik + $c->baseAverage()) * 100, 2) . '%' . PHP_EOL;
} catch (\Throwable $e) {
    echo 'gagal menghitung: ' . $e->getMessage() . PHP_EOL;
}
