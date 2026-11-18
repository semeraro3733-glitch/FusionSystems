#!/bin/sh
# One-screen status of the helper for the r3c4 family (scripts/run_units_helper.sh): the r3c4 helper's own
# copy of scripts/helper_status.sh (the shared helper scripts are kept as on the default branch).
DIR=$(cd "$(dirname "$0")/.." && pwd)
FAM=${1:-r3c4}; OUTD="$DIR/data/stage1a/$FAM"; WORK="$DIR/work/$FAM"
echo "== $(date -u)  up $(uptime -p 2>/dev/null)  load $(cut -d' ' -f1-3 /proc/loadavg)"
echo "== memory: $(free -m | awk 'NR==2 {print $3 " MB used, " $7 " MB available"}');  disk: $(df -h "$DIR" | awk 'NR==2 {print $4 " free"}')"
if [ "$(cd /home/user/FusionSystems 2>/dev/null && pwd -P)" = "$(cd "$DIR/.." && pwd -P)" ]; then echo "== /home/user/FusionSystems links to this clone (order38 tables load)"; else echo "== WARNING: /home/user/FusionSystems missing or elsewhere: stop the runner, run scripts/helper_restart.sh, discard output computed without the tables"; fi
echo "== runner: $(pgrep -f 'sh scripts/run_units_helper.sh' | wc -l) shell processes, $(pgrep -f 'FS39_RunUnit' | wc -l) GAP processes; loop: $(pgrep -f 'sh scripts/helper_loop_r3c4.sh' | wc -l)"
echo "== in progress:"; for f in "$WORK"/u[0-9]*.txt; do case "$f" in *_codes.txt) continue;; esac; [ -f "$f" ] && echo "   $(basename "$f" .txt): $(wc -l < "$f") lines"; done
NU=$(wc -l < "$WORK/units.txt"); ND=$(ls "$OUTD"/u*.txt.gz 2>/dev/null | wc -l)
echo "== units done here: $ND of $NU; floor $(cat "$WORK/floor" 2>/dev/null || echo 1)"
TOP=$(tac "$WORK/units.txt" | cut -d';' -f1 | while read -r j; do [ -f "$OUTD/u$j.txt.gz" ] || { echo "$j"; break; }; done)
FL=$(cat "$WORK/floor" 2>/dev/null); FL=${FL:-1}
[ -n "$TOP" ] && [ "$FL" -gt "$TOP" ] && echo "== WARNING: floor $FL is above the highest unit not done here (u$TOP): the workers take no new units"
if [ "$ND" -gt 0 ]; then
  zcat "$OUTD"/u*.txt.gz | awk -F';' '{n++; t+=$NF; if ($2=="survive") s++; if ($2=="error") e++} END {printf "== %d groups, %d survive (%.1f%%), %d errors, mean %.2f s per group, %.1f CPU hours\n", n, s, 100*s/n, e, t/n/1000, t/3.6e6}'
fi
S1B="$DIR/data/stage1b/$FAM.txt"
if [ -s "$S1B" ]; then
  awk -F';' '{n++; t+=$NF; if ($2=="survive") s++; if ($2=="error") e++} END {printf "== Stage 1b: %d groups, %d survive, %d errors, mean %.1f s\n", n, s, e, t/n/1000}' "$S1B"
  nr=$(ls "$DIR"/logs/stage2_$FAM.*_result.log 2>/dev/null | wc -l)
  nsys=$(cat "$DIR"/logs/stage2_$FAM.*_result.log 2>/dev/null | awk -F';' '$2 > 0' | wc -l)
  echo "== Stage 2: $nr groups done, $nsys with systems, $(grep -c "^$FAM\." "$DIR/logs/stage2_unfinished.txt" 2>/dev/null) unfinished; follow: $(pgrep -f 'sh scripts/helper_follow.sh' | wc -l) processes"
fi
echo "== log (last 4):"; tail -4 "$DIR/logs/units_${FAM}_helper.log" 2>/dev/null
grep -h "timeout\|giving up\|failed\|no result" "$DIR/logs/units_${FAM}_helper.log" 2>/dev/null | tail -3
echo "== loop log (last 2):"; tail -2 "$DIR/logs/helper_loop.log" 2>/dev/null
echo "== live clone: $(git -C "$DIR/.." status --porcelain | wc -l) uncommitted paths (expected 0; the helper publishes from $(cd "$DIR/.." && pwd)-publish)"
