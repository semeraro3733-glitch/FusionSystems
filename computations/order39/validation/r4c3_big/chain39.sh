#!/bin/sh
# Stage 1a of the reduced units of q469, q440 and q453 (run39.sh, units<PID>p), one family after the other with W
# workers (default 2), and the follow loops of the three families (Stage 1b/2, scripts/helper_follow.sh q<PID>, one
# each); 8 December 2026.  Resumable: the locks of units without a result are removed first (run39.sh keeps the lock of
# a unit whose GAP process stopped).  scripts/restart.sh starts it again while work/q4xx_active exists.
#   usage: sh validation/r4c3_big/chain39.sh [W]
DIR=$(cd "$(dirname "$0")/../.." && pwd); W=${1:-2}
cd "$DIR" || exit 1
mkdir -p logs
for P in 469 440 453; do
  for d in work/q$P/locks/u*; do [ -d "$d" ] || continue; i=${d##*/u}; [ -f "data/stage1a/q$P/u$i.txt.gz" ] || rmdir "$d"; done
  if ! pgrep -f "helper_follow.sh q$P\$" > /dev/null; then
    nohup sh scripts/helper_follow.sh "q$P" >> "logs/helper_follow_q$P.log" 2>&1 < /dev/null &
  fi
done
for P in 469 440 453; do sh validation/r4c3_big/run39.sh "$P" "$W"; done
echo "q469/q440/q453: Stage 1a chain finished $(date -u)" >> logs/campaign3.log
