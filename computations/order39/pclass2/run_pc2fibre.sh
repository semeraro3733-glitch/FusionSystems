#!/bin/sh
# Stage 1b and Stage 2 for the fibre products which survive Stage 1a (pclass2/notes.md, Lemma 8):
# collects them into the family "pc2fibre" (pclass2/fibre_collect.py), runs Stage 1b on the new
# ones (pclass2/fibre/pc2fibre_stage1b.txt) and Stage 2 on the survivors without a result
# (logs/stage2_pc2fibre.<index>*, one GAP process each, memory and time limits as run_stage2.sh).
# Resumable; run it again when more fibre products are finished.
#   usage: sh pclass2/run_pc2fibre.sh
DIR=$(cd "$(dirname "$0")/.." && pwd)
cd "$DIR"
MEM=${MEM:-4g}; TLIMIT=${TLIMIT:-14400}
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
  gap -q -b -o "$MEM" -l ";$DIR/../../gap" scripts/stage1b.g -c 'FS39_RunStage1b( "pc2fibre", 0, [ '"$todo"' ], "'"$OUT.part"'" ); QUIT;' > pclass2/fibre/pc2fibre_stage1b.run 2>&1 < /dev/null
  [ -f "$OUT.part" ] && cat "$OUT.part" >> "$OUT" && rm -f "$OUT.part"
fi
# the survivors isomorphic to known.5 or known.6, whose Stage 2 takes hours and is done once for
# the known group, are recorded in $ISO first (pclass2/iso_known.g)
new=$(awk -F';' 'FILENAME == ARGV[1] || FILENAME == ARGV[2] || FILENAME == ARGV[3] { ex[$1] = 1; next } $2 == "survive" && !($1 in ex) { print $1 }' "$EXCL" "$ISO" "$DEF" "$OUT" | while read i; do [ -s "logs/stage2_pc2fibre.${i}_result.log" ] || echo "$i"; done | tr '\n' ',' | sed 's/,$//')
if [ -n "$new" ]; then
  gap -q -b -o "$MEM" -l ";$DIR/../../gap" pclass2/iso_known.g -c 'FB_IsoKnown( [ '"$new"' ], "'"$ISO"'" ); QUIT;' > pclass2/fibre/iso_known.run 2>&1 < /dev/null
fi
# Stage 2 in W2 parallel workers (default 2): each takes the next group without a result whose
# lock directory logs/locks/stage2_pc2fibre.<index> it can create (a lock whose worker no longer
# runs, e.g. after a restart of the container, is removed), and skips groups whose Stage 2 runs
# in another process
W2=${W2:-2}
mkdir -p logs/locks
worker() {
  # (the groups which already ran out of time or memory once, logs/stage2_unfinished.txt, come last,
  # so that the many quick groups are not held up by a few that take days; 20 November 2026)
  touch logs/stage2_unfinished.txt
  for i in $(awk -F';' 'FILENAME == ARGV[1] || FILENAME == ARGV[2] || FILENAME == ARGV[3] { ex[$1] = 1; next } FILENAME == ARGV[4] { split($1, a, "."); heavy[a[2]] = 1; next } $2 == "survive" && !($1 in ex) { if ($1 in heavy) h = h " " $1; else print $1 } END { n = split(h, b, " "); for (k = 1; k <= n; k++) print b[k] }' "$EXCL" "$ISO" "$DEF" logs/stage2_unfinished.txt "$OUT"); do
    L="pc2fibre.$i"
    [ -s "logs/stage2_${L}_result.log" ] && continue
    grep -q "^$i;" "$DEF" 2>/dev/null && continue
    LK="logs/locks/stage2_$L"
    if [ -d "$LK" ]; then
      p=$(cat "$LK/pid" 2>/dev/null)
      if [ -n "$p" ] && tr '\0' ' ' < "/proc/$p/cmdline" 2>/dev/null | grep -q run_pc2fibre; then continue; fi
      rm -rf "$LK"
    fi
    mkdir "$LK" 2>/dev/null || continue
    echo $$ > "$LK/pid"
    if pgrep -f "FS39_RunStage2\\( \"pc2fibre\", 0, $i \\)" > /dev/null || [ -s "logs/stage2_${L}_result.log" ]; then rm -rf "$LK"; continue; fi
    # (a run that ends without a result but got further in its Borel loop, i.e. wrote more
    # checkpoint entries, because it reached the memory limit after many Borel subgroups or the
    # time limit, is started again at once: it continues from its checkpoint; 19 November 2026)
    while :; do
      before=$(grep -c '^E ' "logs/stage2_${L}_ckpt.txt" 2>/dev/null); before=${before:-0}
      timeout "$TLIMIT" gap -q -b -o "$MEM" -l ";$DIR/../../gap" scripts/stage2.g \
          -c 'SetInfoLevel( InfoFusionSystems, 1 ); FS39_RunStage2( "pc2fibre", 0, '"$i"' ); QUIT;' > "logs/stage2_${L}.run" 2>&1 < /dev/null
      rc=$?
      [ -s "logs/stage2_${L}_result.log" ] && break
      after=$(grep -c '^E ' "logs/stage2_${L}_ckpt.txt" 2>/dev/null); after=${after:-0}
      if [ "$after" -ge $((before + 20)) ] && { [ $rc = 124 ] || grep -q "reached the pre-set memory limit" "logs/stage2_${L}.run" 2>/dev/null; }; then
        echo "$L;rc=$rc;resumed from the checkpoint ($before -> $after Borel subgroups) $(date -u)" >> logs/stage2_resumed.txt
        continue
      fi
      break
    done
    if [ ! -s "logs/stage2_${L}_result.log" ]; then
      echo "$L;rc=$rc;$(tail -n 1 "logs/stage2_${L}.log" 2>/dev/null | cut -c1-120)" >> logs/stage2_unfinished.txt
      # deferred (10g) if GAP reached its own memory limit, or if the process was killed from
      # outside (rc 137, e.g. by the memory cgroup when other processes use the memory) three times
      if grep -q "reached the pre-set memory limit" "logs/stage2_${L}.run" 2>/dev/null; then
        echo "$i;out of memory with $MEM ($(date -u))" >> "$DEF"
      elif [ $rc = 137 ]; then
        echo "$i" >> logs/stage2_pc2fibre_killed.txt
        if [ "$(grep -c "^$i\$" logs/stage2_pc2fibre_killed.txt)" -ge 3 ]; then
          echo "$i;killed three times with $MEM ($(date -u))" >> "$DEF"
        fi
      fi
    fi
    rm -rf "$LK"
  done
}
k=1
while [ $k -le $W2 ]; do
  ( worker ) &
  k=$((k + 1))
  sleep 5
done
wait
echo "pc2fibre: $(wc -l < data/groups/pc2fibre.txt) groups ($(wc -l < "$EXCL") not needed by Lemma 10, $(wc -l < "$ISO") isomorphic to groups treated elsewhere, $(wc -l < "$DEF") deferred), $(grep -c ';survive;' "$OUT") survive Stage 1b, $(ls logs/stage2_pc2fibre.*_result.log 2>/dev/null | wc -l) Stage 2 results, systems on: $(awk -F';' '$2 > 0 { print $1 }' logs/stage2_pc2fibre.*_result.log 2>/dev/null | tr '\n' ' ') $(date -u)" >> pclass2/fibre/pc2fibre_runs.txt
