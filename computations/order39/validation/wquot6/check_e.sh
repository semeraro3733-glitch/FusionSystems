#!/bin/sh
# check_e.sh (25 December 2026): p9.131054 with e7hook.g, small_complements.g and wquot6.g with every check on
# (FS39_WQ6_CHECK = 10^6: every candidate skipped by step 1 goes through the function of wquot5.g, which must give
# nothing, and every list of step 2 is compared with that of wquot5.g), for a few Borel subgroups that part e1 ran
# with the old code.  The B lines must equal e1's apart from the times.
#   usage (in order39): nohup sh validation/wquot6/check_e.sh c1 "[ 49, 209 ]" > /dev/null 2>&1 &
cd "$(dirname "$0")/../.." || exit 1
D=validation/wquot6; E=validation/borel_split/p9_131054
echo "$(date -u +%T) check_e.sh $1: start, Borel subgroups $2" >> $D/run_$1.out
timeout 86400 gap -q -b -o 3500m -l ";$PWD/../../gap" validation/borel_split/run_part.g $E/e7hook.g scripts/small_complements.g \
    $D/check_on.g validation/q425_trivial_borel/wquot6.g \
    -c "FS39_PartRun( \"p9\", 131054, 51980740647770179884340358332023552, $2, \"$1\", \"$D\" ); Print( \"#WQ6 \", FS39_WQ6_STATS, \"\\n\" ); QUIT;" \
    < /dev/null 2>&1 | python3 -I -u validation/borel_split/stamp.py $D/run_$1.out
echo "$(date -u +%T) check_e.sh $1: GAP ended" >> $D/run_$1.out
