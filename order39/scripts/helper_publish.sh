#!/bin/sh
# Second machine (helper) for the r3c4 family, see scripts/run_units_helper.sh: commit the finished
# units (data/stage1a/<family>/u<j>.txt.gz and u<j>_codes.txt, git-ignored as live outputs, so
# they are added with -f) and a copy of the helper log (logs/snapshot_helper/), and push the
# helper branch.  Only finished units are committed; the partial outputs stay in work/.
# Before the push the default branch is merged into the helper branch, so that a pull request of
# the helper branch merges without conflicts (as scripts/publish.sh of the first machine does).
# The session named in the commit messages is HELPER_SESSION_URL, or else the contents of
# work/session_url (git-ignored, one line).
#   usage: sh scripts/helper_publish.sh [family]        (default r3c4)
DIR=$(cd "$(dirname "$0")/.." && pwd)
FAM=${1:-r3c4}
BR=claude/order39-helper-$FAM
DEF=${DEF:-claude/magma-fusion-systems-fast-5tza3s}
SESSION_URL=${HELPER_SESSION_URL:-$(cat "$DIR/work/session_url" 2>/dev/null)}
SESSION_URL=${SESSION_URL:-https://claude.ai/code/session_01N9s5qrwcYbhgLcHVYkaDxs}
cd "$DIR/.."
[ "$(git rev-parse --abbrev-ref HEAD)" = "$BR" ] || { echo "not on $BR"; exit 1; }
for f in order39/data/stage1a/$FAM/u*.txt.gz order39/data/stage1a/$FAM/u*_codes.txt; do
  [ -f "$f" ] && git add -f "$f"
done
mkdir -p order39/logs/snapshot_helper
[ -f "order39/logs/units_${FAM}_helper.log" ] && cp "order39/logs/units_${FAM}_helper.log" order39/logs/snapshot_helper/
# Stage 1b and Stage 2 of scripts/helper_follow.sh: the Stage 1b lines as data/stage1b/<family>_helper.txt,
# the Stage 2 results (result, log, checkpoint, systems) under their usual names, the unfinished ones
[ -s "order39/data/stage1b/$FAM.txt" ] && cp "order39/data/stage1b/$FAM.txt" "order39/data/stage1b/${FAM}_helper.txt" && git add -f "order39/data/stage1b/${FAM}_helper.txt"
for r in order39/logs/stage2_$FAM.*_result.log; do
  [ -s "$r" ] || continue
  base=${r%_result.log}
  git add -f "$r"
  [ -f "$base.log" ] && git add -f "$base.log"
  [ -f "${base}_ckpt.txt" ] && git add -f "${base}_ckpt.txt"
done
for f in order39/data/systems/$FAM.*.g; do [ -f "$f" ] && git add -f "$f"; done
grep -q "^$FAM\." order39/logs/stage2_unfinished.txt 2>/dev/null && grep "^$FAM\." order39/logs/stage2_unfinished.txt > "order39/logs/snapshot_helper/stage2_unfinished_${FAM}_helper.txt"
# the log of scripts/helper_follow.sh under a name of its own for each family (the snapshots of
# all helpers end up in the same directory of the default branch)
[ -s order39/logs/helper_follow.log ] && cp order39/logs/helper_follow.log "order39/logs/snapshot_helper/helper_follow_$FAM.log"
git add -f order39/logs/snapshot_helper order39/scripts/run_units_helper.sh order39/scripts/helper_*.sh \
    "order39/data/stage1a/${FAM}_units.txt" 2>/dev/null
if git diff --cached --quiet; then echo "nothing to commit"; else
  ND=$(ls order39/data/stage1a/$FAM/u*.txt.gz 2>/dev/null | wc -l)
  git commit -q -m "order39 helper: $ND finished units of $FAM (Stage 1a, descending from the last unit)

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
Claude-Session: $SESSION_URL"
fi
# Keep the helper branch mergeable on GitHub: merge the default branch, which receives the pull
# requests of the work branch and of the helper branches, before every push.  The first machine
# imports this helper's files (scripts/import_helpers.sh) and commits copies of an older state of
# the growing ones (the Stage 1b lines, the log snapshots); a conflict in these is resolved with
# the version here.  On a conflict in any other file, or if the merge would overwrite a file of
# the working tree that is not tracked (the live files of the running processes), nothing is
# merged or pushed, and a line with CONFLICT is written (scripts/helper_watch.sh reports it).
if git fetch -q --depth=200 origin "$DEF"; then
  if ! git merge-base --is-ancestor FETCH_HEAD HEAD; then
    out=$(git merge-tree --write-tree --name-only --no-messages HEAD FETCH_HEAD); rc=$?
    tree=$(echo "$out" | head -n 1); conf=$(echo "$out" | tail -n +2 | grep -v '^$')
    other=$(echo "$conf" | grep -Ev "^order39/(data/stage1b/${FAM}_helper\.txt|logs/snapshot_helper/[^/]*$FAM[^/]*)\$")
    clash=$(git diff --name-only --diff-filter=A HEAD "$tree" 2>/dev/null | while read -r f; do [ -e "$f" ] && echo "$f"; done)
    if [ "$rc" -gt 1 ] || [ -z "$tree" ]; then
      echo "CONFLICT: the merge of $DEF into $BR failed: nothing pushed $(date -u)"; exit 1
    elif [ -n "$other" ]; then
      echo "CONFLICT between $BR and $DEF in" $other": nothing pushed, to be resolved by hand $(date -u)"; exit 1
    elif [ -n "$clash" ]; then
      echo "CONFLICT: the merge of $DEF would overwrite the untracked files" $clash": nothing pushed $(date -u)"; exit 1
    fi
    git merge -q --no-ff --no-commit FETCH_HEAD > /dev/null 2>&1
    for f in $conf; do git checkout -q --ours -- "$f" && git add -f -- "$f"; done
    if git commit -q -m "Merge the default branch $DEF into $BR (keeps the branch mergeable)

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
Claude-Session: $SESSION_URL"; then
      echo "merged $DEF into $BR $(date -u)"
    else
      git merge --abort 2> /dev/null
      echo "CONFLICT: the merge commit of $DEF into $BR failed: nothing pushed $(date -u)"; exit 1
    fi
  fi
else
  echo "fetch of $DEF failed, pushed without merging it $(date -u)"
fi
for i in 1 2 3 4; do
  git -c push.negotiate=true push -q -u origin "$BR" 2>&1 | grep -v "^remote:\|negotiat"
  git ls-remote origin "refs/heads/$BR" | grep -q "$(git rev-parse HEAD)" && { echo "pushed $BR at $(git rev-parse --short HEAD) $(date -u)"; exit 0; }
  sleep $((4 * i))
done
echo "push of $BR failed $(date -u)"; exit 1
