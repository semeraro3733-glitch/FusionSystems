#!/bin/sh
# launch_u.sh (25 December 2026, 14:08 UTC): parts u1-u4 of the Borel loop of p9.131080 (238 Borel subgroups; Aut(S)
# has 3'-part of order 128; parent 2187#9106).  Helper C's run in a p9h batch process (stopped by the 3600 s limit of
# that process) has Borel subgroups 1-15 in its checkpoint, with the header "H 238 9152939" (setup 1195 s;
# |Out_F(S)| 1, 2 and 4; all with 0 systems, each less than 17 s; copy in data/helpers/p9h_hold/c_ckpts_1255.txt).
# The other 223 have |Out_F(S)| from 4 to 128 (C's message of 14:03 UTC).  C asked at 14:03 UTC whether to split the
# group; it is held for this session.  The parts take 16-238, interleaved by 4: part uj has 15 + j, 19 + j, ...
# (u1-u3 56 Borel subgroups, u4 55).  The part checkpoints must have C's header and, for 1-15, the keys of C's B
# lines; merge_ckpt.py joins them with C's checkpoint, and a last normal run writes the result.
# The code is the line of p9.131080 in data/groups/p9.txt ("131080;2187;9106;128;" and the code; sha256-16 of the
# line with its newline ba58118635c7535e).  Memory limit 3500m by default (MEM=... to change), as for launch_v.sh.
#   usage (in order39): nohup sh validation/borel_split/p9_131080/launch_u.sh u1 > /dev/null 2>&1 &
cd "$(dirname "$0")/../../.." || exit 1
case "$1" in
u[1-4]) j=${1#u} ;;
*) echo "launch_u.sh: unknown part $1"; exit 1 ;;
esac
a=$((15 + j)); b=$((a + 4 * ((238 - a) / 4)))
L="[ $a, $((a + 4)) .. $b ]"
M=${MEM:-3500m}
D=validation/borel_split/p9_131080
echo "$(date -u +%T) launch_u.sh $1: start, Borel subgroups $L, -o $M" >> $D/run_$1.out
timeout 259200 gap -q -b -o $M -l ";$PWD/../gap" validation/borel_split/run_part.g \
    -c "FS39_PartRun( \"p9\", 131080, 3068994950833956631603841243679483757313, $L, \"$1\", \"$D\" ); QUIT;" \
    < /dev/null 2>&1 | python3 -I -u validation/borel_split/stamp.py $D/run_$1.out
echo "$(date -u +%T) launch_u.sh $1: GAP ended" >> $D/run_$1.out
