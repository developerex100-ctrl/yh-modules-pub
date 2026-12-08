#!/bin/sh
set -e
C=appgo-appgo-app-1
docker cp $C:/app/app/Admin/Controllers/DanaRequestsController.php /tmp/DanaRequestsController.php
python3 - <<'PY'
import re
p='/tmp/DanaRequestsController.php'; s=open(p).read()
if 'recharge notice:' in s:
    print('controller: notif sudah ada')
else:
    m=re.search(r'public function approve\s*\(', s)
    if not m:
        print('controller: approve() tidak ditemukan'); raise SystemExit(1)
    i=s.index('{', m.end()); depth=0; j=i
    while j < len(s):
        if s[j]=='{': depth+=1
        elif s[j]=='}':
            depth-=1
            if depth==0: break
        j+=1
    block="""
        try {
            $row = \\Illuminate\\Support\\Facades\\DB::table('dana_requests')->where('id', (int) request()->route('id'))->first();
            if ($row && ! in_array((string) $row->status, ['pending', 'rejected'], true)) {
                $buyer = \\App\\Models\\User::query()->whereKey((int) $row->user_id)->first();
                if ($buyer) {
                    app(\\Modules\\PaymentGateways\\Services\\ChargeNotifier::class)
                        ->chargeAction($buyer, (object) ['amount' => (int) $row->coins], 'DANA', null, (int) $row->coins);
                }
            }
        } catch (\\Throwable $e) {
            \\Illuminate\\Support\\Facades\\Log::warning('recharge notice: ' . $e->getMessage());
        }
"""
    s=s[:j]+block+s[j:]
    open(p,'w').write(s)
    print('controller: notif recharge ditambah')
PY
docker cp /tmp/DanaRequestsController.php $C:/app/app/Admin/Controllers/DanaRequestsController.php
docker exec $C sh -c "php -l /app/app/Admin/Controllers/DanaRequestsController.php"
docker exec $C php artisan optimize:clear
docker exec $C php artisan octane:reload
echo SELESAI
