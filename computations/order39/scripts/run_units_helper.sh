#!/bin/sh
# Helper variant of scripts/run_units.sh, for a second machine working on the same large family
# from the other end: the units are taken in DESCENDING order (the last unit first), and units
# below the floor (the number in work/<family>/floor, read again before each unit, default 1) are
# not started, so the floor can be raised while the script runs when the first machine (which
# takes the units in ascending order) comes near.  Units which already have a result in
# data/stage1a/<family>/ (also ones copied from the other machine) are skipped.  The results are
# stored exactly as by scripts/run_units.sh (data/stage1a/<family>/u<j>.txt.gz and
# u<j>_codes.txt), so the units of both machines can be put together by copying the files;
# the log is logs/units_<family>_helper.log.  Everything else (watchdog, also for the generation
# with restarts under another seed (GBASE, GRATE, GMAX), resumption of interrupted units from
# work/<family>/u<j>.txt) is as in scripts/run_units.sh.
#   usage: sh scripts/run_units_helper.sh rank pclass [W]     (MEM default 3g, U default 3000)
# UNITS=<file> (default work/<family>/units.txt) takes the units from another list in the same
# format, e.g. a block of units in the middle of the family (the main session's part of r4c4).
DIR=$(cd "$(dirname "$0")/.." && pwd)
R=$1; C=$2; W=${3:-3}; MEM=${MEM:-3g}; U=${U:-3000}; STALL=${STALL:-2400}
GBASE=${GBASE:-600}; GRATE=${GRATE:-10}; GMAX=${GMAX:-6}
FAM="r${R}c${C}"
WORK="$DIR/work/$FAM"; OUTD="$DIR/data/stage1a/$FAM"
mkdir -p "$WORK/locks" "$OUTD" "$DIR/logs"
[ -f "$WORK/units.txt" ] || python3 "$DIR/scripts/units.py" "$R" "$C" "$U" >> "$DIR/logs/units_${FAM}_helper.log"
rm -rf "$WORK/locks"; mkdir -p "$WORK/locks"
# the number of groups with a line (distinct indices, so that a line written twice, e.g. by two
# processes on the same unit after an unclean restart, cannot make a unit look complete)
lines() { if [ -f "$1" ]; then cut -d';' -f1 "$1" | sort -u | wc -l; else echo 0; fi; }
# stop a GAP process together with its children (the pq process of anupq, which would otherwise go on
# computing after its GAP process is killed; 2 December 2026)
ptree() { echo "$1"; for _pc in $(pgrep -P "$1" 2>/dev/null); do ptree "$_pc"; done; }
stop_tree() { _pl=$(ptree "$1"); kill $_pl 2>/dev/null; sleep 2; kill -9 $_pl 2>/dev/null; }
run_unit() {
  j=$1; n=$2; segs=$3
  TMP="$WORK/u$j.txt"; CODES="$WORK/u${j}_codes.txt"; CUR="$WORK/u$j.cur"
  gsegs=$(python3 -c "import sys; print('[ ' + ', '.join('[ %s, %s, %s ]' % tuple(x.replace(':', '-').split('-')) for x in sys.argv[1].split(',')) + ' ]')" "$segs")
  tries=0; gtries=0
  while [ "$(lines "$TMP")" -lt "$n" ]; do
    tries=$((tries + 1))
    if [ "$tries" -gt 50 ]; then echo "u$j: giving up after $tries attempts $(date -u)" >> "$DIR/logs/units_${FAM}_helper.log"; return 1; fi
    before=$(lines "$TMP")
    # a cur file left by an interrupted run (e.g. "G ..." from a generation before a restart of the machine)
    # would make the first poll below see an old generation and stop the new process: removed first (the
    # GAP process writes it again; 7 December 2026, observed by helper A)
    rm -f "$CUR"
    gap -q -b -o "$MEM" -l ";$DIR/../../gap" "$DIR/scripts/unit1a.g" \
        -c 'FS39_UnitCurFile := "'"$CUR"'"; FS39_GenAttempt := '"$gtries"'; FS39_RunUnit( '"$R"', '"$C"', '"$gsegs"', "'"$TMP"'", "'"$CODES"'" ); QUIT;' \
        >> "$WORK/u$j.run" 2>&1 < /dev/null &
    pid=$!
    last=$before; idle=0; gstall=0
    while kill -0 $pid 2>/dev/null; do
      sleep 30
      cur=$(lines "$TMP")
      if [ "$cur" -gt "$last" ]; then last=$cur; idle=0; else idle=$((idle + 30)); fi
      what=$(cut -d' ' -f1 "$CUR" 2>/dev/null)
      if [ "$what" = "G" ]; then
        # the generation of the descendants of a parent: stopped after GBASE + n/GRATE seconds (at most STALL)
        nd=$(cut -d' ' -f3 "$CUR" 2>/dev/null); case "$nd" in ''|*[!0-9]*) nd=$((STALL * GRATE));; esac
        glim=$((GBASE + nd / GRATE)); [ "$glim" -gt "$STALL" ] && glim=$STALL
        gage=$(( $(date +%s) - $(stat -c %Y "$CUR" 2>/dev/null || date +%s) ))
        if [ "$gage" -ge "$glim" ]; then
          stop_tree $pid
          gstall=1
          break
        fi
      elif [ "$idle" -ge "$STALL" ]; then
        stop_tree $pid
        idx=$(cut -d' ' -f2 "$CUR" 2>/dev/null)
        [ -n "$idx" ] && echo "$idx;error;timeout after $STALL s;0" >> "$TMP"
        echo "u$j: timeout at index $idx $(date -u)" >> "$DIR/logs/units_${FAM}_helper.log"
        break
      fi
    done
    wait $pid 2>/dev/null
    after=$(lines "$TMP")
    what=$(cut -d' ' -f1 "$CUR" 2>/dev/null); idx=$(cut -d' ' -f2 "$CUR" 2>/dev/null)
    if [ "$after" -lt "$n" ] && [ "$what" = "G" ]; then
      # the generation of the descendants stalled (gstall = 1) or failed (memory limit?): restart with another
      # seed and initialisation of AutPGrp (FS39_GenAttempt, scripts/unit1a.g)
      gtries=$((gtries + 1))
      if [ "$gstall" = 1 ]; then why="stalled"; else why="failed"; fi
      if [ "$gtries" -gt "$GMAX" ]; then
        echo "u$j: the generation of the descendants $why (first index $idx) in $gtries attempts, unit left unfinished $(date -u)" >> "$DIR/logs/units_${FAM}_helper.log"
        return 1
      fi
      echo "u$j: the generation of the descendants $why (first index $idx), restarted with FS39_GenAttempt = $gtries $(date -u)" >> "$DIR/logs/units_${FAM}_helper.log"
      continue
    fi
    if [ "$after" -le "$before" ] && [ "$after" -lt "$n" ]; then
      # no progress (memory limit?): record the group which was being treated
      if [ -n "$idx" ] && ! grep -q "^$idx;" "$TMP" 2>/dev/null; then
        echo "$idx;error;the GAP process ended without a result;0" >> "$TMP"
        echo "u$j: no result for index $idx $(date -u)" >> "$DIR/logs/units_${FAM}_helper.log"
      fi
    fi
  done
  sort -t';' -k1,1n -u "$TMP" | gzip -9 -c > "$OUTD/u$j.txt.gz.tmp" && mv "$OUTD/u$j.txt.gz.tmp" "$OUTD/u$j.txt.gz"
  if [ -f "$CODES" ]; then sort -t';' -k1,1n -u "$CODES" > "$OUTD/u${j}_codes.txt.tmp"; else : > "$OUTD/u${j}_codes.txt.tmp"; fi
  mv "$OUTD/u${j}_codes.txt.tmp" "$OUTD/u${j}_codes.txt"
  rm -f "$TMP" "$CODES" "$CUR" "$WORK/u$j.run"
  echo "u$j: done ($n groups, $(wc -l < "$OUTD/u${j}_codes.txt") survive) $(date -u)" >> "$DIR/logs/units_${FAM}_helper.log"
}
floor() { f=$(cat "$WORK/floor" 2>/dev/null); case "$f" in ''|*[!0-9]*) echo 1;; *) echo "$f";; esac; }
# the number of active workers (work/<family>/workers, read again before each unit, default W):
# worker k stops before taking a new unit when k exceeds it
active() { f=$(cat "$WORK/workers" 2>/dev/null); case "$f" in ''|*[!0-9]*) echo "$W";; *) echo "$f";; esac; }
worker() {
  k=$1
  tac "${UNITS:-$WORK/units.txt}" | while IFS=';' read -r j first n segs; do
    [ "$j" -lt "$(floor)" ] && break
    [ "$k" -gt "$(active)" ] && break
    [ -f "$OUTD/u$j.txt.gz" ] && continue
    mkdir "$WORK/locks/u$j" 2>/dev/null || continue
    run_unit "$j" "$n" "$segs"
  done
}
for k in $(seq 1 "$W"); do worker "$k" & sleep 5; done
wait
NU=$(wc -l < "$WORK/units.txt"); ND=$(ls "$OUTD"/u*.txt.gz 2>/dev/null | wc -l)
echo "$FAM: $ND of $NU units done here or copied, floor $(floor), workers finished $(date -u)" >> "$DIR/logs/units_${FAM}_helper.log"
