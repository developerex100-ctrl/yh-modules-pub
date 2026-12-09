#!/bin/sh
# Kecilkan foto: JPEG ditekan ke sekitar batas KB, PNG disimpan 8-bit dengan palet.
# Pakai: sh kompres-foto.sh [folder] [target_kb]
DIR="${1:-.}"
TARGET="${2:-20}"
if ! command -v convert >/dev/null 2>&1; then
  echo "ImageMagick belum ada. Pasang dulu: apt-get install -y imagemagick"
  exit 1
fi
mkdir -p "$DIR/kecil"
for f in "$DIR"/*.jpg "$DIR"/*.jpeg "$DIR"/*.png; do
  [ -f "$f" ] || continue
  nama=$(basename "$f")
  asal=$(stat -c %s "$f")
  case "$nama" in
    *.png)
      convert "$f" -resize '512x512>' -strip -colors 128 -depth 8 "PNG8:$DIR/kecil/$nama" ;;
    *)
      convert "$f" -resize '1600x1600>' -strip -quality 82 -define jpeg:extent=${TARGET}kb "$DIR/kecil/$nama" ;;
  esac
  akhir=$(stat -c %s "$DIR/kecil/$nama")
  echo "$nama: $((asal/1024)) KB -> $((akhir/1024)) KB"
done
echo "hasil ada di $DIR/kecil"
