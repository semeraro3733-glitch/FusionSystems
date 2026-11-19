#!/bin/sh
# Stage 1b and Stage 2 for the fibre products which survive Stage 1a (pclass2/notes.md, Lemma 8):
# collects them into the family "pc2fibre" (pclass2/fibre_collect.py), runs Stage 1b on the new
# ones (pclass2/fibre/pc2fibre_stage1b.txt) and Stage 2 on the survivors without a result
# (logs/stage2_pc2fibre.<index>*, one GAP process each, memory and time limits as run_stage2.sh).
# Resumable; run it again when more fibre products are finished.
#   usage: sh pclass2/run_pc2fibre.sh
DIR=$(cd "$(dirname "$0")/.." && pwd)
cd "$DIR"
MEM=${MEM:-4g}; TLIMIT=${TLIMIT:-7200}
python3 pclass2/fibre_collect.py
# results which ended INCOMPLETE because a candidate search was too large (before
# scripts/pclass2_a2.g) are redone once; the old files go to logs/superseded/
mkdir -p logs/superseded
for f in $(grep -l INCOMPLETE logs/stage2_pc2fibre.*_result.log 2>/dev/null); do
  L=$(basename "$f" _result.log)
  [ -e "logs/superseded/${L}_result.log" ] && continue
  grep -q "too large for the enumeration\|perfect subgroups could not be computed" "logs/$L.log" 2>/dev/null || continue
  for g in "logs/$L.log" "logs/${L}_result.log" "logs/${L}_ckpt.txt"; do [ -e "$g" ] && mv "$g" logs/superseded/; done
done
OUT=pclass2/fibre/pc2fibre_stage1b.txt
touch "$OUT"
# the lines of a Stage 1b run interrupted earlier (e.g. by a restart of the container) are kept:
# complete lines (ending with the time) of groups without a line in $OUT
if [ -f "$OUT.part" ]; then
  awk -F';' 'FILENAME == ARGV[1] { done[$1] = 1; next } !($1 in done) && $NF ~ /^[0-9]+$/ { print; done[$1] = 1 }' "$OUT" "$OUT.part" >> "$OUT"
  rm -f "$OUT.part"
fi
# the groups not needed by Lemma 10 of pclass2/notes.md (written by fibre_collect.py), and the
# groups shown to be isomorphic to a group treated elsewhere (pc2fibre_isomorphic.txt, by hand:
# index;group;reason), are skipped
EXCL=pclass2/fibre/pc2fibre_excluded.txt
ISO=pclass2/fibre/pc2fibre_isomorphic.txt
# groups whose Stage 2 ran out of memory are deferred (index;reason) and run later with more memory
# (like known.5, about 6-10 GB), one at a time
DEF=pclass2/fibre/pc2fibre_deferred.txt
touch "$EXCL" "$ISO" "$DEF"
todo=$(awk -F';' 'FILENAME == ARGV[1] || FILENAME == ARGV[2] || FILENAME == ARGV[3] { done[$1] = 1; next } !($1 in done) { print $1 }' "$OUT" "$EXCL" "$ISO" data/groups/pc2fibre.txt | tr '\n' ',' | sed 's/,$//')
if [ -n "$todo" ]; then
  # (written to a part file, appended to the output when the process ends; see above for an
  # interrupted run)
  gap -q -b -o "$MEM" -l ";$DIR/../gap" scripts/stage1b.g -c 'FS39_RunStage1b( "pc2fibre", 0, [ '"$todo"' ], "'"$OUT.part"'" ); QUIT;' > pclass2/fibre/pc2fibre_stage1b.run 2>&1 < /dev/null
  [ -f "$OUT.part" ] && cat "$OUT.part" >> "$OUT" && rm -f "$OUT.part"
fi
# the survivors isomorphic to known.5 or known.6, whose Stage 2 takes hours and is done once for
# the known group, are recorded in $ISO first (pclass2/iso_known.g)
new=$(awk -F';' 'FILENAME == ARGV[1] || FILENAME == ARGV[2] || FILENAME == ARGV[3] { ex[$1] = 1; next } $2 == "survive" && !($1 in ex) { print $1 }' "$EXCL" "$ISO" "$DEF" "$OUT" | while read i; do [ -s "logs/stage2_pc2fibre.${i}_result.log" ] || echo "$i"; done | tr '\n' ',' | sed 's/,$//')
if [ -n "$new" ]; then
  gap -q -b -o "$MEM" -l ";$DIR/../gap" pclass2/iso_known.g -c 'FB_IsoKnown( [ '"$new"' ], "'"$ISO"'" ); QUIT;' > pclass2/fibre/iso_known.run 2>&1 < /dev/null
fi
for i in $(awk -F';' 'FILENAME == ARGV[1] || FILENAME == ARGV[2] || FILENAME == ARGV[3] { ex[$1] = 1; next } $2 == "survive" && !($1 in ex) { print $1 }' "$EXCL" "$ISO" "$DEF" "$OUT"); do
  L="pc2fibre.$i"
  [ -s "logs/stage2_${L}_result.log" ] && continue
  timeout "$TLIMIT" gap -q -b -o "$MEM" -l ";$DIR/../gap" scripts/stage2.g \
      -c 'SetInfoLevel( InfoFusionSystems, 1 ); FS39_RunStage2( "pc2fibre", 0, '"$i"' ); QUIT;' > "logs/stage2_${L}.run" 2>&1 < /dev/null
  rc=$?
  if [ ! -s "logs/stage2_${L}_result.log" ]; then
    echo "$L;rc=$rc;$(tail -n 1 "logs/stage2_${L}.log" 2>/dev/null | cut -c1-120)" >> logs/stage2_unfinished.txt
    if grep -q "reached the pre-set memory limit" "logs/stage2_${L}.run" 2>/dev/null || [ $rc = 137 ]; then
      echo "$i;out of memory with $MEM ($(date -u))" >> "$DEF"
    fi
  fi
done
echo "pc2fibre: $(wc -l < data/groups/pc2fibre.txt) groups ($(wc -l < "$EXCL") not needed by Lemma 10, $(wc -l < "$ISO") isomorphic to groups treated elsewhere, $(wc -l < "$DEF") deferred), $(grep -c ';survive;' "$OUT") survive Stage 1b, $(ls logs/stage2_pc2fibre.*_result.log 2>/dev/null | wc -l) Stage 2 results, systems on: $(awk -F';' '$2 > 0 { print $1 }' logs/stage2_pc2fibre.*_result.log 2>/dev/null | tr '\n' ' ') $(date -u)" >> pclass2/fibre/pc2fibre_runs.txt
