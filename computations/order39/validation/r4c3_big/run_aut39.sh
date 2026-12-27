#!/bin/sh
# |Aut(S)| for all groups of the units of q469, q453, q440 (aut39.g): W workers over the 39 units.
# Output aut/<PID>_u<i>.txt (resumable; a unit is done when its file has as many lines as the unit).
#   usage: sh validation/r4c3_big/run_aut39.sh W
V=$(cd "$(dirname "$0")" && pwd); W=${1:-1}
cd "$V" || exit 1
mkdir -p aut/locks aut/in
JOBS=aut/jobs.txt; : > "$JOBS"
for P in 469 453 440; do for i in $(cut -d';' -f1 units$P/manifest.txt); do echo "$P $i" >> "$JOBS"; done; done
worker() {
  while read -r P i; do
    OUT="aut/${P}_u$i.txt"; n=$(awk -F';' -v i="$i" '$1 == i { print $4 }' units$P/manifest.txt)
    if [ -f "$OUT" ] && [ "$(wc -l < "$OUT")" -ge "$n" ]; then continue; fi
    mkdir "aut/locks/${P}_u$i" 2>/dev/null || continue
    IN="aut/in/${P}_u$i.txt"; zcat "units$P/u$i.txt.gz" > "$IN"
    gap -q -b -o 2g -l ";$V/../../../../gap" par39.g aut39.g \
        -c 'FS39_AutUnit( '"$P"', "'"$IN"'", "aut/nodeorders'"$P"'.txt", "'"$OUT"'" ); QUIT;' > "aut/${P}_u$i.run" 2>&1 < /dev/null
    m=$(wc -l < "$OUT")
    echo "$P u$i: $m of $n lines $(date -u)" >> aut/log.txt
    rm -f "$IN"; [ "$m" -ge "$n" ] && rm -f "aut/${P}_u$i.run"
  done < "$JOBS"
}
k=1
while [ "$k" -le "$W" ]; do worker & sleep 2; k=$((k + 1)); done
wait
echo "all workers finished $(date -u)" >> aut/log.txt
