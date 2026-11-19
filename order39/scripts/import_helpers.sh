#!/bin/sh
# Bring in the finished Stage 1a units computed by the helper sessions (branches
# claude/order39-helper-r3c4 and claude/order39-helper-r5c4; same unit lists, see
# work/<family>/units.txt).  A unit which exists here is not overwritten; if both exist, their
# contents are compared.  The imported units are listed in logs/imported_units.txt and checked
# by scripts/verify_units.py (a random sample of groups recomputed here).
#   usage: sh scripts/import_helpers.sh
DIR=$(cd "$(dirname "$0")/.." && pwd)
cd "$DIR/.."
for fam in r3c4 r5c4 r3c5 r4c4 r6c3; do
  git fetch -q --depth 1 origin "claude/order39-helper-$fam" 2>/dev/null || continue
  mkdir -p "order39/data/stage1a/$fam"
  n=0; same=0; diff=0
  for path in $(git ls-tree -r --name-only FETCH_HEAD "order39/data/stage1a/$fam/" | grep -E '/u[0-9]+(\.txt\.gz|_codes\.txt)$'); do
    f=$(basename "$path")
    case "$f" in *_codes.txt) gz=${f%_codes.txt}.txt.gz ;; *) gz=$f ;; esac
    # a unit is taken only with both of its files
    git cat-file -e "FETCH_HEAD:order39/data/stage1a/$fam/$gz" 2>/dev/null || continue
    git cat-file -e "FETCH_HEAD:order39/data/stage1a/$fam/${gz%.txt.gz}_codes.txt" 2>/dev/null || continue
    if [ -f "order39/data/stage1a/$fam/$f" ]; then
      if [ "$f" = "$gz" ]; then
        if [ "$(git show "FETCH_HEAD:$path" | zcat | md5sum)" = "$(zcat "order39/data/stage1a/$fam/$f" | md5sum)" ]; then same=$((same + 1)); else diff=$((diff + 1)); echo "$fam $f: DIFFERENT from the local unit" >> order39/logs/imported_units.txt; fi
      fi
      continue
    fi
    git show "FETCH_HEAD:$path" > "order39/data/stage1a/$fam/$f.tmp" && mv "order39/data/stage1a/$fam/$f.tmp" "order39/data/stage1a/$fam/$f"
    [ "$f" = "$gz" ] && { n=$((n + 1)); echo "$fam ${f%.txt.gz} imported $(date -u)" >> order39/logs/imported_units.txt; }
  done
  echo "$fam: $n units imported, $same identical to local ones, $diff different"
  R=${fam#r}; C=${R#*c}; R=${R%c*}
  # Stage 1b lines of the helper (merged only while no Stage 1b run of this family is active here)
  if git cat-file -e "FETCH_HEAD:order39/data/stage1b/${fam}_helper.txt" 2>/dev/null; then
    if pgrep -f "run_stage1b(_par)?\.sh $R $C" > /dev/null; then
      echo "$fam: Stage 1b running here, helper Stage 1b lines not merged now"
    else
      out="order39/data/stage1b/$fam.txt"
      { [ -f "$out" ] && cat "$out"; git show "FETCH_HEAD:order39/data/stage1b/${fam}_helper.txt"; } | sort -t';' -k1,1n -u > "$out.tmp" && mv "$out.tmp" "$out"
      # (the helper's own file data/stage1b/<fam>_helper.txt is not copied into this tree: it keeps
      # growing on the helper branch and reaches this branch through the default branch, so a copy
      # here would conflict with it)
      echo "$fam: Stage 1b lines merged, $(wc -l < "$out") lines in $out"
    fi
  fi
  # Stage 2 logs and systems of the helper (local files are never overwritten)
  # (not for the groups redone here, scripts/rerun_incomplete.sh: their old files are in logs/superseded)
  before=$(ls order39/logs/stage2_$fam.*_result.log 2>/dev/null | wc -l)
  EXCL=$(mktemp)
  for f in order39/logs/superseded/stage2_$fam.*_result.log; do
    [ -e "$f" ] || continue
    L=$(basename "$f" _result.log); echo "order39/logs/$L.*" >> "$EXCL"; echo "order39/logs/${L}_*" >> "$EXCL"
  done
  git archive FETCH_HEAD order39/logs 2>/dev/null | tar -x --skip-old-files --wildcards -X "$EXCL" "order39/logs/stage2_$fam.*" 2>/dev/null
  rm -f "$EXCL"
  git archive FETCH_HEAD order39/data/systems 2>/dev/null | tar -x --skip-old-files --wildcards "order39/data/systems/$fam.*" 2>/dev/null
  # (logs/snapshot_helper/ is owned by the helpers and reaches this branch through the default branch)
  after=$(ls order39/logs/stage2_$fam.*_result.log 2>/dev/null | wc -l)
  echo "$fam: $((after - before)) Stage 2 results imported ($after in all)"
done
