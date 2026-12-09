#!/bin/sh
# Topup DANA menaikkan wealth level seperti kirim koin dari panel developer:
# menambah total_charge_coins dan memberi exp wealth (10% dari koin yang masuk).
set -e
C=appgo-appgo-app-1
docker cp $C:/app/app/Admin/Controllers/DanaRequestsController.php /tmp/DanaRequestsController.php
python3 - <<'PY'
p='/tmp/DanaRequestsController.php'
s=open(p).read()
if 'levels.award_exp' in s:
    print('blok wealth exp: sudah ada')
else:
    block = """
                // Topup menaikkan wealth level, sama seperti kirim koin dari panel developer.
                try {
                    \\Modules\\Wallet\\Support\\ChargeTotal::add($user->id, (int) $row->coins);
                    \\Modules\\Levels\\Support\\ExpSourceCatalog::register('dana.recharge', 'dana', 'dana.recharge', 'wealth', 0.1, null);
                    \\App\\Support\\FeatureCalls::call('levels.award_exp', 0, (int) $user->id, 'wealth', 'dana.recharge', (int) $row->coins, 'dana:'.$row->id);
                } catch (\\Throwable $e) {
                    \\Illuminate\\Support\\Facades\\Log::warning('dana wealth exp: ' . $e->getMessage());
                }
"""
    lines=s.split('\n'); out=[]; done=False
    for l in lines:
        out.append(l)
        if not done and 'CoinCredit::credit' in l and 'dana:' in l:
            out.extend(block.rstrip('\n').split('\n')); done=True
    if not done:
        print('ANCHOR TIDAK DITEMUKAN: tidak ada perubahan')
        raise SystemExit(1)
    open(p,'w').write('\n'.join(out))
    print('blok wealth exp disisipkan setelah CoinCredit')
PY
docker cp /tmp/DanaRequestsController.php $C:/tmp/DanaRequestsController.php
if docker exec $C sh -c "php -l /tmp/DanaRequestsController.php" >/tmp/lint.txt 2>&1; then
  cat /tmp/lint.txt
  docker cp /tmp/DanaRequestsController.php $C:/app/app/Admin/Controllers/DanaRequestsController.php
  docker exec $C php artisan optimize:clear >/dev/null 2>&1 || true
  docker exec $C php artisan octane:reload >/dev/null 2>&1 || true
  docker exec $C sh -c "grep -n 'award_exp' -B8 -A4 /app/app/Admin/Controllers/DanaRequestsController.php"
else
  cat /tmp/lint.txt
  echo "SYNTAX ERROR: berkas tidak dipasang, controller lama tetap dipakai"
fi
echo SELESAI
