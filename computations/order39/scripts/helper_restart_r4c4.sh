#!/bin/sh
# The r4c4 helper's copy (the helper scripts with a family suffix are the versions this helper
# runs; the unsuffixed ones are left exactly as on the default branch, so that the helper branches
# do not conflict with each other).
# Helper for the r3c4 family: (re)start everything after a restart of the machine or in a fresh
# container (a clone of the branch claude/order39-helper-r3c4).  Idempotent.
#   * GAP 4.16.1 from the passagemath wheels in /opt/gapenv and the wrapper /usr/local/bin/gap
#     (as in ../order38/README.md), if missing;
#   * work/<family>/units.txt from the frozen unit list data/stage1a/<family>_units.txt;
#   * scripts/run_units_helper.sh with W workers (default 4; the number active is in
#     work/<family>/workers), scripts/helper_follow.sh (unless FOLLOW=0) and scripts/helper_loop_r4c4.sh, if not
#     running.  Finished units are in git (data/stage1a/<family>/), so a fresh container
#     continues where the pushed state ends; units of a lost container are recomputed.
#   usage: sh scripts/helper_restart_r4c4.sh r4c4
DIR=$(cd "$(dirname "$0")/.." && pwd)
FAM=${1:-r4c4}; W=${W:-4}
R=$(echo "$FAM" | sed 's/r\([0-9]*\)c.*/\1/'); C=$(echo "$FAM" | sed 's/.*c\([0-9]*\)/\1/')
if [ ! -x /opt/gapenv/lib/python3.11/site-packages/gap/gap ]; then
  python3.11 -m venv /opt/gapenv && /opt/gapenv/bin/pip install -q passagemath-gap==10.8.13 \
    passagemath-gap-pkg-sglppow-data==10.8.13 passagemath-gap-pkg-ctbllib-data==10.8.13 \
    passagemath-gap-pkg-tomlib-data==10.8.13 passagemath-gap-pkg-transgrp-data==10.8.13 \
    passagemath-gap-pkg-irredsol-data==10.8.13 && echo "installed GAP in /opt/gapenv"
fi
if [ ! -x /usr/local/bin/gap ]; then
  cp "$DIR/../order38/scripts/gap_wrapper.sh" /usr/local/bin/gap && chmod +x /usr/local/bin/gap && echo "installed /usr/local/bin/gap"
fi
# the scripts of ../order38 read their look-up tables (GL(n,3) tables, fingerprints) and each other
# by the absolute path /home/user/FusionSystems; without it Stage 1a silently runs without the
# tables (reduce.g only reads them if they exist) and Stage 1b and Stage 2 fail
REPO=$(cd "$DIR/.." && pwd)
if [ ! -e /home/user/FusionSystems ]; then ln -s "$REPO" /home/user/FusionSystems && echo "linked /home/user/FusionSystems -> $REPO"; fi
[ "$(cd /home/user/FusionSystems && pwd -P)" = "$(cd "$REPO" && pwd -P)" ] || { echo "/home/user/FusionSystems is not this clone: stop"; exit 1; }
mkdir -p "$DIR/work/$FAM" "$DIR/logs"
if [ ! -f "$DIR/work/$FAM/units.txt" ]; then
  cp "$DIR/data/stage1a/${FAM}_units.txt" "$DIR/work/$FAM/units.txt" && echo "restored work/$FAM/units.txt"
fi
cd "$DIR"
if ! pgrep -f "sh scripts/run_units_helper.sh $R $C" > /dev/null; then
  nohup sh scripts/run_units_helper.sh "$R" "$C" "$W" >> logs/run_units_helper.out 2>&1 < /dev/null &
  echo "started run_units_helper.sh $R $C $W"
fi
if [ "${FOLLOW:-1}" = 1 ] && ! pgrep -f "sh scripts/helper_follow.sh" > /dev/null; then
  nohup sh scripts/helper_follow.sh "$FAM" >> logs/helper_follow.log 2>&1 < /dev/null &
  echo "started helper_follow.sh"
fi
if ! pgrep -f "sh scripts/helper_loop_r4c4.sh" > /dev/null; then
  nohup sh scripts/helper_loop_r4c4.sh "$FAM" >> logs/helper_loop.log 2>&1 < /dev/null &
  echo "started helper_loop_r4c4.sh"
fi
