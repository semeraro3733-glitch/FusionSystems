#!/bin/sh
# launch_w.sh (25 December 2026, 13:02 UTC): parts w1-w8 of the Borel loop of p9.131054 (1816 Borel subgroups; Aut(S)
# has 3'-part of order 512).  Helper C's run of 08:46:52-09:41 UTC (stopped by the 3600 s limit of its batch process)
# has Borel subgroups 1-38 in its checkpoint, with the header "H 1816 642961271" (C's message of 12:55 UTC; copy in
# data/helpers/p9h_hold/c_ckpts_1255.txt).  C has given the group to this session (a "held" line in its
# logs/stage2_unfinished.txt), so no p9h worker of C runs it.  The parts take 39-1816, interleaved by 8: part wj has
# 38 + j, 46 + j, ... (222 or 223 Borel subgroups).  The part checkpoints must have C's header and, for 1-38, the keys
# of C's B lines; merge_ckpt.py joins them with C's checkpoint, and a last normal run writes the result.  The code is
# the line of p9.131054 in data/groups/p9.txt ("131054;2187;9106;512;" and the code; sha256-16 of the line with its
# newline 02b9945b74d4999f).  Memory limit 3500m (C ran the group at -o 4g in a batch process without reaching it).
# Part w1's first run here (14:40:54-14:53:46 UTC, 25 December) reached the limit of -o 3500m in the setup (the U-test
# attempt of stage2.g, after FS38_LayerClosures); so the default is 4500m since 14:57 UTC (C's batch run stayed under 4g).
#   usage (in order39): nohup sh validation/borel_split/p9_131054/launch_w.sh w1 > /dev/null 2>&1 &
cd "$(dirname "$0")/../../.." || exit 1
case "$1" in
w[1-8]) j=${1#w} ;;
*) echo "launch_w.sh: unknown part $1"; exit 1 ;;
esac
a=$((38 + j)); b=$((a + 8 * ((1816 - a) / 8)))
L="[ $a, $((a + 8)) .. $b ]"
# Helper A's w3 at -o 6g (15:13:46-15:30:58 UTC) passed the setup with C's header and a peak RSS of 5.53 GB (the setup
# needs about 5.3 GiB), so the default is 6g since 15:37 UTC.
M=${MEM:-6g}
# UTEST=0 runs the setup without the U-test attempt of stage2.g (FS39_USE_UTEST := false; w1 reached -o 4500m
# in that attempt too, at 15:08:57 UTC); the Borel subgroups are found after the U-test, so the header shows whether the
# list is the same as in C's run
P=""; [ "${UTEST:-1}" = 0 ] && P="FS39_USE_UTEST := false; "
D=validation/borel_split/p9_131054
echo "$(date -u +%T) launch_w.sh $1: start, Borel subgroups $L, -o $M${P:+, $P}" >> $D/run_$1.out
timeout 259200 gap -q -b -o $M -l ";$PWD/../../gap" validation/borel_split/run_part.g \
    -c "${P}FS39_PartRun( \"p9\", 131054, 51980740647770179884340358332023552, $L, \"$1\", \"$D\" ); QUIT;" \
    < /dev/null 2>&1 | python3 -I -u validation/borel_split/stamp.py $D/run_$1.out
echo "$(date -u +%T) launch_w.sh $1: GAP ended" >> $D/run_$1.out
