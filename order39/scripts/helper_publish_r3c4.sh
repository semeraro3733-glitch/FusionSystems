#!/bin/sh
# The r3c4 helper's publishing, its own copy (the shared helper scripts scripts/helper_*.sh and
# scripts/run_units_helper.sh are kept exactly as on the default branch, so that the helper branches
# never conflict with each other; each helper runs copies under its own names, here *_r3c4.sh).
# Publish the finished outputs of this clone on the branch claude/order39-helper-<family> so that
# the branch always merges into the default branch without conflicts (its pull request stays
# mergeable).
#
# The commits are made in a separate full clone (PUBDIR, default <this clone>-publish), never here,
# so a merge never touches the files of the running jobs:
#   1. fetch the helper branch and the default branch (BASE, default: the HEAD branch of origin)
#      and start from the helper branch as it is on origin;
#   2. merge the default branch.  A conflict is resolved with the helper's version for the files
#      that only this helper writes (data/stage1b/<family>_helper.txt, logs/snapshot_helper/
#      *_<family>_helper.*, logs/snapshot_helper/helper_follow_<family>.log,
#      scripts/helper_*_<family>.sh) and with the default branch's version for the scripts, the
#      logs of the other helpers and the Stage 2 logs of the family (the main session's reruns
#      supersede the helper's results).  Any other conflict stops the publication ("unexpected
#      conflict" in the loop log: tell the main session);
#   3. keep the shared helper scripts as on the default branch; copy from this clone what the
#      merged tree lacks: the finished units, the Stage 2 results and systems (not for a group whose
#      result the main session superseded, logs/superseded/), and update the helper's own files (its
#      Stage 1b lines, its logs, its scripts helper_*_<family>.sh); commit;
#   4. check that the default branch is contained in the result and that git merge-tree finds no
#      conflict, then push (a fast-forward of the helper branch).
# The commit messages end with the lines of work/<family>/commit_trailer (not in git, one per
# machine) or, without that file, with the Co-Authored-By and Claude-Session trailers of the last
# commit of the helper branch.
#   usage: sh scripts/helper_publish_r3c4.sh [family]        (default r3c4; DRYRUN=1: everything but the push)
DIR=$(cd "$(dirname "$0")/.." && pwd)
ROOT=$(cd "$DIR/.." && pwd)
FAM=${1:-r3c4}
BR=claude/order39-helper-$FAM
PUB=${PUBDIR:-$ROOT-publish}
URL=$(git -C "$ROOT" remote get-url origin)
TRAILER=$(cat "$DIR/work/$FAM/commit_trailer" 2> /dev/null)
case "$(cd "$ROOT" && pwd -P)" in "$(cd "$PUB" 2>/dev/null && pwd -P)") echo "PUBDIR is this clone: stop"; exit 1;; esac
exec 9> "$ROOT/.git/helper_publish_$FAM.lock"
flock -n 9 || { echo "another helper_publish is running $(date -u)"; exit 0; }
BASE=${BASE:-$(git ls-remote --symref "$URL" HEAD 2>/dev/null | sed -n 's|^ref: refs/heads/\(.*\)[[:space:]]HEAD$|\1|p')}
[ -n "$BASE" ] || { echo "default branch of origin unknown: not published $(date -u)"; exit 1; }
if [ ! -d "$PUB/.git" ]; then
  git clone -q --no-checkout "$URL" "$PUB" || { echo "clone into $PUB failed: not published $(date -u)"; exit 1; }
fi
cd "$PUB" || exit 1
[ "$(git rev-parse --show-toplevel)" = "$(pwd -P)" ] || { echo "$PUB is not the top of a clone: stop"; exit 1; }
[ "$(git rev-parse --is-shallow-repository)" = true ] && git fetch -q --unshallow origin
ok=0
for i in 1 2 3 4; do
  git fetch -q origin "+refs/heads/$BR:refs/remotes/origin/$BR" "+refs/heads/$BASE:refs/remotes/origin/$BASE" && { ok=1; break; }
  sleep $((4 * i))
done
[ "$ok" = 1 ] || { echo "fetch failed: not published $(date -u)"; exit 1; }
git merge --abort > /dev/null 2>&1
git checkout -q -f --detach "origin/$BR" && git reset -q --hard && git clean -q -fdx \
  || { echo "checkout of origin/$BR failed: not published $(date -u)"; exit 1; }
[ -n "$TRAILER" ] || TRAILER=$(git log -1 --format='%(trailers:key=Co-Authored-By,key=Claude-Session)' "origin/$BR" | sed '/^$/d')

# 2. merge the default branch
own() {
  case "$1" in
    "order39/data/stage1b/${FAM}_helper.txt"|order39/logs/snapshot_helper/*_"${FAM}"_helper.*|"order39/logs/snapshot_helper/helper_follow_${FAM}.log"|order39/scripts/helper_*_"${FAM}".sh) return 0 ;;
  esac
  return 1
}
theirs() {
  case "$1" in
    order39/scripts/*|order39/logs/snapshot_helper/*|order39/logs/stage2_"${FAM}".*|order39/logs/superseded/*) return 0 ;;
  esac
  return 1
}
if ! git merge-base --is-ancestor "origin/$BASE" HEAD; then
  MSG="order39 helper: merge $BASE into $BR

$TRAILER"
  if ! git merge -q --no-ff --no-edit -m "$MSG" "origin/$BASE" > /dev/null 2>&1; then
    U=$(git diff --name-only --diff-filter=U)
    [ -n "$U" ] || { git merge --abort; echo "merge of $BASE failed: not published $(date -u)"; exit 1; }
    X=$(echo "$U" | while IFS= read -r p; do own "$p" || theirs "$p" || echo "$p"; done)
    if [ -n "$X" ]; then
      git merge --abort
      echo "unexpected conflict with $BASE in $(echo $X): not published, tell the main session $(date -u)"; exit 1
    fi
    echo "$U" | while IFS= read -r p; do
      if own "$p"; then side=ours; from=$BR; else side=theirs; from=$BASE; fi
      if git checkout -q "--$side" -- "$p" 2> /dev/null; then git add -f -- "$p"; else git rm -q -- "$p"; fi
      echo "  conflict in $p: took the version of $from"
    done
    [ -z "$(git diff --name-only --diff-filter=U)" ] || { git merge --abort; echo "conflicts left: not published $(date -u)"; exit 1; }
    git commit -q -m "$MSG" || { git merge --abort; echo "merge commit failed: not published $(date -u)"; exit 1; }
  fi
  echo "merged $BASE at $(git rev-parse --short "origin/$BASE") $(date -u)"
fi

# 3. the shared helper scripts as on the default branch, then the outputs of this clone
for p in $( { git ls-tree --name-only HEAD order39/scripts/; git ls-tree --name-only "origin/$BASE" order39/scripts/; } \
            | grep -E '^order39/scripts/(run_units_helper|helper_[a-z]+)\.sh$' | sort -u ); do
  h=$(git rev-parse -q --verify "HEAD:$p"); b=$(git rev-parse -q --verify "origin/$BASE:$p")
  [ "$h" = "$b" ] && continue
  if [ -n "$b" ]; then git checkout -q "origin/$BASE" -- "$p"; else git rm -q -- "$p"; fi
  echo "  $p kept as on $BASE"
done
put() {   # put <file in this clone> <path in the publishing clone>: copy and stage unless equal
  [ -f "$1" ] || return 0
  cmp -s "$1" "$2" && return 0
  mkdir -p "$(dirname "$2")" && cp "$1" "$2" && git add -f -- "$2"
}
new() { [ -e "$2" ] || put "$1" "$2"; }   # only if the merged tree lacks it
for f in "$DIR/data/stage1a/$FAM"/u*.txt.gz "$DIR/data/stage1a/$FAM"/u*_codes.txt; do
  new "$f" "order39/data/stage1a/$FAM/${f##*/}"
done
new "$DIR/data/stage1a/${FAM}_units.txt" "order39/data/stage1a/${FAM}_units.txt"
TMP=$(mktemp)
if [ -s "$DIR/data/stage1b/$FAM.txt" ]; then   # complete lines only
  head -n "$(wc -l < "$DIR/data/stage1b/$FAM.txt")" "$DIR/data/stage1b/$FAM.txt" > "$TMP"
  put "$TMP" "order39/data/stage1b/${FAM}_helper.txt"
fi
for r in "$DIR/logs/stage2_$FAM".*_result.log; do
  [ -s "$r" ] || continue
  b=$(basename "$r" _result.log)
  [ -e "order39/logs/${b}_result.log" ] || [ -e "order39/logs/superseded/${b}_result.log" ] && continue
  for x in _result.log .log _ckpt.txt; do put "$DIR/logs/$b$x" "order39/logs/$b$x"; done
done
for f in "$DIR/data/systems/$FAM".*.g; do new "$f" "order39/data/systems/${f##*/}"; done
put "$DIR/logs/units_${FAM}_helper.log" "order39/logs/snapshot_helper/units_${FAM}_helper.log"
put "$DIR/logs/helper_follow.log" "order39/logs/snapshot_helper/helper_follow_${FAM}.log"
if grep -q "^$FAM\." "$DIR/logs/stage2_unfinished.txt" 2> /dev/null; then
  grep "^$FAM\." "$DIR/logs/stage2_unfinished.txt" > "$TMP"
  put "$TMP" "order39/logs/snapshot_helper/stage2_unfinished_${FAM}_helper.txt"
fi
rm -f "$TMP"
for s in "$DIR"/scripts/helper_*_"$FAM".sh; do put "$s" "order39/scripts/${s##*/}"; done
if ! git diff --cached --quiet; then
  ND=$(ls "$DIR/data/stage1a/$FAM"/u*.txt.gz 2> /dev/null | wc -l)
  git commit -q -m "order39 helper: $ND finished units of $FAM (Stage 1a, descending from the last unit)

$TRAILER" || { echo "commit failed: not published $(date -u)"; exit 1; }
fi

# 4. check and push
git merge-base --is-ancestor "origin/$BASE" HEAD || { echo "$BASE is not contained in the result: not published $(date -u)"; exit 1; }
git merge-tree --write-tree "origin/$BASE" HEAD > /dev/null 2>&1 || { echo "git merge-tree finds conflicts with $BASE: not published $(date -u)"; exit 1; }
[ "$(git rev-parse HEAD)" = "$(git rev-parse "origin/$BR")" ] && { echo "nothing new to publish $(date -u)"; exit 0; }
[ "${DRYRUN:-0}" = 1 ] && { echo "DRYRUN: $BR would be pushed at $(git rev-parse --short HEAD) $(date -u)"; exit 0; }
for i in 1 2 3 4; do
  git -c push.negotiate=true push -q origin "HEAD:refs/heads/$BR" 2>&1 | grep -v "^remote:\|negotiat"
  git ls-remote origin "refs/heads/$BR" | grep -q "$(git rev-parse HEAD)" && { echo "pushed $BR at $(git rev-parse --short HEAD), mergeable into $BASE $(date -u)"; exit 0; }
  sleep $((4 * i))
done
echo "push of $BR failed $(date -u)"; exit 1
