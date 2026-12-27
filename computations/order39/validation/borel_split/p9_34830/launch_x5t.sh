#!/bin/sh
# NOT USED (25 December 2026, 12:44 UTC): helper C's part x5 runs to the end of its own list, 125, 131, 139 and 145
# included, since x1 and x2 here end later than expected (validation/borel_split/notes.md, row x5).
# launch_x5t.sh (25 December 2026, 11:23 UTC): the last four Borel subgroups of part x5 of p9.34830 (125, 131, 139, 145,
# all with |Out_F(S)| = 32, about 1300-2900 s each), as two parts here in the slots that x1 and x2 free (about 15:00
# UTC): x5t1 = 125, 139 and x5t2 = 131, 145.  Helper C runs x5 from 11:21 UTC (launch_x.sh x5, all 23) and stops it
# once 119 is in its checkpoint, so that x5 does not take 6.5 h on one core.  A Borel subgroup done twice is a check
# (merge_ckpt.py requires the same key, number of systems and F:/D: lines).  Otherwise as launch_x.sh (run_part.g
# computes the Borel subgroups of a part in increasing order).
#   usage (in order39): nohup sh validation/borel_split/p9_34830/launch_x5t.sh x5t1 > /dev/null 2>&1 &
cd "$(dirname "$0")/../../.." || exit 1
case "$1" in
x5t1) L="125, 139" ;;
x5t2) L="131, 145" ;;
*) echo "launch_x5t.sh: unknown part $1"; exit 1 ;;
esac
D=validation/borel_split/p9_34830
echo "$(date -u +%T) launch_x5t.sh $1: start, Borel subgroups [ $L ]" >> $D/run_$1.out
timeout 172800 gap -q -b -o 8g -l ";$PWD/../../gap" validation/borel_split/run_part.g \
    -c "FS39_PartRun( \"p9\", 34830, 1023136918170060573362489605573080515329, [ $L ], \"$1\", \"$D\" ); QUIT;" \
    < /dev/null 2>&1 | python3 -I -u validation/borel_split/stamp.py $D/run_$1.out
echo "$(date -u +%T) launch_x5t.sh $1: GAP ended" >> $D/run_$1.out
