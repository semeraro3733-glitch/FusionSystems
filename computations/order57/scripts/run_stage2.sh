#!/bin/sh
# Stage 2 for the given library numbers, one after the other (each in its own
# GAP process; a finished id, with logs/stage2_<id>_result.log, is skipped).
#   usage: sh scripts/run_stage2.sh id1 [id2 ...]        (P, N, FSDIR, MEM from the environment;
#          DIV: a divisor of |Out_F(S)| forced by the automizer candidates, see FS76_OutFSDivisor in stage2.g;
#          FILTER=true: the filter FS76_BorelFilterTwoEssentials for the Borel subgroups;
#          LAZY=true: the Borel subgroups are formed in the model of Aut(S) only when they are treated;
#          BOREL: FS_Options.borelMethod, "auto" (default), "cover", "latticecover" or "lattice";
#          PERSIST=true: the list of the Borel subgroups is kept in logs/stage2_<id>_borels.g (see stage2.g);
#          SEED: the seed of the random sources for the closures of Out(P), see FS57_Seed in stage2.g;
#          PART="r m": only the Borel subgroups number i with (i-1) mod m = r (needs PERSIST=true; a part
#          with r > 0 waits for the list written by the part 0; then scripts/merge_parts.py and a run without PART))
DIR=$(cd "$(dirname "$0")/.." && pwd)
P=${P:-5}; N=${N:-7}; FSDIR=${FSDIR:-$DIR}; MEM=${MEM:-6g}; DIV=${DIV:-1}; FILTER=${FILTER:-true}; LAZY=${LAZY:-true}; BOREL=${BOREL:-auto}; PERSIST=${PERSIST:-true}; PART=${PART:-0 1}
PR=${PART% *}; PM=${PART#* }
mkdir -p "$FSDIR/logs" "$FSDIR/data/systems"
for id in "$@"; do
  [ -s "$FSDIR/logs/stage2_${id}_result.log" ] && continue
  # deferred groups (an elementary abelian proto-essential subgroup whose row
  # of the table of GL_6(5) is not computed yet, see data/gl6_types.txt)
  if [ -s "$FSDIR/logs/stage2_defer.txt" ] && grep -qx "$id" "$FSDIR/logs/stage2_defer.txt"; then
    echo "$id deferred $(date -u +%FT%TZ)" >> "$FSDIR/logs/stage2_deferred.log"; continue
  fi
  RUN="$FSDIR/logs/stage2_${id}.run"
  if [ "$PM" -gt 1 ]; then
    RUN="$FSDIR/logs/stage2_${id}_part${PR}of${PM}.run"
    # the parts other than the first wait for the list of the Borel subgroups
    if [ "$PR" -gt 0 ]; then while [ ! -s "$FSDIR/logs/stage2_${id}_borels.g" ]; do sleep 20; done; fi
  fi
  # a group listed in logs/stage2_timeout.txt is left to the long runs
  if [ -z "$LONGRUN" ] && grep -qx "$id" "$FSDIR/logs/stage2_timeout.txt" 2>/dev/null; then continue; fi
  # a group whose previous attempt did not finish the set-up (its log has no
  # line with the number of Borel subgroups) is passed to the long runs
  # (scripts/run_stage2_long.sh, which sets LONGRUN=1): repeating the set-up
  # under the short limits of the sweep would waste the time
  if [ -z "$LONGRUN" ] && [ "$PM" -le 1 ] && grep -q "^$id attempt [0-9]* .*not finished" "$FSDIR/logs/stage2_attempts.txt" 2>/dev/null \
     && ! grep -q 'Borel subgroups,' "$FSDIR/logs/stage2_${id}.log" 2>/dev/null; then
    grep -qx "$id" "$FSDIR/logs/stage2_timeout.txt" 2>/dev/null || echo "$id" >> "$FSDIR/logs/stage2_timeout.txt"
    echo "$id passed to the long runs $(date -u +%FT%TZ)" >> "$FSDIR/logs/stage2_attempts.txt"
    continue
  fi
  # keep the log of the previous attempt
  [ -s "$RUN" ] && mv -f "$RUN" "$RUN.prev"
  gap -q -b -o $MEM -l ";$DIR/../../gap" -c 'FS76_P := '"$P"'; FS76_N := '"$N"'; FS76_DIR := "'"$FSDIR"'"; FS76_OutFSDivisor := '"$DIV"'; FS76_UseBorelFilter := '"$FILTER"'; FS76_LazyBorels := '"$LAZY"'; FS76_PersistBorels := '"$PERSIST"'; FS76_Part := [ '"$PR"', '"$PM"' ]; FS57_Seed := '"${SEED:-1}"';' "$DIR/scripts/stage2.g" \
      -c 'FS_Options.borelMethod := "'"$BOREL"'"; SetInfoLevel( InfoFusionSystems, 2 ); FS76_RunStage2( '"$id"' ); QUIT;' > "$RUN" 2>&1 < /dev/null
done
