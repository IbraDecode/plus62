#!/bin/bash
# buat_orang.sh NAMA... : bangun warga dari MPFB, pindahkan gerak, satukan bahan, ekspor
. "$(dirname "$0")/lingkungan.sh"; cd "$PLUS62/alat"; O=../bangun/orang
for n in "$@"; do
 $B -b --addons bl_ext.user_default.mpfb -P orang.py -- siapa=$n 2>&1 | grep -E '^ORANG|TIDAK ADA|Error|^  File' ; $B -b $O/${n}_1.blend -P gerak.py -- siapa=$n 2>&1 | grep -E 'PUTARAN|Error|^  File'; $B -b $O/${n}_2.blend -P tokoh.py -- siapa=$n 2>&1 | grep -E 'TUBUH|BAHAN|TOKOH|GLB|Error|^  File'
done
