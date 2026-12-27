#!/bin/sh
# run_whole.sh (26 December 2026): a normal Stage 2 run of FAM.ID (FS39_RunStage2 through validation/borel_split/final.g,
# with its checkpoint logs/stage2_FAM.ID_ckpt.txt, resumed if it exists) with scripts/small_complements.g and
# validation/q425_trivial_borel/wquot6.g read after run_part.g (validation/wquot6/notes.md).  Nothing is done when the
# result log of the group exists.  Output with UTC time stamps in validation/wquot6/run_FAM.ID.out.
#   usage (in order39): nohup sh validation/wquot6/run_whole.sh FAM ID CODE > /dev/null 2>&1 &
#   (MEM, default 4g, and TLIMIT in seconds, default 172800; EXTRA: more files read before final.g)
cd "$(dirname "$0")/../.." || exit 1
FAM=$1; ID=$2; CODE=$3
L=logs/stage2_$FAM.$ID
OUT=validation/wquot6/run_$FAM.$ID.out
if [ -s ${L}_result.log ]; then echo "$(date -u +%T) run_whole.sh: ${L}_result.log exists, nothing done" >> "$OUT"; exit 1; fi
echo "$(date -u +%T) run_whole.sh: start $FAM.$ID (MEM ${MEM:-4g}, EXTRA $EXTRA)" >> "$OUT"
timeout ${TLIMIT:-172800} gap -q -b -o ${MEM:-4g} -l ";$PWD/../../gap" validation/borel_split/run_part.g scripts/small_complements.g \
    validation/q425_trivial_borel/wquot6.g $EXTRA validation/borel_split/final.g \
    -c "FS39_FinalRun( \"$FAM\", $ID, $CODE ); Print( \"#WQ6 \", FS39_WQ6_STATS, \"\\n\" ); QUIT;" \
    < /dev/null 2>&1 | python3 -I -u validation/borel_split/stamp.py "$OUT"
echo "$(date -u +%T) run_whole.sh: GAP ended; result log: $(cut -c1-200 ${L}_result.log 2>/dev/null)" >> "$OUT"
