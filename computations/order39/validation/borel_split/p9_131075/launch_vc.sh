#!/bin/sh
# launch_vc.sh (25 December 2026): as launch_v.sh, and GAP also reads scripts/small_complements.g (helper B; it keeps
# the setup at about 2.1 GB instead of more than 4 GB; validation/small_complements/notes.md).  Parts v1-v8 of the Borel loop of p9.131075 (746 Borel subgroups; Aut(S)
# has 3'-part of order 128).  Helper C's run in a p9h batch process (stopped by the 3600 s limit of that process) has
# Borel subgroups 1-93 in its checkpoint, with the header "H 746 100303718" (setup 662 s; |Out_F(S)| 1, 2 and 4; all
# with 0 systems; 2034118 ms in all, of which Borel subgroups 47, 65 and 72 took 584-787 s, the others less than 60 s;
# copy in data/helpers/p9h_hold/c_ckpts_1255.txt).  C has given the group to this session (a "held" line in its
# logs/stage2_unfinished.txt since 13:06 UTC), so no p9h worker of C runs it.  The parts take 94-746, interleaved by 8:
# part vj has 93 + j, 101 + j, ... (81 or 82 Borel subgroups).  The part checkpoints must have C's header and, for
# 1-93, the keys of C's B lines; merge_ckpt.py joins them with C's checkpoint, and a last normal run writes the result.
# The code is the line of p9.131075 in data/groups/p9.txt ("131075;2187;9106;128;" and the code; sha256-16 of the
# line with its newline e9595a339d157824).  Memory limit 3500m, as for p9.131054 (launch_w.sh).
#   usage (in order39): nohup sh validation/borel_split/p9_131075/launch_vc.sh v1 > /dev/null 2>&1 &
cd "$(dirname "$0")/../../.." || exit 1
case "$1" in
v[1-8]) j=${1#v} ;;
*) echo "launch_vc.sh: unknown part $1"; exit 1 ;;
esac
a=$((93 + j)); b=$((a + 8 * ((746 - a) / 8)))
L="[ $a, $((a + 8)) .. $b ]"
M=${MEM:-3500m}
D=validation/borel_split/p9_131075
echo "$(date -u +%T) launch_vc.sh $1: start, Borel subgroups $L, -o $M" >> $D/run_$1.out
timeout 259200 gap -q -b -o $M -l ";$PWD/../../gap" validation/borel_split/run_part.g scripts/small_complements.g \
    -c "FS39_PartRun( \"p9\", 131075, 3069202852670459119291749784494286570241, $L, \"$1\", \"$D\" ); QUIT;" \
    < /dev/null 2>&1 | python3 -I -u validation/borel_split/stamp.py $D/run_$1.out
echo "$(date -u +%T) launch_vc.sh $1: GAP ended" >> $D/run_$1.out
