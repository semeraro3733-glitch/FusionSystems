#!/bin/sh
# Restart the runners of the second campaign if they are not running (after a restart of the
# machine); everything they do is resumable.
DIR=$(cd "$(dirname "$0")/.." && pwd)
cd "$DIR"
# order38/scripts/reduce.g and stage2_ckpt.g read from the absolute path /home/user/FusionSystems
[ -e /home/user/FusionSystems ] || { ln -s "$(cd "$DIR/.." && pwd)" /home/user/FusionSystems; echo "created the link /home/user/FusionSystems"; }
if ! pgrep -f 'sh scripts/campaign3.sh' > /dev/null; then
  if ! grep -q "queue finished" logs/campaign3.log 2>/dev/null; then
    nohup sh scripts/campaign3.sh >> logs/campaign3.out 2>&1 &
    echo "restarted campaign3"
  fi
fi
if ! pgrep -f 'sh scripts/follow3.sh' > /dev/null; then
  W=2 nohup sh scripts/follow3.sh >> logs/follow3.out 2>&1 &
  echo "restarted follow3"
fi
# Stage 2 of r6c4.8 (first campaign), until it has a result
if [ ! -s logs/stage2_r6c4.8_result.log ] && ! pgrep -f 'FS39_RunStage2\( 6, 4, 8 \)' > /dev/null; then
  MEM=7g TLIMIT=172800 nohup sh scripts/run_stage2.sh 6 4 8 > /dev/null 2>&1 &
  echo "restarted Stage 2 of r6c4.8"
fi
# Stage 2 of the known groups 5 and 6 after r6c4.8
if ! pgrep -f 'run_known_chain.sh' > /dev/null && ! pgrep -f 'FS39_RunStage2\( "known"' > /dev/null && { [ ! -s logs/stage2_known.5_result.log ] || [ ! -s logs/stage2_known.6_result.log ]; }; then
  nohup sh scripts/run_known_chain.sh > /dev/null 2>&1 &
  echo "restarted the Stage 2 chain of the known groups 5 and 6"
fi
# interrupted reruns of incomplete Stage 2 results (scripts/rerun_incomplete.sh)
if ! pgrep -f 'rerun_incomplete.sh' > /dev/null; then
  for f in logs/superseded/stage2_r*c*.*_result.log; do
    [ -e "$f" ] || continue
    L=$(basename "$f" _result.log)
    if [ ! -s "logs/${L}_result.log" ]; then
      nohup sh scripts/rerun_incomplete.sh >> logs/rerun_incomplete.out 2>&1 &
      echo "restarted the reruns of incomplete Stage 2 results"
      break
    fi
  done
fi
# the fibre products of pclass2/notes.md, Lemma 8 (resumable)
if ! pgrep -f 'pclass2/run_fibre.sh' > /dev/null && ! grep -q "fibre n = 2 done" pclass2/fibre/done.txt 2>/dev/null; then
  W=4 nohup sh pclass2/run_fibre.sh > /dev/null 2>&1 &
  echo "restarted the fibre products (pclass2/run_fibre.sh)"
fi
if ! pgrep -f 'pclass2/run_fibre2.sh' > /dev/null && ! grep -q "fibre n = 6 done" pclass2/fibre/done.txt 2>/dev/null; then
  nohup sh pclass2/run_fibre2.sh > /dev/null 2>&1 &
  echo "restarted the fibre products n = 3 .. 6 (pclass2/run_fibre2.sh)"
fi
if ! pgrep -f 'pclass2/follow_pc2fibre.sh' > /dev/null && ! grep -q "pc2fibre follow-up finished" pclass2/fibre/done.txt 2>/dev/null; then
  nohup sh pclass2/follow_pc2fibre.sh > /dev/null 2>&1 &
  echo "restarted the Stage 1b/2 follow-up of the fibre products (pclass2/follow_pc2fibre.sh)"
fi
# the deferred Stage 2 runs of pc2fibre (out of memory with the default limit), after the known groups
# (not while pclass2/fibre/run_deferred.paused exists: the 10g runs can cause OOM kills of the workers)
if ! pgrep -f 'pclass2/run_deferred.sh' > /dev/null && ! grep -q "deferred pc2fibre runs finished" pclass2/fibre/done.txt 2>/dev/null && [ ! -f pclass2/fibre/run_deferred.paused ]; then
  nohup sh pclass2/run_deferred.sh >> pclass2/fibre/run_deferred.out 2>&1 &
  echo "restarted the deferred pc2fibre runs (pclass2/run_deferred.sh)"
fi
# one more single-worker pc2fibre Stage 2 runner next to the two workers of run_pc2fibre.sh
# (they share the lock directories), while groups without a result are left
if ! pgrep -f 'pclass2/run_pc2fibre_s2.sh' > /dev/null && ! grep -q "pc2fibre follow-up finished" pclass2/fibre/done.txt 2>/dev/null; then
  nohup sh pclass2/run_pc2fibre_s2.sh > /dev/null 2>&1 &
  echo "restarted a single-worker pc2fibre Stage 2 runner (pclass2/run_pc2fibre_s2.sh)"
fi
# Stage 1a of the family q9302 (the descendants of 2187#9302), at nice 10, until it is assembled
if [ -f data/groups/q9302.txt ] && [ ! -f data/stage1a/q9302.txt ] && ! pgrep -f 'run_stage1a_named.sh q9302' > /dev/null; then
  nohup nice -n 10 sh scripts/run_stage1a_named.sh q9302 2 > /dev/null 2>&1 &
  echo "restarted Stage 1a of q9302 (scripts/run_stage1a_named.sh, nice 10)"
fi
# the units of r3c5 (resumed with one worker on 22 November 2026; work/r3c5/resume is removed when
# the family is done)
if [ -f work/r3c5/resume ] && ! pgrep -f 'run_units.sh 3 5' > /dev/null; then
  nohup sh scripts/run_units.sh 3 5 1 > /dev/null 2>&1 &
  echo "restarted the r3c5 units with one worker (scripts/run_units.sh 3 5 1)"
fi
# the temporary directories of finished GAP processes (scripts/tmpclean.sh)
if ! pgrep -f 'scripts/tmpclean.sh' > /dev/null; then
  nohup sh scripts/tmpclean.sh > /dev/null 2>&1 &
  echo "restarted the cleaner of GAP's temporary directories (scripts/tmpclean.sh)"
fi
# the OOM killer should choose other processes before the Stage 2 runs of the known groups
sleep 5; sh scripts/oom_protect.sh
for p in $(pgrep -f 'run_stage1a_named.sh|run_pc2fibre_s2.sh'); do echo 1000 > /proc/$p/oom_score_adj 2>/dev/null; done
