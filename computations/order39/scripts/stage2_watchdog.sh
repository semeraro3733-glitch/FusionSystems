#!/bin/sh
# Watchdog for the Stage 2 runs of the given families (29 November 2026).  For some groups of rank 6
# the default state of the random sources (FS39_SEED = 1, scripts/stage2.g) leads a randomised
# routine for permutation groups into a very long computation, while another seed finishes in a few
# minutes (r6c3.50979: no progress after 30 minutes with the seed 1, twice; 266 s with the seed 2).
#  * A Stage 2 process of one of the families running with the seed 1 for more than T1 seconds of CPU time, and
#    still in its setup (no Borel subgroup in its checkpoint), is stopped; its runner
#    (scripts/run_stage2_par.sh) then records it in logs/stage2_unfinished.txt.
#  * Every group of these families in logs/stage2_unfinished.txt without a result is run again with
#    FS39_SEED := 2 (after its checkpoint is moved to logs/superseded/, since the Borel subgroups may
#    come in another order), at most once; the attempts are listed in logs/stage2_reseed.txt.
# The two parts run as two processes (mode "stop" and mode "retry"), until stopped.
#   usage: sh scripts/stage2_watchdog.sh stop T1 family [family ...]     (e.g. stop 1500 r6c3 q9302)
#          sh scripts/stage2_watchdog.sh retry family [family ...]
DIR=$(cd "$(dirname "$0")/.." && pwd)
cd "$DIR" || exit 1
MODE=$1; shift
if [ "$MODE" = stop ]; then T1=$1; shift; fi
FAMS="$*"
touch logs/stage2_reseed.txt logs/stage2_unfinished.txt
mkdir -p logs/superseded
pattern() {   # the argument list of FS39_RunStage2 for a family
  case "$1" in
    r[0-9]c[0-9]) r=${1#r}; r=${r%c*}; c=${1#*c}; echo "$r, $c, " ;;
    *) echo "\"$1\", 0, " ;;
  esac
}
while :; do
  for FAM in $FAMS; do
    P=$(pattern "$FAM")
    # (1) stop seed-1 runs older than T1
    [ "$MODE" = stop ] && for pid in $(pgrep -f "^/opt/gapenv.*FS39_RunStage2"); do
      cmd=$(tr '\0' ' ' < /proc/$pid/cmdline 2>/dev/null)
      case "$cmd" in *"FS39_RunStage2( $P"*) ;; *) continue ;; esac
      case "$cmd" in *FS39_SEED*) continue ;; esac
      # (from 29 November 2026, about 09:45 UTC: the CPU time of the process, not the elapsed time; under a
      # load of 12-15 on four cores, setups needing 8-10 minutes of CPU, such as r6c3.83518, took more than
      # T1 seconds of elapsed time)
      et=$(ps -o times= -p "$pid" 2>/dev/null | tr -d ' ')
      [ -n "$et" ] && [ "$et" -gt "$T1" ] || continue
      idx=$(echo "$cmd" | sed "s/.*FS39_RunStage2( $P\([0-9]*\) ).*/\1/")
      [ -s "logs/stage2_$FAM.${idx}_result.log" ] && continue
      # groups run deliberately without a limit (one label per line in logs/stage2_nowatch.txt) are not stopped
      grep -qx "$FAM.$idx" logs/stage2_nowatch.txt 2>/dev/null && continue
      # a run already in its Borel loop (B lines in its checkpoint) is making progress: not stopped
      grep -q "^B " "logs/stage2_$FAM.${idx}_ckpt.txt" 2>/dev/null && continue
      echo "$FAM.$idx: seed 1 stopped after $et s of CPU time $(date -u)" >> logs/stage2_reseed.txt
      kill "$pid"
    done
    # (2) rerun the unfinished groups with the seed 2, once each
    [ "$MODE" = retry ] && for L in $(grep "^$FAM\.[0-9]*;" logs/stage2_unfinished.txt | cut -d';' -f1 | sort -u); do
      [ -s "logs/stage2_${L}_result.log" ] && continue
      grep -q "^$L: seed 2 " logs/stage2_reseed.txt && continue
      idx=${L#*.}
      case "$FAM" in r[0-9]c[0-9]) RG=$(echo "$P" | sed 's/, $//') ;; *) RG="\"$FAM\", 0" ;; esac
      # (from 29 November 2026, about 10:05 UTC) a run stopped in its Borel loop (B lines in its checkpoint,
      # e.g. by the time limit of run_stage2_par.sh) is not a seed stall: it is resumed with the seed 1 from
      # its checkpoint, without a time limit, in the background
      if grep -q "^B " "logs/stage2_${L}_ckpt.txt" 2>/dev/null; then
        echo "$L: seed 2 skipped (stopped in its Borel loop, $(grep -c '^B ' "logs/stage2_${L}_ckpt.txt") Borel subgroups done; resumed with the seed 1 from its checkpoint, without a time limit) $(date -u)" >> logs/stage2_reseed.txt
        nohup gap -q -b -o 4g -l ";$DIR/../../gap" "$DIR/scripts/stage2.g" \
          -c 'SetInfoLevel( InfoFusionSystems, 1 ); FS39_RunStage2( '"$RG"', '"$idx"' ); QUIT;' > "logs/stage2_${L}.run" 2>&1 < /dev/null &
        continue
      fi
      [ -f "logs/stage2_${L}_ckpt.txt" ] && mv "logs/stage2_${L}_ckpt.txt" "logs/superseded/stage2_${L}_ckpt_seed1.txt"
      echo "$L: seed 2 started $(date -u)" >> logs/stage2_reseed.txt
      timeout 7200 gap -q -b -o 4g -l ";$DIR/../../gap" "$DIR/scripts/stage2.g" \
        -c 'SetInfoLevel( InfoFusionSystems, 1 ); FS39_SEED := 2; FS39_RunStage2( '"$RG"', '"$idx"' ); QUIT;' > "logs/stage2_${L}.run" 2>&1 < /dev/null
      rc=$?
      if [ -s "logs/stage2_${L}_result.log" ]; then
        echo "$L: seed 2 done (rc=$rc): $(cat "logs/stage2_${L}_result.log") $(date -u)" >> logs/stage2_reseed.txt
      else
        echo "$L: seed 2 FAILED (rc=$rc) $(date -u)" >> logs/stage2_reseed.txt
      fi
    done
  done
  sleep 60
done
