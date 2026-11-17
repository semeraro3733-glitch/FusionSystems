#!/bin/sh
# Second machine (helper) for the r3c4 family, see scripts/run_units_helper.sh: commit the finished
# units (data/stage1a/<family>/u<j>.txt.gz and u<j>_codes.txt, git-ignored as live outputs, so
# they are added with -f) and a copy of the helper log (logs/snapshot_helper/), and push the
# helper branch.  Only finished units are committed; the partial outputs stay in work/.
# With NOPUSH=1 the commit is made but not pushed (a session without push access).
#   usage: sh scripts/helper_publish.sh [family]        (default r3c4)
DIR=$(cd "$(dirname "$0")/.." && pwd)
FAM=${1:-r3c4}
BR=claude/order39-helper-$FAM
cd "$DIR/.."
[ "$(git rev-parse --abbrev-ref HEAD)" = "$BR" ] || { echo "not on $BR"; exit 1; }
for f in order39/data/stage1a/$FAM/u*.txt.gz order39/data/stage1a/$FAM/u*_codes.txt; do
  [ -f "$f" ] && git add -f "$f"
done
mkdir -p order39/logs/snapshot_helper
[ -f "order39/logs/units_${FAM}_helper.log" ] && cp "order39/logs/units_${FAM}_helper.log" order39/logs/snapshot_helper/
# Stage 1b and Stage 2 of scripts/helper_follow.sh: the Stage 1b lines as data/stage1b/<family>_helper.txt,
# the Stage 2 results (result, log, checkpoint, systems) under their usual names, the unfinished ones
[ -s "order39/data/stage1b/$FAM.txt" ] && cp "order39/data/stage1b/$FAM.txt" "order39/data/stage1b/${FAM}_helper.txt" && git add "order39/data/stage1b/${FAM}_helper.txt"
for r in order39/logs/stage2_$FAM.*_result.log; do
  [ -s "$r" ] || continue
  base=${r%_result.log}
  git add -f "$r"
  [ -f "$base.log" ] && git add -f "$base.log"
  [ -f "${base}_ckpt.txt" ] && git add -f "${base}_ckpt.txt"
done
for f in order39/data/systems/$FAM.*.g; do [ -f "$f" ] && git add -f "$f"; done
grep -q "^$FAM\." order39/logs/stage2_unfinished.txt 2>/dev/null && grep "^$FAM\." order39/logs/stage2_unfinished.txt > "order39/logs/snapshot_helper/stage2_unfinished_${FAM}_helper.txt"
[ -s order39/logs/helper_follow.log ] && cp order39/logs/helper_follow.log order39/logs/snapshot_helper/
git add -f order39/logs/snapshot_helper order39/scripts/run_units_helper.sh order39/scripts/helper_*.sh \
    "order39/data/stage1a/${FAM}_units.txt" 2>/dev/null
if git diff --cached --quiet; then echo "nothing to commit"; else
  ND=$(ls order39/data/stage1a/$FAM/u*.txt.gz 2>/dev/null | wc -l)
  git commit -q -m "order39 helper: $ND finished units of $FAM (Stage 1a, descending from the last unit)

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01N9s5qvroS72sAq1QQBjeER"
fi
if [ "${NOPUSH:-0}" = 1 ]; then echo "committed $BR at $(git rev-parse --short HEAD), not pushed (NOPUSH=1) $(date -u)"; exit 0; fi
for i in 1 2 3 4; do
  git -c push.negotiate=true push -q -u origin "$BR" 2>&1 | grep -v "^remote:\|negotiat"
  git ls-remote origin "refs/heads/$BR" | grep -q "$(git rev-parse HEAD)" && { echo "pushed $BR at $(git rev-parse --short HEAD) $(date -u)"; exit 0; }
  sleep $((4 * i))
done
echo "push of $BR failed $(date -u)"; exit 1
