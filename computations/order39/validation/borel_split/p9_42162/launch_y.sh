#!/bin/sh
# launch_y.sh (25 December 2026, 11:32 UTC): parts y1-y6 of the Borel loop of p9.42162 (149 Borel subgroups, the same
# orders of Out_F(S) by index as p9.34830: 1, 2 for 2-12, 4 for 13-43, 8 for 44-90, 16 for 91-133, 32 for 134-148,
# 64 for 149).  Helper C's normal run (from scratch, 10:27:38 UTC; tree fsp9rr at 682ef1cf) computes 1-90 in increasing
# order and stops before 91; the parts y1-y6 take 91-149, interleaved as the parts of p9.34830 (validation/borel_split/
# notes.md).  The code is line 2 of C's data/stage1a/p9/uheld_codes.txt ("42162;2187;6477;64;" and the code; C's
# message of 11:29 UTC, sha256-16 of the code with a newline 884f97d42bfec189).  The part checkpoints must have C's
# header "H 149 3409703" (the hash of the 149 keys) and the same keys; merge_ckpt.py joins them with C's checkpoint,
# and a last normal run writes the result.  The memory limit of 2500m: C's run has RSS 1702 MB (setup 578800 ms).
#   usage (in order39): nohup sh validation/borel_split/p9_42162/launch_y.sh y1 > /dev/null 2>&1 &
cd "$(dirname "$0")/../../.." || exit 1
case "$1" in
y1) L="91, 97, 103, 109, 115, 121, 127, 133, 139, 145" ;;
y2) L="92, 98, 104, 110, 116, 122, 128, 134, 140, 146" ;;
y3) L="93, 99, 105, 111, 117, 123, 129, 135, 141, 147" ;;
y4) L="94, 100, 106, 112, 118, 124, 130, 136, 142, 148" ;;
y5) L="95, 101, 107, 113, 119, 125, 131, 137, 143, 149" ;;
y6) L="96, 102, 108, 114, 120, 126, 132, 138, 144" ;;
*) echo "launch_y.sh: unknown part $1"; exit 1 ;;
esac
M=${MEM:-2500m}
D=validation/borel_split/p9_42162
echo "$(date -u +%T) launch_y.sh $1: start, Borel subgroups [ $L ], -o $M" >> $D/run_$1.out
timeout 172800 gap -q -b -o $M -l ";$PWD/../../gap" validation/borel_split/run_part.g \
    -c "FS39_PartRun( \"p9\", 42162, 15602871588182389300874855746558787532626252812005121, [ $L ], \"$1\", \"$D\" ); QUIT;" \
    < /dev/null 2>&1 | python3 -I -u validation/borel_split/stamp.py $D/run_$1.out
echo "$(date -u +%T) launch_y.sh $1: GAP ended" >> $D/run_$1.out
