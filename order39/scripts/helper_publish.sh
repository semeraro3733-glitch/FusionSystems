#!/bin/sh
# Helper machine (scripts/run_units_helper.sh): publish the finished results of the family on the
# helper branch claude/order39-helper-<family>, so that they survive a loss of this machine, and
# keep that branch mergeable into the default branch (which receives its pull requests).
#
# The commits are made in a second worktree of this clone, PUB (default: the directory
# fusionsystems-publish-<family> next to this clone), which holds the helper branch; the working
# tree in which the computation runs is left on a detached HEAD and is not changed here (its
# outputs are only read).  So a merge of the default branch can bring any file of the campaign
# into the helper branch without touching a live output (data/stage1b/<family>.txt, for
# instance, is a committed file of the campaign and a live output of scripts/helper_follow.sh).
# At each call:
#   * copied into PUB: the finished units (data/stage1a/<family>/u<j>.txt.gz with u<j>_codes.txt),
#     the finished Stage 2 groups of scripts/helper_follow.sh (result, log, checkpoint) and the
#     systems found, each only once (they are listed in work/<family>/published.txt, so that a
#     file which the default branch has replaced or moved is not brought back); each time: the
#     Stage 1b lines of the helper (data/stage1b/<family>_helper.txt), the helper logs
#     (logs/snapshot_helper/, all with the family in their names), the unit list and the helper
#     scripts;
#   * these are committed and the default branch is merged; a conflict in a file which this
#     helper keeps writing (its Stage 1b lines, its logs, the helper scripts) is resolved with
#     the version of the helper branch, any other one with the version of the default branch (a
#     unit or a Stage 2 group redone on the first machine, say); if a conflict remains, the merge
#     is undone and the branch is pushed without it (the results are safe; the merge is then left
#     to be done by hand);
#   * the helper branch is pushed.
# The Claude-Session line of the commits is git config helper.session if it is set.
#   usage: sh scripts/helper_publish.sh [family]        (default r3c4)
DIR=$(cd "$(dirname "$0")/.." && pwd)
FAM=${1:-r3c4}
BR=claude/order39-helper-$FAM; DEF=claude/magma-fusion-systems-fast-5tza3s
ROOT=$(cd "$DIR/.." && pwd)
PUB=${PUB:-$(dirname "$ROOT")/fusionsystems-publish-$FAM}
PL="$DIR/work/$FAM/published.txt"
cd "$ROOT" || exit 1
SESSION=$(git config --get helper.session || echo https://claude.ai/code/session_01N9s5qrwcYbhgLcHVYkaDxs)
TRAILER="Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
Claude-Session: $SESSION"
# a complete history: a shallow clone cannot merge the default branch
[ "$(git rev-parse --is-shallow-repository)" = true ] && git fetch -q --unshallow origin
# the publish worktree on the helper branch (made once; this working tree is detached for it)
if [ ! -e "$PUB/.git" ]; then
  git worktree prune
  [ "$(git rev-parse --abbrev-ref HEAD)" = "$BR" ] && git switch -q --detach
  if ! git rev-parse -q --verify "refs/heads/$BR" > /dev/null; then
    git fetch -q origin "$BR" && git branch -q "$BR" FETCH_HEAD || { echo "no branch $BR $(date -u)"; exit 1; }
  fi
  git worktree add -q "$PUB" "$BR" || { echo "publish worktree $PUB not made $(date -u)"; exit 1; }
  echo "made the publish worktree $PUB on $BR"
fi
# one call at a time (the loop and a call by hand)
mkdir -p "$DIR/work/$FAM"
if command -v flock > /dev/null; then exec 9> "$DIR/work/$FAM/publish.lock"; flock -n 9 || { echo "another helper_publish.sh is running"; exit 0; }; fi
cd "$PUB" || exit 1
[ "$(git rev-parse --abbrev-ref HEAD)" = "$BR" ] || { echo "$PUB is not on $BR $(date -u)"; exit 1; }
# leftovers of an interrupted call (nothing in PUB is a live file)
git rev-parse -q --verify MERGE_HEAD > /dev/null && git merge --abort
git reset -q --hard HEAD
# commits of the helper branch which are on GitHub but not here (none in normal use)
if git fetch -q origin "$BR" 2>/dev/null && ! git merge-base --is-ancestor FETCH_HEAD HEAD; then
  git merge -q --ff-only FETCH_HEAD || echo "WARNING: $BR on GitHub has commits which are not in $PUB"
fi
L="$DIR"; P="$PUB/order39"
mkdir -p "$(dirname "$PL")"
[ -f "$PL" ] || git ls-tree -r --name-only HEAD order39 | sed -n "s|^order39/||p" \
    | grep -E "^(data/stage1a/$FAM/u|logs/stage2_$FAM\.|data/systems/$FAM\.)" > "$PL"
NEW=$(mktemp)
once() {        # $1: a path below order39, copied and added once (not over a file of the branch)
  grep -qxF "$1" "$PL" && return 0
  if ! git cat-file -e "HEAD:order39/$1" 2> /dev/null; then
    mkdir -p "$(dirname "$P/$1")" && cp "$L/$1" "$P/$1" && git add -f "order39/$1" || return 1
  fi
  echo "$1" >> "$NEW"
}
always() {      # $1: a file, copied and added to $2 (a path below order39) each time
  [ -f "$1" ] || return 0
  mkdir -p "$(dirname "$P/$2")"
  cmp -s "$1" "$P/$2" || cp "$1" "$P/$2"
  git add -f "order39/$2"
}
for f in "$L"/data/stage1a/$FAM/u*.txt.gz; do
  [ -f "$f" ] || continue
  u=$(basename "$f" .txt.gz)
  [ -f "$L/data/stage1a/$FAM/${u}_codes.txt" ] || continue
  once "data/stage1a/$FAM/$u.txt.gz"; once "data/stage1a/$FAM/${u}_codes.txt"
done
for r in "$L"/logs/stage2_$FAM.*_result.log; do
  [ -s "$r" ] || continue
  b=$(basename "$r" _result.log)
  grep -qxF "logs/${b}_result.log" "$PL" && continue
  if git cat-file -e "HEAD:order39/logs/${b}_result.log" 2> /dev/null; then echo "logs/${b}_result.log" >> "$NEW"; continue; fi
  for g in "${b}_result.log" "$b.log" "${b}_ckpt.txt"; do [ -f "$L/logs/$g" ] && once "logs/$g"; done
done
for f in "$L"/data/systems/$FAM.*.g; do [ -f "$f" ] && once "data/systems/$(basename "$f")"; done
always "$L/logs/units_${FAM}_helper.log" "logs/snapshot_helper/units_${FAM}_helper.log"
always "$L/logs/helper_follow.log" "logs/snapshot_helper/helper_follow_$FAM.log"
UNF=$(mktemp)
grep "^$FAM\." "$L/logs/stage2_unfinished.txt" > "$UNF" 2>/dev/null && always "$UNF" "logs/snapshot_helper/stage2_unfinished_${FAM}_helper.txt"
[ -s "$L/data/stage1b/$FAM.txt" ] && always "$L/data/stage1b/$FAM.txt" "data/stage1b/${FAM}_helper.txt"
always "$L/data/stage1a/${FAM}_units.txt" "data/stage1a/${FAM}_units.txt"
for f in "$L"/scripts/run_units_helper.sh "$L"/scripts/helper_*.sh; do always "$f" "scripts/$(basename "$f")"; done
rm -f "$UNF"
if git diff --cached --quiet; then echo "nothing new to commit"; else
  ND=$(ls "$L"/data/stage1a/$FAM/u*.txt.gz 2>/dev/null | wc -l)
  git commit -q -m "order39 helper: $ND finished units of $FAM (Stage 1a, descending from the last unit)

$TRAILER" || { echo "commit failed $(date -u)"; rm -f "$NEW"; exit 1; }
fi
cat "$NEW" >> "$PL"; rm -f "$NEW"
# the default branch, merged so that a pull request of the helper branch merges without conflicts
if git fetch -q origin "$DEF" && ! git merge-base --is-ancestor FETCH_HEAD HEAD; then
  MSG="Merge the default branch $DEF into $BR (keeps the branch mergeable)"
  OUT=$(git merge -q --no-ff --no-edit -m "$MSG

$TRAILER" FETCH_HEAD 2>&1)
  if [ $? -eq 0 ]; then
    echo "merged the default branch into $BR"
  elif ! git rev-parse -q --verify MERGE_HEAD > /dev/null; then
    echo "merge of the default branch failed (pushed without it): $(echo "$OUT" | head -3 | tr '\n' ' ') $(date -u)"
  else
    RES=$(mktemp)
    git diff --name-only --diff-filter=U | while IFS= read -r p; do
      case "$p" in
        order39/data/stage1b/${FAM}_helper.txt|order39/logs/snapshot_helper/*"$FAM"*|order39/scripts/run_units_helper.sh|order39/scripts/helper_*.sh) side=ours; what="helper branch" ;;
        *) side=theirs; what="default branch" ;;
      esac
      if git checkout --$side -- "$p" 2> /dev/null; then git add -f -- "$p"; else git rm -q -f -- "$p" > /dev/null 2>&1; fi
      echo "  $p ($what)" >> "$RES"
    done
    if [ -z "$(git diff --name-only --diff-filter=U)" ] && git commit -q -F - <<EOF
$MSG

Conflicts resolved with the version of the branch named:
$(cat "$RES")

$TRAILER
EOF
    then
      echo "merged the default branch into $BR, conflicts resolved:$(tr '\n' ';' < "$RES")"
    else
      git merge --abort
      echo "CONFLICT between $BR and the default branch: not merged (pushed without the merge), to be resolved by hand $(date -u)"
    fi
    rm -f "$RES"
  fi
fi
for i in 1 2 3 4; do
  git -c push.negotiate=true push -q -u origin "$BR" 2>&1 | grep -v "^remote:\|negotiat"
  git ls-remote origin "refs/heads/$BR" | grep -q "$(git rev-parse HEAD)" && { echo "pushed $BR at $(git rev-parse --short HEAD) $(date -u)"; exit 0; }
  sleep $((4 * i))
done
echo "push of $BR failed $(date -u)"; exit 1
