#!/bin/sh
# Publish the work of the session that maintains this repository: commit, merge the default branch into the work branch (so that the
# pull request merges without conflicts), push, open a pull request and merge it at once through the GitHub REST API.
#   usage:  sh computations/publish.sh "message"
#   BRANCH=name     the work branch (default: the current branch; the default branch is refused)
#   PATHS="a b"     what is committed (default: everything that is not ignored)
#   NOMERGE=1       push only
# Nothing is pushed if a file is larger than 20 MB or if the merge has a conflict.
cd "$(dirname "$0")/.." || exit 1
MSG=${1:?"a message is needed"}
DEF=claude/magma-fusion-systems-fast-5tza3s
CUR=$(git branch --show-current); BR=${BRANCH:-$CUR}
[ "$CUR" = "$BR" ] && [ "$BR" != "$DEF" ] && [ -n "$BR" ] || { echo "the current branch is '$CUR', not a work branch '$BR': nothing done"; exit 1; }
TRAILER="Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01N9s5qv14VYYxxEfano5Ev5"
if [ -n "$PATHS" ]; then for p in $PATHS; do git add -A -- "$p"; done; else git add -A; fi
big=$(git diff --cached --name-only --diff-filter=AM -z | xargs -0 -r -n 200 sh -c 'find "$@" -maxdepth 0 -size +20M' sh)
[ -z "$big" ] || { echo "larger than 20 MB, nothing committed: $big"; exit 1; }
if git diff --cached --quiet; then echo "nothing to commit"; else git commit -q -m "$MSG

$TRAILER" || exit 1; fi
git fetch -q origin "$DEF" || { echo "fetch failed: nothing pushed"; exit 1; }
for k in 1 2 3; do git merge-base HEAD FETCH_HEAD > /dev/null 2>&1 && break; git fetch -q --deepen=300 origin "$DEF"; git fetch -q origin "$DEF"; done
if git merge-base --is-ancestor HEAD FETCH_HEAD; then git merge -q --ff-only FETCH_HEAD
elif ! git merge-base --is-ancestor FETCH_HEAD HEAD; then
  if git merge -q --no-ff -m "Merge the default branch $DEF into $BR (keeps the branch mergeable)

$TRAILER" FETCH_HEAD; then echo "merged the default branch into $BR"
  else bad=$(git diff --name-only --diff-filter=U); git merge --abort; echo "CONFLICT with the default branch in: $bad -- nothing pushed"; exit 1; fi
fi
pushed=0
for i in 1 2 3 4; do
  git push -q -u origin "$BR" 2>&1 | grep -v "^remote:"
  git ls-remote origin "refs/heads/$BR" | grep -q "$(git rev-parse HEAD)" && { echo "pushed $BR at $(git rev-parse --short HEAD)"; pushed=1; break; }
  sleep $((2 * i))
done
[ "$pushed" = 1 ] || { echo "PUSH FAILED"; exit 1; }
[ "$NOMERGE" = 1 ] && exit 0
REPO=$(git remote get-url origin | sed -E 's#.*github.com[:/]##; s#\.git$##; s#^.*/git/##')
ahead=$(gh api "repos/$REPO/compare/$DEF...$BR" --jq '.ahead_by' 2>/dev/null)
[ "${ahead:-0}" -gt 0 ] 2>/dev/null || { echo "$DEF already contains $BR: nothing to merge"; exit 0; }
num=$(gh api "repos/$REPO/pulls?state=open&base=$DEF&head=${REPO%%/*}:$BR" --jq '.[0].number // empty' 2>/dev/null)
if [ -z "$num" ]; then
  TITLE=$(printf '%s\n' "$MSG" | head -1 | cut -c1-200)
  num=$(gh api -X POST "repos/$REPO/pulls" -f base="$DEF" -f head="$BR" -f title="$TITLE" -f body="$(printf '%s\n' "$MSG" | tail -n +2)

Merged by the publish step of the main session (computations/publish.sh).

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01N9s5qv14VYYxxEfano5Ev5" --jq '.number' 2>&1) || { echo "opening the pull request failed: $num"; exit 1; }
fi
for i in 1 2 3 4 5 6; do
  if res=$(gh api -X PUT "repos/$REPO/pulls/$num/merge" -f merge_method=merge -f sha="$(git rev-parse HEAD)" -f commit_message="$MSG

$TRAILER" --jq '.sha' 2>&1); then
    echo "merged pull request $num of $BR into $DEF (https://github.com/$REPO/pull/$num) at $(echo "$res" | cut -c1-7)"
    git fetch -q origin "$DEF" && git merge -q --ff-only FETCH_HEAD && git push -q origin "$BR" 2>&1 | grep -v "^remote:"
    echo "$BR fast-forwarded to $(git rev-parse --short HEAD) (level with $DEF)"; exit 0
  fi
  sleep $((5 * i))
done
echo "MERGE FAILED for pull request $num (https://github.com/$REPO/pull/$num): $res"; exit 1
