#!/bin/sh
# Bring in the finished Stage 1a units computed by the helper sessions (branches
# claude/order39-helper-r3c4 and claude/order39-helper-r5c4; same unit lists, see
# work/<family>/units.txt).  A unit which exists here is not overwritten; if both exist, their
# contents are compared.  The imported units are listed in logs/imported_units.txt and checked
# by scripts/verify_units.py (a random sample of groups recomputed here).
#   usage: sh scripts/import_helpers.sh
DIR=$(cd "$(dirname "$0")/.." && pwd)
cd "$DIR/.."
for fam in r3c4 r5c4; do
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
done
