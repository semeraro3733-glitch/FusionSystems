#!/bin/sh
# A single Stage 2 worker for the family pc2fibre, the same as the workers of run_pc2fibre.sh (lock
# directories logs/locks/stage2_pc2fibre.<index>, shared with them), for use while run_pc2fibre.sh
# is still in Stage 1b.  Ends when no group without a result is left.
#   usage: sh pclass2/run_pc2fibre_s2.sh
DIR=$(cd "$(dirname "$0")/.." && pwd)
cd "$DIR"
MEM=${MEM:-4g}; TLIMIT=${TLIMIT:-14400}
OUT=pclass2/fibre/pc2fibre_stage1b.txt
EXCL=pclass2/fibre/pc2fibre_excluded.txt
ISO=pclass2/fibre/pc2fibre_isomorphic.txt
DEF=pclass2/fibre/pc2fibre_deferred.txt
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
worker
