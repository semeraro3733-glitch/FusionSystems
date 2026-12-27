#!/bin/sh
# After all units of a large family are done (scripts/run_units.sh): the codes of the groups
# which survive Stage 1a become the (sparse) family file data/groups/<family>.txt, and their
# Stage 1a lines (with the error lines) data/stage1a/<family>.txt, the inputs of Stage 1b and
# Stage 2.  The complete Stage 1a results stay in data/stage1a/<family>/u<j>.txt.gz.
# Units finished by a helper session (an "A j ..." record in data/helpers/<family>.txt and no file
# here) count as done; their survivors are treated by the helper (B and S records, HELPERS.md), so
# they are not in the family file.  The lines of data/stage1a/<family>_reruns.txt (error groups
# decided by scripts/rerun_errors.sh) replace the error lines of the units.
#   usage: sh scripts/finish_units.sh rank pclass
DIR=$(cd "$(dirname "$0")/.." && pwd)
R=$1; C=$2; FAM="r${R}c${C}"
OUTD="$DIR/data/stage1a/$FAM"
HREC="$DIR/data/helpers/$FAM.txt"; RER="$DIR/data/stage1a/${FAM}_reruns.txt"
touch "$RER"
NU=$(wc -l < "$DIR/work/$FAM/units.txt"); ND=0; NH=0
for j in $(seq 1 "$NU"); do
  if [ -f "$OUTD/u$j.txt.gz" ]; then ND=$((ND + 1))
  elif [ -f "$HREC" ] && grep -q "^A $j " "$HREC"; then NH=$((NH + 1))
  fi
done
if [ $((ND + NH)) -ne "$NU" ]; then echo "$FAM: only $ND + $NH (helper) of $NU units done"; exit 1; fi
# the survivors of a rerun need their codes too (not produced by the reruns): they are taken from
# data/stage1a/<family>_reruns_codes.txt (same format as the u<j>_codes.txt files, written by hand);
# stop if one is missing
RERC="$DIR/data/stage1a/${FAM}_reruns_codes.txt"; touch "$RERC"
cat "$OUTD"/u*_codes.txt "$RERC" | sort -u | sort -t';' -k1,1n > "$DIR/data/groups/$FAM.txt.tmp" && mv "$DIR/data/groups/$FAM.txt.tmp" "$DIR/data/groups/$FAM.txt"
miss=$(awk -F';' 'FILENAME == ARGV[1] { c[$1] = 1; next } $2 == "survive" && !($1 in c) { print $1 }' "$DIR/data/groups/$FAM.txt" "$RER")
if [ -n "$miss" ]; then echo "$FAM: survivors in $RER without a code (add them to $RERC): $miss"; exit 1; fi
zcat "$OUTD"/u*.txt.gz | awk -F';' 'FILENAME == ARGV[1] { rer[$1] = $0; next } $2 == "error" && ($1 in rer) { $0 = rer[$1] } $2 != "reject"' "$RER" - \
  | sort -t';' -k1,1n > "$DIR/data/stage1a/$FAM.txt.tmp" && mv "$DIR/data/stage1a/$FAM.txt.tmp" "$DIR/data/stage1a/$FAM.txt"
NG=$(zcat "$OUTD"/u*.txt.gz | wc -l)
NGH=0
for j in $(seq 1 "$NU"); do
  if [ ! -f "$OUTD/u$j.txt.gz" ] && [ -f "$HREC" ]; then
    NGH=$((NGH + $(awk -v j="$j" '$1 == "A" && $2 == j { print $3 }' "$HREC" | head -1)))
  fi
done
echo "$FAM: $NG groups in $ND units here and $NGH in $NH helper units, $(grep -c ';survive;' "$DIR/data/stage1a/$FAM.txt") survive here, $(grep -c ';error;' "$DIR/data/stage1a/$FAM.txt") errors ($(grep -c . "$RER") decided by reruns)" >> "$DIR/logs/stage1a_done.txt"
