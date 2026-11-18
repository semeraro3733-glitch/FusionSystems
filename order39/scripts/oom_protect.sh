#!/bin/sh
# Make the memory-cgroup OOM killer choose any other campaign process before the Stage 2 runs of
# the known groups (the positive controls known.5, known.6 need about 6 GB and were killed twice on
# 18 November 2026 when other processes grew): oom_score_adj = 1000 for the GAP processes and the
# runner scripts of the campaign (children inherit it), except the runs of the family "known" and
# the scripts which start them.  Lowering the value below 0 is not permitted in this container.
#   usage: sh scripts/oom_protect.sh      (after starting new runners; called by restart.sh)
n=0
for p in $(pgrep -f "gap -q|run_units.sh|run_fibre.sh|run_fibre2.sh|run_pc2fibre.sh|follow_pc2fibre.sh|run_stage2_par.sh|run_stage1b_par.sh|run_stage1a_wd.sh|run_family.sh|campaign3.sh|follow3.sh|rerun_incomplete.sh"); do
  args=$(tr '\0' ' ' < /proc/$p/cmdline 2>/dev/null)
  case "$args" in *'"known"'*|*run_known_chain*|*FS39_DEFERRED*|*run_deferred*) continue;; esac
  echo 1000 > /proc/$p/oom_score_adj 2>/dev/null && n=$((n + 1))
done
echo "oom_score_adj 1000 on $n processes"
