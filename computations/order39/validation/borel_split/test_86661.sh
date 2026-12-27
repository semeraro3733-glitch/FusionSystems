#!/bin/sh
# Test of run_part.g and merge_ckpt.py on p9.86661 (10 Borel subgroups, 2 systems in Borels 8 and 10; about 10 s).
#   run (in order39): sh validation/borel_split/test_86661.sh > validation/borel_split/test_86661.out 2>&1
# Each GAP run is a process of its own, so the test also checks that separate processes find the same Borel list.
#  1. ref:   a normal run (FS39_FullRun) from scratch                     -> test_86661/ref
#  2. parts: part A = Borels 1-6, part B = Borels 7-10                     -> test_86661/stage2_p9.86661_part{A,B}*
#  3. merge A + B (with both key files), a normal run from the union       -> test_86661/full: nothing to compute
#  4. main = blocks 1-3 of ref, merged with part B, a normal run           -> test_86661/mixed: computes 4-6 only
#  5. a part run on a part checkpoint of another Borel list must stop without writing (#PART ERROR)
cd "$(dirname "$0")/../.." || exit 1
G=/opt/gapenv/lib/python3.11/site-packages/gap/gap
L="/opt/gapenv/lib/python3.11/site-packages/gap;$PWD/../../gap"
T=validation/borel_split/test_86661
C=351516655542247194502088886043056756637829609941056763058965510744699936822982789184262
rm -rf $T; mkdir -p $T/ref $T/full $T/mixed $T/bad
# (GAP's syntax warnings about unbound globals on stderr are dropped; lines starting with "Error" are kept)
run() { timeout 1800 $G -q -b -o 3g -l "$L" validation/borel_split/run_part.g -c "$1; QUIT;" < /dev/null 2>&1 | grep "^#P\|^Error"; }
echo "== 1. reference run"; run "FS39_FullRun( \"p9\", 86661, $C, \"$T/ref\" )" | grep "^#P"
echo "== 2. part A (1-6) and part B (7-10)"
run "FS39_PartRun( \"p9\", 86661, $C, [ 1 .. 6 ], \"A\", \"$T\" )" | grep "^#PART"
run "FS39_PartRun( \"p9\", 86661, $C, [ 7 .. 10 ], \"B\", \"$T\" )" | grep "^#PART"
grep "^# Borel\|Borel subgroups" $T/stage2_p9.86661_partA.log $T/stage2_p9.86661_partB.log
echo "== 3. merge A + B, normal run from the union"
python3 -I validation/borel_split/merge_ckpt.py --keys $T/stage2_p9.86661_partA_keys.txt --keys $T/stage2_p9.86661_partB_keys.txt \
    --out $T/full/stage2_p9.86661_ckpt.txt $T/stage2_p9.86661_partA_ckpt.txt $T/stage2_p9.86661_partB_ckpt.txt
run "FS39_FullRun( \"p9\", 86661, $C, \"$T/full\" )" | grep "^#P"
grep "Borel" $T/full/stage2_p9.86661.log
echo "== 4. main with Borels 1-3 (from ref) + part B, normal run"
python3 -I - $T/ref/stage2_p9.86661_ckpt.txt $T/mixed/stage2_p9.86661_ckpt.txt <<'EOF'
import sys
lines = open(sys.argv[1]).read().split("\n")
k = lines.index("E 3")
open(sys.argv[2], "w").write("\n".join(lines[:k + 1]) + "\n")
EOF
python3 -I validation/borel_split/merge_ckpt.py --keys $T/stage2_p9.86661_partB_keys.txt \
    --out $T/mixed/stage2_p9.86661_ckpt.txt $T/mixed/stage2_p9.86661_ckpt.txt $T/stage2_p9.86661_partB_ckpt.txt
run "FS39_FullRun( \"p9\", 86661, $C, \"$T/mixed\" )" | grep "^#P"
grep "Borel" $T/mixed/stage2_p9.86661.log
echo "== 5. part run on a part checkpoint with another header"
printf 'H 10 1\nB 1 1 1 0 0 1\nE 1\n' > $T/bad/stage2_p9.86661_partX_ckpt.txt
run "FS39_PartRun( \"p9\", 86661, $C, [ 1 .. 2 ], \"X\", \"$T/bad\" )" | grep "^#PART"; echo "exit status of the pipeline's GAP: see above"
cat $T/bad/stage2_p9.86661_partX_ckpt.txt
echo "== reference vs union vs mixed: descriptions"
for d in ref full mixed; do grep "^F: " $T/$d/stage2_p9.86661.log | sha256sum | cut -c1-16; done
for d in ref full mixed; do grep -v "^H " $T/$d/stage2_p9.86661_ckpt.txt | awk '$1=="B"{$7="ms"} {print}' | sort | sha256sum | cut -c1-16; done
echo "== end"
