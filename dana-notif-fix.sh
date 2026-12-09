#!/bin/sh
set -e
C=appgo-appgo-app-1
docker cp $C:/app/app/Admin/Controllers/DanaRequestsController.php /tmp/DanaRequestsController.php
docker exec $C sh -c "test -f /app/Modules/PaymentGateways/Services/ChargeNotifier.php && echo 'ChargeNotifier: ada' || echo 'ChargeNotifier: TIDAK ADA'"
python3 - <<'PY'
p='/tmp/DanaRequestsController.php'
lines=open(p).read().split('\n')
dead=None
for i,l in enumerate(lines):
    if "request()->route('id')" in l and '->first();' in l:
        dead=i; break
if dead is not None:
    start=dead
    while start>0 and lines[start].strip()!='try {': start-=1
    end=dead
    while end<len(lines) and "Log::warning('recharge notice:" not in lines[end]: end+=1
    end+=1
    while end<len(lines) and lines[end].strip()!='}': end+=1
    del lines[start:end+1]
    print('blok notif lama (tidak pernah jalan) dibuang')
if any('->chargeAction(' in l for l in lines):
    print('blok notif baru: sudah ada')
else:
    tx=None
    for i,l in enumerate(lines):
        if 'DB::transaction(function' in l: tx=i; break
    if tx is None:
        print('DB::transaction tidak ditemukan, tidak ada perubahan'); raise SystemExit(1)
    j=tx
    while j<len(lines) and lines[j].strip()!='});': j+=1
    block='''
        // Notifikasi koin masuk untuk pembeli (push + pesan di lonceng app).
        try {
            if ($user && (int) $row->coins > 0) {
                app(\\Modules\\PaymentGateways\\Services\\ChargeNotifier::class)
                    ->chargeAction($user, (object) ['amount' => (int) $row->coins], 'DANA', null, (int) $row->coins);
            }
        } catch (\\Throwable $e) {
            \\Illuminate\\Support\\Facades\\Log::warning('recharge notice: ' . $e->getMessage());
        }
'''.split('\n')
    lines[j+1:j+1]=block
    print('blok notif baru disisipkan setelah transaksi koin')
open(p,'w').write('\n'.join(lines))
PY
docker cp /tmp/DanaRequestsController.php $C:/app/app/Admin/Controllers/DanaRequestsController.php
docker exec $C sh -c "php -l /app/app/Admin/Controllers/DanaRequestsController.php"
docker exec $C php artisan optimize:clear
docker exec $C php artisan octane:reload
docker exec $C sh -c "grep -n 'chargeAction' -B4 -A4 /app/app/Admin/Controllers/DanaRequestsController.php"
echo SELESAI
