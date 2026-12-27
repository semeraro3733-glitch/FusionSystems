# launch_part.sh (26 December 2026, 01:25 UTC): one part of the Borel loop of a group, with scripts/small_complements.g
# and validation/q425_trivial_borel/wquot6.g read as in validation/wquot6/run_whole.sh (the part runner is
# validation/borel_split/run_part.g; notes: validation/borel_split/notes.md).  The part log, checkpoint and key file
# and the output (run_<tag>.out) go to validation/wquot6/<fam>_<id>/.  A part that is started again resumes from its
# own checkpoint.
#   usage (in order39): MEM=3g nohup sh validation/wquot6/launch_part.sh FAM ID CODE TAG "i1, i2, ..." > /dev/null 2>&1 &
cd "$(dirname "$0")/../.." || exit 1
FAM=$1; ID=$2; CODE=$3; TAG=$4; LIST=$5
D=validation/wquot6/${FAM}_$ID
mkdir -p "$D" || exit 1
OUT=$D/run_$TAG.out
echo "$(date -u +%T) launch_part.sh: start $FAM.$ID part $TAG, Borel subgroups [ $LIST ], -o ${MEM:-3g}, EXTRA $EXTRA" >> "$OUT"
timeout ${TLIMIT:-172800} gap -q -b -o ${MEM:-3g} -l ";$PWD/../../gap" validation/borel_split/run_part.g scripts/small_complements.g \
    validation/q425_trivial_borel/wquot6.g $EXTRA \
    -c "FS39_PartRun( \"$FAM\", $ID, $CODE, [ $LIST ], \"$TAG\", \"$D\" ); Print( \"#WQ6 \", FS39_WQ6_STATS, \"\\n\" ); QUIT;" \
    < /dev/null 2>&1 | python3 -I -u validation/borel_split/stamp.py "$OUT"
echo "$(date -u +%T) launch_part.sh: GAP ended" >> "$OUT"
