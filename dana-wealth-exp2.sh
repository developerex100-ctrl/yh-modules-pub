#!/bin/sh
# Perbaikan kedua: sumber exp harus milik fitur yang dikenal (wallet), bukan 'dana',
# karena ExpSourceCatalog menyaring sumber lewat FeatureSwitch::ownerOn().
set -e
C=appgo-appgo-app-1
docker cp $C:/app/app/Admin/Controllers/DanaRequestsController.php /tmp/DanaRequestsController.php
python3 - <<'PY'
p='/tmp/DanaRequestsController.php'
s=open(p).read()
if 'wallet.dana_recharge' in s:
    print('sumber exp: sudah memakai wallet.dana_recharge')
else:
    old_reg = "\\Modules\\Levels\\Support\\ExpSourceCatalog::register('dana.recharge', 'dana', 'dana.recharge', 'wealth', 0.1, null);"
    new_reg = "\\Modules\\Levels\\Support\\ExpSourceCatalog::register('wallet.dana_recharge', 'wallet', 'wallet.dana_recharge', 'wealth', 0.1, null);"
    old_call = "\\App\\Support\\FeatureCalls::call('levels.award_exp', 0, (int) $user->id, 'wealth', 'dana.recharge', (int) $row->coins, 'dana:'.$row->id);"
    new_call = """$applied = (int) \\App\\Support\\FeatureCalls::call('levels.award_exp', 0, (int) $user->id, 'wealth', 'wallet.dana_recharge', (int) $row->coins, 'dana:'.$row->id);
                    if ($applied <= 0) {
                        \\Illuminate\\Support\\Facades\\Log::warning('dana wealth exp refused', ['user' => $user->id, 'coins' => (int) $row->coins]);
                    }"""
    if old_reg in s:
        s = s.replace(old_reg, new_reg)
    if old_call in s:
        s = s.replace(old_call, new_call)
    if old_reg not in s and 'wallet.dana_recharge' not in s:
        print('ANCHOR TIDAK DITEMUKAN: jalankan dana-wealth-exp.sh dulu')
        raise SystemExit(1)
    open(p,'w').write(s)
    print('sumber exp diganti ke wallet.dana_recharge + log penolakan')
PY
docker cp /tmp/DanaRequestsController.php $C:/tmp/DanaRequestsController.php
if docker exec $C sh -c "php -l /tmp/DanaRequestsController.php" >/tmp/lint2.txt 2>&1; then
  cat /tmp/lint2.txt
  docker cp /tmp/DanaRequestsController.php $C:/app/app/Admin/Controllers/DanaRequestsController.php
  docker exec $C php artisan optimize:clear >/dev/null 2>&1 || true
  docker exec $C php artisan octane:reload >/dev/null 2>&1 || true
  docker exec $C sh -c "grep -n 'dana_recharge' -B3 -A6 /app/app/Admin/Controllers/DanaRequestsController.php"
else
  cat /tmp/lint2.txt
  echo "SYNTAX ERROR: berkas tidak dipasang"
fi
echo SELESAI
