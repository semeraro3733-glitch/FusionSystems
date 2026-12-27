REPO=$(cd "$(dirname "$0")/../../../../.." && pwd)   # the top directory of the repository
# Copied on 15 December 2026 from the scratch directory where it ran (<scratch> below; the part directory of FS39_PartRun
# was <scratch>/s5988, given relative to order39).  run_diag2.sh wrote run_diag.out, kept here as run_diag2.out.
cd $REPO/computations/order39
SP=<scratch>
timeout 5400 /opt/gapenv/lib/python3.11/site-packages/gap/gap -q -b -o 3g -l "/opt/gapenv/lib/python3.11/site-packages/gap;$PWD/../../gap" validation/borel_split/run_part.g $SP/s5988/layer_matrix.g.new $SP/s5988/dedup_timed.g -c 'FS39_FLAG_DEBUG := true; SetInfoLevel( InfoFusionSystems, 2 ); Print( "#I FS39_LAYER_DEDUP_ORIGIN = ", FS39_LAYER_DEDUP_ORIGIN, "\n" ); FS39_PartRun( "p3", 5988, 134212279164862931421626632, [ ], "diag4", "<scratch>/s5988" ); QUIT;' < /dev/null 2>&1 | python3 -I -u validation/borel_split/stamp.py $SP/s5988/run_diag4.out
