#!/bin/sh
# Restart the runners of the second campaign if they are not running (after a restart of the
# machine); everything they do is resumable.
DIR=$(cd "$(dirname "$0")/.." && pwd)
cd "$DIR"
# The kernel groups processes by session for the scheduler (sched_autogroup_enabled = 1) and gives each session
# an equal share of the CPU, whatever the number of its processes.  All the runners started here share one
# session, while a side job started in a session of its own got as much CPU as all of them together (measured on
# 9 December 2026: 6% per production process, 66% per side job).  The weight of this session is raised; side
# jobs should be started with "echo 5 > /proc/self/autogroup" in their own session.
echo -5 > /proc/self/autogroup 2>/dev/null || true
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
# Stage 1b and Stage 2 of the family q9302 (two workers each), once its Stage 1a is assembled, until
# done (24 November 2026; run_stage1b_par.sh merges part files left by an interrupted run first);
# from 29 November 2026 after the records of Aut(S) in data/aut/q9302.txt (r6c3_9302/run_aut_ladder.sh,
# resumable, which exits at once when they are complete)
if [ -f data/stage1a/q9302.txt ] && ! grep -q "q9302 Stage 1b/2 done" logs/campaign3.log 2>/dev/null \
   && ! pgrep -f 'run_aut_ladder.sh' > /dev/null \
   && ! pgrep -f 'run_stage1b_par.sh q9302' > /dev/null && ! pgrep -f 'run_stage2_par.sh 2 q9302' > /dev/null; then
  nohup sh -c 'sh r6c3_9302/run_aut_ladder.sh 2 >> logs/aut_ladder_q9302.out 2>&1; MEM=4g CHUNK=40 sh scripts/run_stage1b_par.sh q9302 0 2; sh scripts/run_stage2_par.sh 2 q9302:0; echo "q9302 Stage 1b/2 done $(date -u)" >> logs/campaign3.log' >> logs/q9302_follow.out 2>&1 < /dev/null &
  echo "restarted Stage 1b/2 of q9302 (after the Aut(S) records)"
fi
# two more Stage 2 workers on r6c3, from the other end of its list, once Stage 1b/2 of q9302 are done
# (29 November 2026; scripts/stage2_reverse.sh), until follow3.sh records "2-done r6c3"
if grep -q "q9302 Stage 1b/2 done" logs/campaign3.log 2>/dev/null && ! grep -q "^2-done r6c3" logs/campaign3.log 2>/dev/null \
   && grep -q "^r6c3: Stage 1b done" logs/stage1b_done.txt 2>/dev/null && ! pgrep -f 'stage2_reverse.sh 6:3' > /dev/null; then
  nohup sh scripts/stage2_reverse.sh 6:3 2 > /dev/null 2>&1 < /dev/null &
  echo "restarted the reverse Stage 2 workers of r6c3 (scripts/stage2_reverse.sh 6:3 2)"
fi
# the Stage 2 watchdog of r6c3 and q9302 (29 November 2026; scripts/stage2_watchdog.sh: a run with the
# seed 1 is stopped after 1500 s and redone with the seed 2), until both families are done
if ! grep -q "^2-done r6c3" logs/campaign3.log 2>/dev/null || ! grep -q "q9302 Stage 1b/2 done" logs/campaign3.log 2>/dev/null; then
  if ! pgrep -f 'stage2_watchdog.sh stop' > /dev/null; then
    nohup sh scripts/stage2_watchdog.sh stop 1500 r6c3 q9302 > /dev/null 2>&1 < /dev/null &
    echo "restarted the Stage 2 watchdog (stop)"
  fi
  if ! pgrep -f 'stage2_watchdog.sh retry' > /dev/null; then
    nohup sh scripts/stage2_watchdog.sh retry r6c3 q9302 > /dev/null 2>&1 < /dev/null &
    echo "restarted the Stage 2 watchdog (retry)"
  fi
fi
# this session's block of r4c4 (u2001-u2345, descending; W from work/r4c4/main_workers, default 1)
# and its Stage 1b/2 loop (24 November 2026)
if [ -f work/r4c4/units_main.txt ] && ! pgrep -f 'run_units_helper.sh 4 4' > /dev/null; then
  W4=$(cat work/r4c4/main_workers 2>/dev/null); W4=${W4:-1}
  UNITS=work/r4c4/units_main.txt nohup sh scripts/run_units_helper.sh 4 4 "$W4" > /dev/null 2>&1 < /dev/null &
  echo "restarted this session's r4c4 block with $W4 worker(s)"
fi
if [ -f work/r4c4/units_main.txt ] && ! pgrep -f 'helper_follow.sh r4c4' > /dev/null; then
  nohup sh scripts/helper_follow.sh r4c4 >> logs/helper_follow_r4c4.log 2>&1 < /dev/null &
  echo "restarted the r4c4 follow loop (scripts/helper_follow.sh r4c4)"
fi
# the reduced descendants of 3^6#122 (r3c3_122/run122.sh; 2 December 2026): while units are left, with the number of
# workers in work/q122/workers (default 4); stale locks of units without a result are removed first (run122.sh does not)
if [ -f r3c3_122/run122.sh ] && [ "$(ls data/stage1a/q122/*.txt.gz 2>/dev/null | wc -l)" -lt 1216 ] && ! pgrep -f 'r3c3_122/run12[2].sh' > /dev/null; then
  for d in work/q122/locks/u*; do [ -d "$d" ] || continue; i=${d##*/u}; [ -f "data/stage1a/q122/u$i.txt.gz" ] || rmdir "$d"; done
  WQ=$(cat work/q122/workers 2>/dev/null); WQ=${WQ:-4}
  nohup sh r3c3_122/run122.sh "$WQ" > /dev/null 2>&1 < /dev/null &
  echo "q122 runner restarted by scripts/restart.sh (W=$WQ) $(date -u)" >> logs/units_q122.log
  echo "restarted the q122 runner with $WQ worker(s)"
fi
# the start of this session's part of r3c3 after q122 (what scratchpad/chain_r3c3.sh does), if a restart lost the chain:
# while work/r3c3/planned exists, once all 1216 q122 units have a result
if [ -f work/r3c3/planned ] && [ ! -f work/r3c3/active ] && [ "$(ls data/stage1a/q122/*.txt.gz 2>/dev/null | wc -l)" -ge 1216 ] && ! pgrep -f 'r3c3_122/run12[2].sh' > /dev/null; then
  head -n 161 data/stage1a/r3c3_units.txt > work/r3c3/units.txt.new && mv work/r3c3/units.txt.new work/r3c3/units.txt
  echo 4 > work/r3c3/workers; touch work/r3c3/active
  echo "r3c3 Stage 1a started here by scripts/restart.sh (u1-u161, 4 workers) $(date -u)" >> logs/units_r3c3.log
  echo "started this session's part of r3c3 (u1-u161)"
fi
# this session's part of r3c3 (from 2 December 2026, after q122): run_units.sh 3 3 with work/r3c3/units.txt (this
# session's units only) and the r3c3 follow loop, while work/r3c3/active exists
if [ -f work/r3c3/active ] && ! pgrep -f 'run_units.sh 3 3' > /dev/null; then
  W3=$(cat work/r3c3/workers 2>/dev/null); W3=${W3:-4}
  nohup sh scripts/run_units.sh 3 3 "$W3" > /dev/null 2>&1 < /dev/null &
  echo "restarted this session's r3c3 units with $W3 worker(s)"
fi
# (the numbers of workers W1B and W2 of the follow loop in work/r3c3/follow_workers, e.g. "2 2"; from 2 December 2026)
if [ -f work/r3c3/active ] && ! pgrep -f 'helper_follow.sh r3c3' > /dev/null; then
  FW=$(cat work/r3c3/follow_workers 2>/dev/null); F1=$(echo "$FW" | cut -d' ' -f1); F2=$(echo "$FW" | cut -d' ' -f2)
  W1B=${F1:-1} W2=${F2:-1} nohup sh scripts/helper_follow.sh r3c3 >> logs/helper_follow_r3c3.log 2>&1 < /dev/null &
  echo "restarted the r3c3 follow loop (scripts/helper_follow.sh r3c3, W1B=${F1:-1}, W2=${F2:-1})"
fi
# the units of the family q425 (validation/r4c3_425/run425.sh; 8 December 2026), while work/q425/active exists: the number
# of workers in work/q425/workers (default 1), the unit list work/q425/units.txt (default all 112); the locks of units
# without a result are removed first (run425.sh keeps the lock of a unit whose GAP process stopped); and its follow loop
if [ -f work/q425/active ] && ! pgrep -f 'r4c3_425/run42[5].sh' > /dev/null; then
  for d in work/q425/locks/u*; do [ -d "$d" ] || continue; i=${d##*/u}; [ -f "data/stage1a/q425/u$i.txt.gz" ] || rmdir "$d"; done
  WQ=$(cat work/q425/workers 2>/dev/null); WQ=${WQ:-1}
  # (9 December 2026) the units given to helper sessions (validation/r4c3_425/units_<letter>.txt) are not computed here
  # (run425.sh skips the units in work/q425/skip.txt)
  cat validation/r4c3_425/units_[A-Z].txt > work/q425/skip.txt 2>/dev/null
  # (9 December 2026) in a scheduler autogroup of its own: q425 is the largest remaining job, and its workers got about
  # 10% of a core each among the other runners of this script's autogroup
  UL=""; [ -f work/q425/units.txt ] && UL="$DIR/work/q425/units.txt"
  nohup setsid sh -c 'echo 0 > /proc/self/autogroup 2>/dev/null; exec sh validation/r4c3_425/run425.sh "$0" $1' "$WQ" "$UL" \
      > /dev/null 2>&1 < /dev/null &
  echo "restarted the q425 units with $WQ worker(s)"
fi
if [ -f work/q425/active ] && ! pgrep -f 'helper_follow.sh q425' > /dev/null; then
  nohup sh scripts/helper_follow.sh q425 >> logs/helper_follow_q425.log 2>&1 < /dev/null &
  echo "restarted the q425 follow loop (scripts/helper_follow.sh q425)"
fi
# the reduced units of q469, q440 and q453 and their follow loops (validation/r4c3_big/chain39.sh; 8 December 2026), while
# work/q4xx_active exists
if [ -f work/q4xx_active ] && ! pgrep -f 'r4c3_big/chain3[9].sh' > /dev/null; then
  nohup sh validation/r4c3_big/chain39.sh 2 > /dev/null 2>&1 < /dev/null &
  echo "restarted the q469/q440/q453 chain (validation/r4c3_big/chain39.sh)"
fi
# the family p9 (the groups of 3-class 3 with |P_2(S)| = 9 left by the tier-1 filter; validation/c3gen/run9s.sh and
# scripts/helper_follow.sh p9; 8 December 2026), while work/p9/active exists; the locks of units without a result
# are removed first
if [ -f work/p9/active ] && ! pgrep -f 'c3gen/run9[s].sh' > /dev/null; then
  for d in work/p9/locks/u*; do [ -d "$d" ] || continue; i=${d##*/u}; [ -f "data/stage1a/p9/u$i.txt.gz" ] || rmdir "$d"; done
  W9=$(cat work/p9/workers 2>/dev/null); W9=${W9:-1}
  # (9 December 2026) the units given to helper sessions (validation/c3gen/p9_units_<letter>.txt) are not computed here
  # (run9s.sh skips the units in work/p9/skip.txt)
  cat validation/c3gen/p9_units_[A-Z].txt > work/p9/skip.txt 2>/dev/null
  # (from 9 December 2026, 08:40 UTC) one runner with one worker per scheduler autogroup (setsid), W9 of them: in the
  # autogroup of this script a worker got about a third of a core; its GAP process ("nice -n 10") is the only busy
  # process of its own autogroup, so its nice value no longer matters
  k=1
  while [ "$k" -le "$W9" ]; do
    nohup setsid sh -c 'echo 0 > /proc/self/autogroup 2>/dev/null; exec sh validation/c3gen/run9s.sh 1' > /dev/null 2>&1 < /dev/null &
    sleep 3; k=$((k + 1))
  done
  echo "restarted the p9 units with $W9 worker(s) (validation/c3gen/run9s.sh)"
fi
if [ -f work/p9/active ] && ! pgrep -f 'helper_follow.sh p9$' > /dev/null; then
  MEM1B2=3g MEM2=3g nohup sh scripts/helper_follow.sh p9 >> logs/helper_follow_p9.log 2>&1 < /dev/null &
  echo "restarted the p9 follow loop (scripts/helper_follow.sh p9)"
fi
# the check of |Aut(S)|_{3'} for q469/q453/q440 (validation/r4c3_big/run_aut39.sh; resumable), until its log says that
# all workers finished; the locks of the interrupted units are removed first
if [ -f validation/r4c3_big/run_aut39.sh ] && ! grep -q "all workers finished" validation/r4c3_big/aut/log.txt 2>/dev/null \
   && ! pgrep -f 'run_aut3[9].sh' > /dev/null; then
  rm -rf validation/r4c3_big/aut/locks
  nohup nice -n 10 sh validation/r4c3_big/run_aut39.sh 2 > /dev/null 2>&1 < /dev/null &
  echo "restarted the Aut(S) check of q469/q453/q440 (validation/r4c3_big/run_aut39.sh)"
fi
# the c3p3 lanes (validation/c3p3/run3lane.sh: two on parents3_all.txt, K = 8, and one on parents3_r4c3_C.txt, K = 16;
# 9 December 2026), while their lists have parents that are neither done nor FAILed; the locks of parents without
# "COUNT OK" and without a FAIL line in run3allx.log are removed first (a lane keeps the lock of a parent it was working on)
if [ -f validation/c3p3/run3lane.sh ] && ! pgrep -f 'c3p3/run3lan[e].sh' > /dev/null && [ ! -e validation/c3p3/run3all.stop ]; then
  for d in validation/c3p3/lock3x_6561_*; do
    [ -d "$d" ] || continue; p=${d##*_}
    grep -q "^COUNT OK" "validation/c3p3/enum3x_6561_$p.log" 2>/dev/null && continue
    grep -q "^$p FAIL" validation/c3p3/run3allx.log 2>/dev/null && continue
    rmdir "$d"
  done
  echo "# restarted by scripts/restart.sh $(date -u +%H:%M)" >> validation/c3p3/run3allx.log
  for L in parents3_all.txt:8 parents3_all.txt:8 parents3_r4c3_C.txt:16; do
    f=${L%%:*}; k=${L##*:}
    [ -f "validation/c3p3/$f" ] || continue
    # (from 9 December 2026, 08:45 UTC) each lane in a scheduler autogroup of its own (setsid): in the autogroup of this
    # script the three lanes got about 14% of a core each
    nohup setsid sh -c 'echo 0 > /proc/self/autogroup 2>/dev/null; exec sh validation/c3p3/run3lane.sh "$1" x 3g "$2"' sh \
        "validation/c3p3/$f" "$k" > /dev/null 2>&1 < /dev/null &
    sleep 3
  done
  echo "restarted the c3p3 lanes (validation/c3p3/run3lane.sh)"
fi
# the family p3 (the residual of the c3p3 lanes): Stage 1a (validation/c3p3/follow3s.sh, until follow3s.stop exists or it
# has finished) and Stage 1b/2 (scripts/helper_follow.sh p3), while work/p3/active exists; the locks of units without a
# result are removed first
if [ -f work/p3/active ] && ! pgrep -f 'c3p3/follow3[s].sh' > /dev/null && [ ! -e validation/c3p3/follow3s.stop ]; then
  for d in work/p3/locks/u*; do [ -d "$d" ] || continue; i=${d##*/u}; [ -f "data/stage1a/p3/u$i.txt.gz" ] || rmdir "$d"; done
  nohup nice -n -10 sh validation/c3p3/follow3s.sh 1 > /dev/null 2>&1 < /dev/null &   # (nice -10: see run9s.sh above)
  echo "restarted Stage 1a of p3 (validation/c3p3/follow3s.sh)"
fi
if [ -f work/p3/active ] && ! pgrep -f 'helper_follow.sh p3$' > /dev/null; then
  nohup sh scripts/helper_follow.sh p3 >> logs/helper_follow_p3.log 2>&1 < /dev/null &
  echo "restarted the p3 follow loop (scripts/helper_follow.sh p3)"
fi
# the c3gen run9all lanes (parents9_big.txt and parents9_order.txt; 8 December 2026), while work/run9all_active exists;
# the locks of parents without "COUNT OK" and without a FAIL line in run9allx.log are removed first
if [ -f work/run9all_active ] && ! pgrep -f 'c3gen/run9al[l].sh' > /dev/null; then
  for d in validation/c3gen/lock9x_*; do
    [ -d "$d" ] || continue; p=${d##*_}
    grep -q "^COUNT OK" "validation/c3gen/enum9x_2187_$p.log" 2>/dev/null && continue
    grep -q "^$p FAIL" validation/c3gen/run9allx.log 2>/dev/null && continue
    pgrep -f "rerun9g.sh" > /dev/null && continue
    rmdir "$d"
  done
  echo "# restarted by scripts/restart.sh $(date -u +%H:%M)" >> validation/c3gen/run9allx.log
  # (from 9 December 2026, 04:00 UTC) two lanes on parents9_here.txt (the parents left for this session; the r5c3
  # parents of parents9_A.txt are offered to helper A), each in a scheduler autogroup of its own: in the autogroup of
  # this script their GAP and enum9 processes (nice 10) got about 2% of a core each
  # (from 9 December 2026, 05:00 UTC) first the r3c3 parents 2187#399-408 (parents9_r3c3.txt), whose Stage 1a units
  # 309-321 are skipped (data/stage1a/r3c3_skip.txt)
  # (from 9 December 2026, 05:25 UTC) then the 15 r5c3 parents of parents9_r5c3.txt (the list parents9_A.txt, no longer
  # offered to helper A, which takes the 9131 chunks and p9 units instead)
  for k in 1 2; do
    nohup setsid sh -c 'echo 0 > /proc/self/autogroup 2>/dev/null; sh validation/c3gen/run9all.sh validation/c3gen/parents9_r3c3.txt x; sh validation/c3gen/run9all.sh validation/c3gen/parents9_r5c3.txt x; exec sh validation/c3gen/run9all.sh validation/c3gen/parents9_here.txt x' \
        > /dev/null 2>&1 < /dev/null &
    sleep 2
  done
  echo "restarted the run9all lanes (validation/c3gen/run9all.sh)"
fi
# the temporary directories of finished GAP processes (scripts/tmpclean.sh)
if ! pgrep -f 'scripts/tmpclean.sh' > /dev/null; then
  nohup sh scripts/tmpclean.sh > /dev/null 2>&1 &
  echo "restarted the cleaner of GAP's temporary directories (scripts/tmpclean.sh)"
fi
# the OOM killer should choose other processes before the Stage 2 runs of the known groups
sleep 5; sh scripts/oom_protect.sh
for p in $(pgrep -f 'run_stage1a_named.sh|run_pc2fibre_s2.sh'); do echo 1000 > /proc/$p/oom_score_adj 2>/dev/null; done
