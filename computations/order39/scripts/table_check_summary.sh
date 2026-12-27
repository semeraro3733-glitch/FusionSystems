#!/bin/sh
# Summary of the check mode of the table route of the flag closures (FS39_FLAG_TABLES_CHECK in
# scripts/flag_closures.g) over the Stage 2 run logs of this session: the number of candidates
# compared, by layer dimensions and closure orders, and any difference (29 November 2026).
#   usage: sh scripts/table_check_summary.sh [pattern of logs, default logs/stage2_*.run]
DIR=$(cd "$(dirname "$0")/.." && pwd)
PAT=${1:-"$DIR/logs/stage2_*.run"}
n=0; d=0
for f in $PAT; do
  [ -e "$f" ] || continue
  c=$(grep -c "table closures checked against the descent" "$f")
  e=$(grep -c "the table closures differ" "$f")
  n=$((n + c)); d=$((d + e))
  [ "$e" -gt 0 ] && echo "DIFFERENCE in $f"
done
echo "candidates compared: $n, differences: $d"
grep -h -A1 "table closures checked against the descent" $PAT 2>/dev/null | grep -o "layers of dimensions \[[^]]*\]" | sort | uniq -c
grep -h "table closures checked against the descent" $PAT 2>/dev/null | grep -o "closures of orders \[[^]]*\]" | sort | uniq -c
