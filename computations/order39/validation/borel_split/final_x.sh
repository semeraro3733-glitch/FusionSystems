#!/bin/sh
# final_x.sh (25 December 2026): final.sh with the files of EXTRA read after run_part.g (e.g. small_complements.g,
# e7hook.g of p9.131054, wquot6.g).  final.sh: the last normal run of a group whose Borel loop was split into parts (notes.md, "Why the
# result is that of a normal run", point 3).  It checks the sha256-16 of the joined checkpoint JOINED (merge_ckpt.py
# --keys), keeps an existing logs/stage2_<fam>.<id>_ckpt.txt that differs from it as .bak.<UTC time>, copies JOINED
# there, and runs FS39_RunStage2 through final.g.  Nothing is done when the result log of the group exists.  Output
# with UTC time stamps in run_final.out next to JOINED.  Check in the log of the group that the line "# nb Borel
# subgroups, m of them in the checkpoint" has m = nb.
#   usage (in order39): EXTRA="f1 f2" nohup sh validation/borel_split/final_x.sh FAM ID CODE JOINED SHA16 > /dev/null 2>&1 &
#   (MEM, default 8g, and TLIMIT in seconds, default 172800)
cd "$(dirname "$0")/../.." || exit 1
FAM=$1; ID=$2; CODE=$3; J=$4; SHA=$5
L=logs/stage2_$FAM.$ID
OUT=$(dirname "$J")/run_final.out
if [ -s ${L}_result.log ]; then echo "$(date -u +%T) final.sh: ${L}_result.log exists, nothing done" >> "$OUT"; exit 1; fi
if [ "$(sha256sum "$J" | cut -c1-16)" != "$SHA" ]; then echo "$(date -u +%T) final.sh: $J does not have sha256-16 $SHA, nothing done" >> "$OUT"; exit 1; fi
if [ -e ${L}_ckpt.txt ] && ! cmp -s "$J" ${L}_ckpt.txt; then cp ${L}_ckpt.txt ${L}_ckpt.txt.bak.$(date -u +%Y%m%dT%H%M%S); fi
cp "$J" ${L}_ckpt.txt
echo "$(date -u +%T) final.sh: start $FAM.$ID from $J (MEM ${MEM:-8g}, EXTRA $EXTRA)" >> "$OUT"
timeout ${TLIMIT:-172800} gap -q -b -o ${MEM:-8g} -l ";$PWD/../../gap" validation/borel_split/run_part.g $EXTRA validation/borel_split/final.g \
    -c "FS39_FinalRun( \"$FAM\", $ID, $CODE ); QUIT;" < /dev/null 2>&1 | python3 -I -u validation/borel_split/stamp.py "$OUT"
echo "$(date -u +%T) final.sh: GAP ended; result log: $(cut -c1-200 ${L}_result.log 2>/dev/null)" >> "$OUT"
