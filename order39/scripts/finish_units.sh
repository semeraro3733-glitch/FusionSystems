#!/bin/sh
# After all units of a large family are done (scripts/run_units.sh): the codes of the groups
# which survive Stage 1a become the (sparse) family file data/groups/<family>.txt, and their
# Stage 1a lines (with the error lines) data/stage1a/<family>.txt, the inputs of Stage 1b and
# Stage 2.  The complete Stage 1a results stay in data/stage1a/<family>/u<j>.txt.gz.
#   usage: sh scripts/finish_units.sh rank pclass
DIR=$(cd "$(dirname "$0")/.." && pwd)
R=$1; C=$2; FAM="r${R}c${C}"
OUTD="$DIR/data/stage1a/$FAM"
NU=$(wc -l < "$DIR/work/$FAM/units.txt"); ND=$(ls "$OUTD"/u*.txt.gz 2>/dev/null | wc -l)
if [ "$ND" -ne "$NU" ]; then echo "$FAM: only $ND of $NU units done"; exit 1; fi
cat "$OUTD"/u*_codes.txt | sort -u | sort -t';' -k1,1n > "$DIR/data/groups/$FAM.txt.tmp" && mv "$DIR/data/groups/$FAM.txt.tmp" "$DIR/data/groups/$FAM.txt"
zcat "$OUTD"/u*.txt.gz | awk -F';' '$2 != "reject"' | sort -t';' -k1,1n > "$DIR/data/stage1a/$FAM.txt.tmp" && mv "$DIR/data/stage1a/$FAM.txt.tmp" "$DIR/data/stage1a/$FAM.txt"
echo "$FAM: $(zcat "$OUTD"/u*.txt.gz | wc -l) groups in $NU units, $(grep -c ';survive;' "$DIR/data/stage1a/$FAM.txt") survive, $(grep -c ';error;' "$DIR/data/stage1a/$FAM.txt") errors" >> "$DIR/logs/stage1a_done.txt"
