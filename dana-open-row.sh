#!/bin/sh
set -e
C=appgo-appgo-app-1
docker cp $C:/app/app/Http/Controllers/DanaPayController.php /tmp/DanaPayController.php
docker cp $C:/app/routes/qris-web.php /tmp/qris-web.php
cat > /tmp/DanaRequestRow.php <<'PHP'
<?php
namespace App\Payments;
use Illuminate\Support\Facades\DB;
final class DanaRequestRow
{
    public static function stamp(int $coinLogId): void
    {
        if ($coinLogId < 1) { return; }
        $charge = DB::table('dana_charges')->where('coin_log_id', $coinLogId)->first();
        if (! $charge) { return; }
        if (DB::table('dana_requests')->where('charge_id', $coinLogId)->exists()) { return; }
        DB::table('dana_requests')->insert([
            'charge_id' => $coinLogId,
            'user_id' => (int) $charge->user_id,
            'uid' => '',
            'amount' => (int) round((float) $charge->amount),
            'coins' => (int) $charge->coins,
            'status' => 'pending',
            'created_at' => now(),
            'updated_at' => now(),
        ]);
    }
}
PHP
python3 - <<'PY'
import re
p='/tmp/DanaPayController.php'; s=open(p).read()
s='\n'.join(l for l in s.split('\n') if 'DanaRequestRow::stamp' not in l)
s=re.sub(r"public function submit\([^)]*\)[^{]*\{", lambda m: m.group(0)+"\n        \\App\\Payments\\DanaRequestRow::stamp((int) request()->route('id'));", s, count=1)
if 'function opened(' not in s:
    i=s.rstrip().rfind('}')
    method="""
    /** Pembeli menekan "Buka aplikasi DANA": barulah baris persetujuan dicatat. */
    public function opened($id)
    {
        \\App\\Payments\\DanaRequestRow::stamp((int) $id);

        return response()->json(['ok' => true]);
    }
"""
    s=s[:i]+method+s[i:]
open(p,'w').write(s)
print('controller: submit stamp =', s.count('DanaRequestRow::stamp'), '| opened =', s.count('function opened('))
r='/tmp/qris-web.php'; t=open(r).read()
if '/bayar/{id}/opened' not in t:
    t=t.rstrip()+"\nRoute::get('/bayar/{id}/opened', [\\App\\Http\\Controllers\\DanaPayController::class, 'opened'])->where('id', '[0-9]{1,18}');\n"
    open(r,'w').write(t)
print('route opened:', '/bayar/{id}/opened' in t)
PY
docker cp /tmp/DanaRequestRow.php $C:/app/app/Payments/DanaRequestRow.php
docker cp /tmp/DanaPayController.php $C:/app/app/Http/Controllers/DanaPayController.php
docker cp /tmp/qris-web.php $C:/app/routes/qris-web.php
docker exec $C sh -c "php -l /app/app/Payments/DanaRequestRow.php && php -l /app/app/Http/Controllers/DanaPayController.php && php -l /app/routes/qris-web.php"
docker exec $C php artisan optimize:clear
docker exec $C php artisan octane:reload
echo SELESAI
