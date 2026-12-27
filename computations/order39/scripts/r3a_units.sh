#!/bin/sh
# The check of rule (R3a) (scripts/r3a_check.g: is the single candidate essential subgroup
# characteristic in S?) for the groups of a family rejected by (R3a) in Stage 1a (finished
# units) or at the start of Stage 2, which have not been checked yet (scripts/r3a_scan.py).
# Results: validation/r3a_char/<family>_1a.txt and <family>_2.txt, one line per group:
#   idx;R3a;characteristic|NOT characteristic;|E|;|S:E|;rule;ms   (or idx;not R3a now;...)
# A line "NOT characteristic" or "not R3a now;survive" means that the group must go to
# Stage 1b and Stage 2 after all.
#
# usage: sh scripts/r3a_units.sh <r> <c> [memory, default 4g]     (e.g. sh scripts/r3a_units.sh 3 4)
# It runs at nice 10 next to the workers, one GAP process at a time; run it again after more
# units have finished (groups already checked are skipped).
cd "$(dirname "$0")/.." || exit 1
r=$1; c=$2; MEM=${3:-4g}
fam="r${r}c${c}"
LIB=";$(pwd)/../../gap"
mkdir -p validation/r3a_char work/r3a
J1=work/r3a/${fam}_job1a.g; J2=work/r3a/${fam}_job2.g
python3 -I scripts/r3a_scan.py "$fam" "$r" "$c" "$J1" "$J2" || exit 1
if [ "$(grep -c FS39_R3aCheck "$J1")" != "0" ]; then
    nice -n 10 gap -q -b -o "$MEM" -l "$LIB" scripts/unit1a.g scripts/r3a_check.g "$J1" > work/r3a/${fam}_1a.log 2>&1
fi
if [ "$(grep -c FS39_R3aCheck "$J2")" != "0" ]; then
    nice -n 10 gap -q -b -o "$MEM" -l "$LIB" scripts/stage2.g scripts/r3a_check.g "$J2" > work/r3a/${fam}_2.log 2>&1
fi
for f in validation/r3a_char/${fam}_1a.txt validation/r3a_char/${fam}_2.txt; do
    [ -f "$f" ] || continue
    echo "$f: $(grep -c ';R3a;characteristic;' "$f") characteristic, $(grep -c 'NOT characteristic' "$f") NOT characteristic, $(grep -c ';not R3a now;' "$f") not R3a now ($(grep -c ';not R3a now;survive;' "$f") survive), $(grep -c ';error;' "$f") errors"
done
