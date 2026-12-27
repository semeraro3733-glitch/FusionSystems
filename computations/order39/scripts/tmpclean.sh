#!/bin/sh
# Remove the temporary directories of GAP (/tmp/gaptempdir*) that no running GAP can use, every 30
# minutes.  GAP 4.16 deletes the directories made by DirectoryTemporary() (e.g. ANUPQ's, up to about
# 230 MB each) only at the end of its input, not after QUIT; as at the end of the -c strings of the
# runners, so they accumulate (found by helper B, 22 November 2026).  A directory is created after the
# start of the GAP process using it, and its modification time is at least its creation time, so a
# directory last modified before the start of the oldest running GAP belongs to no running GAP.
#   usage: nohup sh scripts/tmpclean.sh > /dev/null 2>&1 &
while :; do
  oldest=$(ps -eo lstart=,comm= | awk '$6 == "gap"' | while read a b c d e f; do date -d "$a $b $c $d $e" +%s; done | sort -n | head -1)
  [ -z "$oldest" ] && oldest=$(date +%s)
  for d in /tmp/gaptempdir*; do
    [ -d "$d" ] || continue
    [ "$(stat -c %Y "$d")" -lt "$oldest" ] && rm -rf "$d"
  done
  sleep 1800
done
