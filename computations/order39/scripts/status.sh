#!/bin/sh
# One-screen status of the second campaign (for the periodic checks).
DIR=$(cd "$(dirname "$0")/.." && pwd)
echo "== $(date -u)  up $(uptime -p 2>/dev/null)  load $(cut -d' ' -f1-3 /proc/loadavg)"
echo "== memory: $(free -m | awk 'NR==2 {print $3 " MB used, " $7 " MB available"}');  disk: $(df -h "$DIR" | awk 'NR==2 {print $4 " free"}')"
echo "== runners: campaign3 $(pgrep -f 'sh scripts/campaign3.sh' | wc -l), follow3 $(pgrep -f 'sh scripts/follow3.sh' | wc -l), GAP processes $(pgrep -f 'gap -q' | wc -l)"
ps -eo etimes,args | grep "gap -q" | grep -v grep | sed 's/.*-c //' | cut -c1-90 | sort | uniq -c | head -8
echo "== campaign log (last 4):"; tail -4 "$DIR/logs/campaign3.log" 2>/dev/null
for f in "$DIR"/logs/units_*.log; do [ -f "$f" ] && echo "== $(basename "$f"): $(grep -c ': done' "$f") units done; last: $(tail -1 "$f")"; done
grep -h "timeout\|giving up\|failed\|no result" "$DIR"/logs/units_*.log 2>/dev/null | tail -3
echo "== unfinished Stage 2: $(wc -l < "$DIR/logs/stage2_unfinished.txt" 2>/dev/null)"; tail -2 "$DIR/logs/stage2_unfinished.txt" 2>/dev/null
python3 "$DIR/scripts/progress.py" | tail -n +3
