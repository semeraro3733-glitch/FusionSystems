#!/bin/sh
# The comparison of the signatures of the systems on the 15 groups of order
# 5^6 with the reference data (validation/ps/All5to6.g); output in
# validation/5_6/compare_ps.txt.
DIR=$(cd "$(dirname "$0")/.." && pwd)
echo 10 > /proc/$$/autogroup 2>/dev/null
gap -q -b -o 3g -l ";$DIR/../../gap" -c "FS76_P := 5; FS76_N := 6; FS76_DIR := \"$DIR/validation/5_6\";" "$DIR/scripts/compare_ps.g" \
  -c "FS76_ComparePSSignatures( \"$DIR/validation/ps/All5to6.g\", \"PS_5to6\", [ 240, 276, 609, 616, 630, 631, 632, 633, 634, 636, 639, 640, 641, 642, 643 ] ); QUIT;" < /dev/null > "$DIR/validation/5_6/compare_ps.txt" 2>&1
