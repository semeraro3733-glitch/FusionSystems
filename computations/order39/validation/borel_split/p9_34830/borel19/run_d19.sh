REPO=$(cd "$(dirname "$0")/../../../../../.." && pwd)   # the top directory of the repository
cd $REPO/computations/order39
timeout 14400 /opt/gapenv/lib/python3.11/site-packages/gap/gap -q -b -o 8g -l "/opt/gapenv/lib/python3.11/site-packages/gap;$PWD/../../gap" validation/borel_split/run_part.g <scratch>/s34830/dbg_bcc.g -c 'FS39_ME_DBG := true; SetInfoLevel( InfoFusionSystems, 2 ); FS39_PartRun( "p9", 34830, 1023136918170060573362489605573080515329, [ 19 ], "d19", "<scratch>/s34830/d19" ); QUIT;' < /dev/null 2>&1 | python3 -I -u <scratch>/s34830/stamp.py <scratch>/s34830/d19/run_d19.out
