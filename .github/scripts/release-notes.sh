#!/usr/bin/env bash
# Usage: release-notes.sh <tag> <output-file>
# Header penjelasan aplikasi + changelog commit sejak tag sebelumnya.
set -euo pipefail
TAG="$1"; OUT="$2"
PREV=$(git tag --sort=-v:refname | grep -E '^v[0-9]' | grep -vx "$TAG" | while read -r t; do
  if git merge-base --is-ancestor "$t" HEAD 2>/dev/null; then echo "$t"; break; fi
done || true)
if [ -n "$PREV" ]; then RANGE="$PREV..HEAD"; else RANGE="HEAD"; fi

{
cat <<EOF
## Cetak-AKA & Cetak-AKO — $TAG

Dua aplikasi sistem keuangan & operasional percetakan:

| Aplikasi | Untuk siapa | Fungsi |
|---|---|---|
| **Cetak-AKA** (Arus Kas Admin) | Admin / kasir | Order, klien, pembayaran, invoice |
| **Cetak-AKO** (Arus Kas Owner) | Pemilik | Dashboard keuangan, buku kas, laporan, AI Advisor |

### Cara memilih file

| File | Platform | Keterangan |
|---|---|---|
| \`Cetak-AKA.apk\` | Android | Cetak-AKA (Admin) untuk HP/tablet Android |
| \`Cetak-AKO.apk\` | Android | Cetak-AKO (Owner) untuk HP/tablet Android |
| \`Cetak-AKA-Setup.exe\` | Windows (Desktop) | Installer Cetak-AKA untuk PC/laptop |
| \`Cetak-AKO-Setup.exe\` | Windows (Desktop) | Installer Cetak-AKO untuk PC/laptop |

| \`Cetak-AKA-AKO-$TAG-Semua.zip\` | Semua | Paket berisi keempat file di atas, sekali unduh |

### Perubahan terbaru

EOF
if [ -n "$PREV" ]; then echo "_Sejak ${PREV}_"; echo; fi
git log "$RANGE" --no-merges --pretty='- %s (%h)' | grep -viE '^- (chore: )?(rename release asset|bump)' || true
} > "$OUT"
