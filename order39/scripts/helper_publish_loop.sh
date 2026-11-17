#!/bin/sh
# Publishing loop of a helper machine (scripts/run_units_helper.sh): every INTERVAL seconds
# (default 1800) the finished units of the family (data/stage1a/<family>/u<j>.txt.gz and
# u<j>_codes.txt, git-ignored as live outputs) and a copy of the helper log
# (logs/helper/units_<family>_helper.log) are committed to the current branch, which must be a
# helper branch (claude/order39-helper-*, never the campaign branch claude/order39-remaining),
# and pushed.  After the runner has finished, one last publication is made and the loop ends.
#   usage: sh scripts/helper_publish_loop.sh rank pclass [INTERVAL]
DIR=$(cd "$(dirname "$0")/.." && pwd)
R=$1; C=$2; INT=${3:-1800}; FAM="r${R}c${C}"
cd "$DIR/.."
BR=$(git rev-parse --abbrev-ref HEAD)
case "$BR" in claude/order39-helper-*) ;; *) echo "not on a helper branch: $BR"; exit 1;; esac
publish() {
  for f in order39/data/stage1a/$FAM/u*.txt.gz order39/data/stage1a/$FAM/u*_codes.txt; do
    [ -f "$f" ] && git add -f "$f"
  done
  mkdir -p order39/logs/helper
  if [ -f "order39/logs/units_${FAM}_helper.log" ]; then
    cp "order39/logs/units_${FAM}_helper.log" order39/logs/helper/ && git add -f "order39/logs/helper/units_${FAM}_helper.log"
  fi
  if ! git diff --cached --quiet; then
    n=$(ls order39/data/stage1a/$FAM/u*.txt.gz 2>/dev/null | wc -l)
    git commit -q -F - <<MSG
order39: $FAM Stage 1a units from a helper machine ($n of $(wc -l < order39/work/$FAM/units.txt) units)

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01N9s5quJ2S9gBfXCbPsnXzB
MSG
  fi
  for i in 1 2 3 4; do
    git -c push.negotiate=true push -q -u origin "$BR" 2>&1 | grep -v "^remote:" | tail -2
    [ "$(git ls-remote origin "refs/heads/$BR" | cut -f1)" = "$(git rev-parse HEAD)" ] && return 0
    sleep $((5 * 2 ** i))
  done
  return 1
}
while :; do
  if publish; then echo "pushed $(git rev-parse --short HEAD) $(date -u)"; else echo "push failed $(date -u)"; fi
  if ! pgrep -f "run_units_helper.sh $R $C" > /dev/null; then
    publish && echo "runner finished; last publication $(git rev-parse --short HEAD) $(date -u)"
    break
  fi
  sleep "$INT"
done
