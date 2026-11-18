#!/bin/sh
# Helper for the r3c4 family (scripts/run_units_helper.sh): look at the units of the family which
# the first machine has published on its branch (it takes them in ascending order) and raise the
# floor of the helper (work/<family>/floor) to the highest of them plus MARGIN (default 15: the
# units the first machine may have finished or started since its last publication), so that the
# two machines do not start the same unit.  The floor is only ever raised.
#   usage: sh scripts/helper_sync.sh [family]        (default r3c4)
DIR=$(cd "$(dirname "$0")/.." && pwd)
FAM=${1:-r3c4}; MARGIN=${MARGIN:-15}; MAIN=claude/order39-remaining
cd "$DIR/.."
git fetch -q --depth=200 origin "$MAIN" 2>/dev/null || { echo "fetch of $MAIN failed $(date -u)"; exit 1; }
top=$(git ls-tree -r --name-only FETCH_HEAD "order39/data/stage1a/$FAM/" 2>/dev/null | sed -n 's|.*/u\([0-9]*\)\.txt\.gz$|\1|p' | sort -n | tail -1)
n=$(git ls-tree -r --name-only FETCH_HEAD "order39/data/stage1a/$FAM/" 2>/dev/null | grep -c '\.txt\.gz$')
old=$(cat "$DIR/work/$FAM/floor" 2>/dev/null); old=${old:-1}
if [ -n "$top" ]; then
  new=$((top + MARGIN))
  [ "$new" -gt "$old" ] && { echo "$new" > "$DIR/work/$FAM/floor"; old=$new; }
fi
# a floor set by the first machine: order39/scripts/helper_floor_<family>.txt on its branch
# (one number; the helper starts no unit below it; a number above the last unit stops the helper)
set=$(git show "FETCH_HEAD:order39/scripts/helper_floor_$FAM.txt" 2>/dev/null | tr -dc '0-9')
if [ -n "$set" ] && [ "$set" -gt "$old" ]; then echo "$set" > "$DIR/work/$FAM/floor"; old=$set; fi
echo "first machine: $n units of $FAM published (highest ${top:-none}); floor set there ${set:-none}; helper floor $old $(date -u)"
