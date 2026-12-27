#!/bin/sh
# launch_x.sh (25 December 2026, 07:45 UTC): the parts x1-x6 of p9.34830 after the stop of 15-25 December, in which all
# sessions stopped and every container was replaced (all checkpoints of the parts were lost except that of part m1w,
# Borel subgroups 134 and 135, which was published).  The 147 Borel subgroups not in that checkpoint (1-133 and
# 136-149) are interleaved: part x_j gets the j-th, (j+6)-th, (j+12)-th, ... of them, so that every part has Borel
# subgroups of every order of Out_F(S) (the order grows with the index: 1, 2 for 2-12, 4 for 13-43, 8 for 44-90,
# 16 for 91-133, 32 for 134-148, 64 for 149).
# Code: the tip of the default branch on 25 December (682ef1cf; its order39 code is that of 5fc3ea6, 15 December):
# run_part.g reads scripts/stage2_wq.g, which reads wquot4.g and wquot5.g; no timing or check additions.
# (07:50 UTC) Borel subgroup 113 is taken out of x5: helper B's part r1 of 15 December had done 112 and 113 (0 systems
# each) before its container was replaced; B rebuilt that checkpoint from its messages (stage2_p9.34830_partr1_ckpt.txt,
# with the key file of m1, which B reports equal to that of r1).  112 stays in x4 as a check.
# Output with UTC time stamps in run_<part>.out; the part log, checkpoint and key file in this directory.  The parts
# are joined with merge_ckpt.py --keys (with the checkpoint of m1w), and a last normal run writes the result.
#   usage (in order39): nohup sh validation/borel_split/p9_34830/launch_x.sh x1 > /dev/null 2>&1 &
cd "$(dirname "$0")/../../.." || exit 1
case "$1" in
x1) L="1, 7, 13, 19, 25, 31, 37, 43, 49, 55, 61, 67, 73, 79, 85, 91, 97, 103, 109, 115, 121, 127, 133, 141, 147" ;;
x2) L="2, 8, 14, 20, 26, 32, 38, 44, 50, 56, 62, 68, 74, 80, 86, 92, 98, 104, 110, 116, 122, 128, 136, 142, 148" ;;
x3) L="3, 9, 15, 21, 27, 33, 39, 45, 51, 57, 63, 69, 75, 81, 87, 93, 99, 105, 111, 117, 123, 129, 137, 143, 149" ;;
x4) L="4, 10, 16, 22, 28, 34, 40, 46, 52, 58, 64, 70, 76, 82, 88, 94, 100, 106, 112, 118, 124, 130, 138, 144" ;;
x5) L="5, 11, 17, 23, 29, 35, 41, 47, 53, 59, 65, 71, 77, 83, 89, 95, 101, 107, 119, 125, 131, 139, 145" ;;
x6) L="6, 12, 18, 24, 30, 36, 42, 48, 54, 60, 66, 72, 78, 84, 90, 96, 102, 108, 114, 120, 126, 132, 140, 146" ;;
*) echo "launch_x.sh: unknown part $1"; exit 1 ;;
esac
D=validation/borel_split/p9_34830
echo "$(date -u +%T) launch_x.sh $1: start, Borel subgroups [ $L ]" >> $D/run_$1.out
timeout 172800 gap -q -b -o 8g -l ";$PWD/../../gap" validation/borel_split/run_part.g \
    -c "FS39_PartRun( \"p9\", 34830, 1023136918170060573362489605573080515329, [ $L ], \"$1\", \"$D\" ); QUIT;" \
    < /dev/null 2>&1 | python3 -I -u validation/borel_split/stamp.py $D/run_$1.out
echo "$(date -u +%T) launch_x.sh $1: GAP ended" >> $D/run_$1.out
