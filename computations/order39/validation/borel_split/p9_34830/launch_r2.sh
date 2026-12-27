#!/bin/sh
REPO=$(cd "$(dirname "$0")/../../../../.." && pwd)   # the top directory of the repository
# launch_r2.sh (15 December 2026, 02:05 UTC): part r2 of p9.34830 = Borel subgroups 91-111, with the code of part m1w
# (launch_m1w.sh): validation/q425_trivial_borel/wquot5.g (which reads wquot4.g), its timed copy wquot5t.g and the
# timing wrapper validation/borel_split/dbg_bcc2.g.  Output with UTC time stamps in run_r2.out (in this directory,
# with the part log, checkpoint and key file).  Started by start_r2.sh when the memory cgroup of the session has room
# for it (each p9.34830 process holds about 5.25 GB after its setup; the cgroup limit is 13.35 GiB).  Unlike m1w, with
# FS39_DBG_INNER_LEVEL = 3 (02:10 UTC): one line per candidate in the classes that are not maxenough, so that a slow
# candidate can be seen.
cd $REPO/computations/order39
G=/opt/gapenv/lib/python3.11/site-packages/gap/gap
timeout 43200 $G -q -b -o 8g -l "/opt/gapenv/lib/python3.11/site-packages/gap;$PWD/../../gap" validation/borel_split/run_part.g \
    validation/q425_trivial_borel/wquot5.g validation/q425_trivial_borel/wquot5t.g validation/borel_split/dbg_bcc2.g \
    -c 'FS39_WQ4_CHECK := 5000; FS39_DBG_INNER_LEVEL := 3; SetInfoLevel( InfoFusionSystems, 2 ); FS39_PartRun( "p9", 34830, 1023136918170060573362489605573080515329, [ 91 .. 111 ], "r2", "validation/borel_split/p9_34830" ); Print( "#W4 ", FS39_WQ4_STATS, "\n#W5 ", FS39_WQ5_STATS, "\n#W5T ", FS39_WQ5T_TOTAL, "\n" ); QUIT;' \
    < /dev/null 2>&1 | python3 -I -u validation/borel_split/stamp.py validation/borel_split/p9_34830/run_r2.out
echo "$(date -u +%T) launch_r2.sh: GAP ended" >> validation/borel_split/p9_34830/run_r2.out
