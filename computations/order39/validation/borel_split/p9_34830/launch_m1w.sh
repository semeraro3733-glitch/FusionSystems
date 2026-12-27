#!/bin/sh
REPO=$(cd "$(dirname "$0")/../../../../.." && pwd)   # the top directory of the repository
# launch_m1w.sh (15 December 2026, 01:47 UTC): part m1w of p9.34830 = Borel subgroups 134-149, the part m1 whose run
# was stopped by the container restart at about 00:27 UTC (empty checkpoint).  As m1, with
# validation/q425_trivial_borel/wquot5.g (wquot4.g: N_X(T) by conjugation in FS_BorelCompatibleCandidates, the first
# 5000 conjugates also checked against Normalizer( X, T ), FS39_WQ4_CHECK; and the conjugating elements built through
# W/O_3(W) instead of RepresentativeAction in W, which stalled in Borel subgroup 19), its timed copy wquot5t.g and the
# timing wrapper validation/borel_split/dbg_bcc2.g (one line per class with the time and the totals of wquot5t.g).  Output
# with UTC time stamps in run_m1w.out (in this directory, with the part log, checkpoint and key file).
cd $REPO/computations/order39
G=/opt/gapenv/lib/python3.11/site-packages/gap/gap
timeout 43200 $G -q -b -o 8g -l "/opt/gapenv/lib/python3.11/site-packages/gap;$PWD/../../gap" validation/borel_split/run_part.g \
    validation/q425_trivial_borel/wquot5.g validation/q425_trivial_borel/wquot5t.g validation/borel_split/dbg_bcc2.g \
    -c 'FS39_WQ4_CHECK := 5000; SetInfoLevel( InfoFusionSystems, 2 ); FS39_PartRun( "p9", 34830, 1023136918170060573362489605573080515329, [ 134 .. 149 ], "m1w", "validation/borel_split/p9_34830" ); Print( "#W4 ", FS39_WQ4_STATS, "\n#W5 ", FS39_WQ5_STATS, "\n#W5T ", FS39_WQ5T_TOTAL, "\n" ); QUIT;' \
    < /dev/null 2>&1 | python3 -I -u validation/borel_split/stamp.py validation/borel_split/p9_34830/run_m1w.out
echo "$(date -u +%T) launch_m1w.sh: GAP ended" >> validation/borel_split/p9_34830/run_m1w.out
