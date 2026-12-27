#!/bin/sh
# Final count of the q122 run (the 724 379 reduced descendants of 3^6#122; r3c3_122/run122.sh), 2 December 2026:
# units, groups, Stage 1a outcome by reason, Stage 1a survivors, Stage 2 results and systems.
cd "$(dirname "$0")/.."
echo "units with a result: $(ls data/stage1a/q122/u*.txt.gz | wc -l) of 1216"
zcat data/stage1a/q122/u*.txt.gz | awk -F';' '
  { n++; if ($3 == "survive") s++; else if ($3 == "error") e++; else r[$4]++ ; t += $NF }
  END { printf "groups: %d (expected 724379), Stage 1a survivors: %d, errors: %d, CPU %.1f hours\n", n, s, e, t/3600000;
        for (k in r) printf "  %8d  %s\n", r[k], k }' | sort -k1 -nr
cat data/stage2/q122/u*.txt 2>/dev/null | awk -F';' '{ n++; k += $2; if ($2 != "0") w = w " " $1; if ($0 ~ /INCOMPLETE/) inc++; t += $3 }
  END { printf "Stage 2 results: %d, systems: %d%s, incomplete: %d, CPU %.1f s\n", n, k, (w == "" ? "" : " on" w), inc, t/1000 }'
