#!/bin/sh
# Publish the state of the second campaign at a periodic check: the live outputs of the running
# processes are git-ignored (see ../.gitignore); this script commits the finished results (Stage 2
# groups with a result line: result, log and checkpoint; finished units of Stage 1a; new files in
# data/), snapshots of the campaign logs (logs/snapshot/), and the progress table of README.md,
# merges the default branch into the work branch (so that pull requests merge without
# conflicts), pushes the work branch, and merges it into the default branch through the GitHub REST
# API (a pull request opened and merged at once; from 19 November 2026, as asked by the user; set
# NOMERGE=1 to skip).  --ff-default (fast-forward of the default branch by a push) is not used.
#   usage: sh scripts/publish.sh [--ff-default] [message]
DIR=$(cd "$(dirname "$0")/.." && pwd)
cd "$DIR/.."
FF=0; [ "$1" = "--ff-default" ] && { FF=1; shift; }
MSG=${1:-"order39: progress of the second campaign"}
BR=claude/order39-remaining; DEF=claude/magma-fusion-systems-fast-5tza3s
# (the files are collected first and staged by one git call: a git process per file took about 10 minutes for 8 000
# Stage 2 results; from 8 December 2026)
LIST=$(mktemp order39/work/publish_list.XXXXXX)
for r in order39/logs/stage2_*_result.log; do
  [ -s "$r" ] || continue
  base=${r%_result.log}
  echo "$r"
  [ -f "$base.log" ] && echo "$base.log"
  [ -f "${base}_ckpt.txt" ] && echo "${base}_ckpt.txt"
done >> "$LIST"
for f in order39/data/stage1a/*/u*.txt.gz order39/data/stage1a/*/u*_codes.txt; do
  [ -f "$f" ] && echo "$f"
done >> "$LIST"
[ -s "$LIST" ] && git --literal-pathspecs add -f --pathspec-from-file="$LIST"
rm -f "$LIST"
# Stage 1b files of new families are ignored while Stage 1b runs; add them once it is done
if [ -f order39/logs/stage1b_done.txt ]; then
  for fam in $(sed -n 's/^\(r[0-9]*c[0-9]*\): Stage 1b done.*/\1/p' order39/logs/stage1b_done.txt); do
    [ -f "order39/data/stage1b/$fam.txt" ] && git add -f "order39/data/stage1b/$fam.txt"
  done
fi
# (25 December 2026) every Stage 1b file, also of the families still running: in the stop of 15-25 December the
# git-ignored Stage 1b files of p9, p3, q425, q453, q469, q440 and q9302 were lost with the container
# (scripts/lost15dec.py, data/stage1b/<fam>_lost15dec.txt)
for f in order39/data/stage1b/*.txt; do [ -f "$f" ] && git add -f "$f"; done
mkdir -p order39/logs/snapshot
for f in campaign3.log campaign3_done.txt family_runs.txt stage1a_done.txt stage1b_done.txt stage2_done.txt stage2_unfinished.txt stage2_resumed.txt stage2_pc2fibre_killed.txt stage2_utest_only.txt stage2_reseed.txt follow_done.txt; do
  [ -f "order39/logs/$f" ] && cp "order39/logs/$f" order39/logs/snapshot/
done
for f in order39/logs/units_*.log; do [ -f "$f" ] && cp "$f" order39/logs/snapshot/; done
for f in order39/logs/side1b2_*.log; do [ -f "$f" ] && cp "$f" order39/logs/snapshot/; done
python3 order39/scripts/progress.py --update-readme > /dev/null
# RESULTS.md (from data/stage2.txt, and for the families still running from the Stage 2 logs)
python3 order39/scripts/summary.py order39 > order39/RESULTS.md.tmp && mv order39/RESULTS.md.tmp order39/RESULTS.md
for f in order39/logs/imported_units.txt order39/logs/verify_units.txt order39/logs/verify_reported.txt order39/logs/rerun_incomplete.txt; do [ -f "$f" ] && git add -f "$f"; done
# the results replaced by a rerun (scripts/rerun_incomplete.sh), and the checks
[ -d order39/logs/superseded ] && git add order39/logs/superseded
[ -d order39/validation ] && git add order39/validation
# (logs/snapshot_helper/ and data/stage1b/*_helper.txt belong to the helper sessions: they reach
# this branch through the default branch and are not added here)
# the research notes, and the test data of finished runs (the running ones are ignored)
[ -d order39/pclass2 ] && git add order39/pclass2
[ -d order39/r6c3_9302 ] && git add order39/r6c3_9302
[ -d order39/r3c3_122 ] && git add order39/r3c3_122
[ -d order39/writeup ] && git add order39/writeup
for f in order39/pclass2/*.txt; do [ -f "$f" ] && tail -1 "$f" | grep -q "^# done" && git add -f "$f"; done
# the finished chunks of the fibre products (pclass2/run_fibre.sh)
for f in order39/pclass2/fibre/n*_[0-9]*.txt; do
  case "$f" in *_groups.txt) continue;; esac
  [ -f "$f" ] && tail -1 "$f" | grep -q "^# done" || continue
  git add -f "$f"; g="${f%.txt}_groups.txt"; [ -f "$g" ] && git add -f "$g"
done
# the state files of the p-class 2 runs change all the time: they are not tracked themselves,
# a copy is kept in logs/snapshot/pclass2/ (updated here); the finished chunk outputs are tracked
mkdir -p order39/logs/snapshot/pclass2
for f in done.txt pc2fibre_index.txt pc2fibre_stage1b.txt pc2fibre_runs.txt pc2fibre_excluded.txt pc2fibre_isomorphic.txt \
         pc2fibre_deferred.txt pc2fibre_deferred_failed.txt pc2fibre_rerun_later.txt; do
  [ -f "order39/pclass2/fibre/$f" ] && cp "order39/pclass2/fibre/$f" order39/logs/snapshot/pclass2/
done
for f in order39/pclass2/fibre/a2.txt order39/pclass2/fibre/a2_groups.txt order39/pclass2/fibre/n7_direct.txt order39/pclass2/fibre/n7_direct_groups.txt \
         order39/pclass2/fibre/n8_direct.txt order39/pclass2/fibre/n8_direct_groups.txt; do
  [ -f "$f" ] && git add -f "$f"
done
git add order39/README.md order39/RESULTS.md order39/HELPERS.md order39/logs/snapshot order39/data order39/scripts .gitignore
# order38 files of the GL_5(3)/GL_6(3) table correction (A6 modules with dim H^1 = 2, 14 December 2026):
# the scripts, the extra table rows, and the Stage 2 reruns of the affected groups of order 3^8
git add order38/scripts 2>/dev/null
for f in order38/data/gl56_a6_extra.g order38/data/stage2_a6_*.txt; do [ -f "$f" ] && git add -f "$f"; done
[ -d order38/logs/stage2a6 ] && git add -f order38/logs/stage2a6
# the addendum (order38/addendum_v2): changes of its tracked files, e.g. the long draft order39.tex and, at the end,
# the 3^9 amendment of addendum_v2.tex (26 December 2026)
git add -u order38/addendum_v2
# changes and deletions of tracked files (e.g. results moved to logs/superseded/ for a rerun)
git add -u order39
if git diff --cached --quiet; then echo "nothing to commit"; else
  git commit -q -m "$MSG

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01N9s5qv14VYYxxEfano5Ev5"
fi
# keep the branch mergeable on GitHub: the default branch (which receives the pull requests of
# this branch and of the helper branches) is merged into the work branch before every push, so
# that a pull request of the work branch always merges without conflicts; on a conflict nothing
# is pushed and the merge is left to be resolved by hand
git fetch -q origin "$DEF"
# (a shallow clone may lack the common history: deepen it until a merge base exists)
for k in 1 2 3; do git merge-base HEAD FETCH_HEAD > /dev/null 2>&1 && break; git fetch -q --deepen=300 origin "$DEF" "$BR"; git fetch -q origin "$DEF"; done
if git merge-base --is-ancestor HEAD FETCH_HEAD; then
  # the default branch already contains this branch (the merge of the previous publish): fast-forward,
  # without a merge commit
  git merge -q --ff-only FETCH_HEAD
elif ! git merge-base --is-ancestor FETCH_HEAD HEAD; then
  MSG2="Merge the default branch $DEF into $BR (keeps the branch mergeable)

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01N9s5qv14VYYxxEfano5Ev5"
  if git merge -q --no-ff -m "$MSG2" FETCH_HEAD; then
    echo "merged the default branch into $BR"
  else
    # conflicts in files owned by a helper session (its growing Stage 1b file and its logs in
    # logs/snapshot_helper/, of which this branch holds imported copies) are resolved with the
    # version of the default branch, which has the helper's newer state; any other conflict
    # stops the push
    bad=$(git diff --name-only --diff-filter=U | grep -v -E '^order39/data/stage1b/r[0-9]+c[0-9]+_helper\.txt$|^order39/logs/snapshot_helper/' || true)
    if [ -z "$bad" ]; then
      for f in $(git diff --name-only --diff-filter=U); do git checkout --theirs -- "$f" && git add -- "$f"; done
      git commit -q -m "$MSG2" && echo "merged the default branch into $BR (helper files taken from the default branch)"
    else
      git merge --abort
      echo "CONFLICT between $BR and the default branch in: $bad -- nothing pushed, to be resolved by hand"
      exit 1
    fi
  fi
fi
pushed=0
for i in 1 2 3 4; do
  git push -q origin "$BR" 2>&1 | grep -v "^remote:"
  git ls-remote origin "refs/heads/$BR" | grep -q "$(git rev-parse HEAD)" && { echo "pushed $BR at $(git rev-parse --short HEAD)"; pushed=1; break; }
  sleep $((2 * i))
done
# Merge the work branch into the default branch through the GitHub REST API (asked for by the user
# on 19 November 2026, "merge to github yourself through the API from now on").  The proxy of this
# environment refuses POST /merges but allows the pull request endpoints, so: open a pull request
# (or take the open one of this branch), merge it, and fast-forward the work branch to the merge
# commit, so that both branches are level until the next publish (one merge commit per publish).
if [ "$pushed" = 1 ] && [ "$NOMERGE" != 1 ]; then
  REPO=$(git remote get-url origin | sed -E 's#.*github.com[:/]##; s#\.git$##')
  ahead=$(gh api "repos/$REPO/compare/$DEF...$BR" --jq '.ahead_by' 2>/dev/null)
  if [ "${ahead:-0}" -gt 0 ] 2>/dev/null; then
    num=$(gh api "repos/$REPO/pulls?state=open&base=$DEF&head=${REPO%%/*}:$BR" --jq '.[0].number // empty' 2>/dev/null)
    if [ -z "$num" ]; then
      TITLE=$(printf '%s\n' "$MSG" | head -1 | cut -c1-200)
      BODY="Merged by the publish step of the main session of the order 3^9 campaign (order39/scripts/publish.sh); the log of the campaign is in order39/README.md.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01N9s5qv14VYYxxEfano5Ev5"
      num=$(gh api -X POST "repos/$REPO/pulls" -f base="$DEF" -f head="$BR" -f title="$TITLE" -f body="$BODY" --jq '.number' 2>&1) || { echo "opening the pull request failed: $num"; num=""; }
    fi
    if [ -n "$num" ]; then
      CMSG="$MSG

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01N9s5qv14VYYxxEfano5Ev5"
      merged=0
      for i in 1 2 3 4 5 6; do
        # (GitHub may still be computing the mergeability of a new pull request: retry)
        if res=$(gh api -X PUT "repos/$REPO/pulls/$num/merge" -f merge_method=merge -f sha="$(git rev-parse HEAD)" -f commit_message="$CMSG" --jq '.sha' 2>&1); then
          echo "merged pull request $num of $BR into $DEF (https://github.com/$REPO/pull/$num) at $(echo "$res" | cut -c1-7)"; merged=1; break
        fi
        sleep $((5 * i))
      done
      [ "$merged" = 1 ] || echo "MERGE FAILED for pull request $num (https://github.com/$REPO/pull/$num): $res"
      if [ "$merged" = 1 ]; then
        git fetch -q origin "$DEF" && git merge -q --ff-only FETCH_HEAD && git push -q origin "$BR" 2>&1 | grep -v "^remote:"
        echo "$BR fast-forwarded to $(git rev-parse --short HEAD) (level with $DEF)"
      fi
    fi
  else
    echo "$DEF already contains $BR: nothing to merge"
  fi
fi
if [ "$FF" = 1 ]; then
  # (not used any more: the default branch receives this branch through pull requests)
  git fetch -q origin "$DEF"
  if git merge-base --is-ancestor "origin/$DEF" HEAD; then
    git push -q origin "HEAD:$DEF" 2>&1 | grep -v "^remote:"
    echo "default branch fast-forwarded to $(git rev-parse --short HEAD)"
  else
    echo "default branch has other commits: not fast-forwarded"
  fi
fi
git status --short | head -5
