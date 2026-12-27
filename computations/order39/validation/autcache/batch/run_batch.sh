#!/bin/sh
# Check 4 of validation/autcache/README.md: the batch runner scripts/stage1b2_batch.g (Stage 1b and Stage 2 in one
# GAP process, as in the follow loops) for six groups of the unit u105 of q425 (two rejected in Stage 1b, four
# Stage 2 survivors with 0 systems), in a scratch copy of order39 with its own data/groups/q425.txt and logs/ (the
# real data/groups/q425.txt holds only the groups still to do, and the real logs/ hold the reference results of
# 8 December 2026).  With the scripts as deployed, scripts/stage2.g reads scripts/autcache.g and switches it on.
# On 9 December 2026 the check was run before the deployment, with the new scripts/autcache.g read after
# scripts/stage1b2_batch.g (so the cache hook came last, as it does when scripts/stage2.g reads it); run.out and
# part.txt in this directory are the outputs of that run.
# usage: sh validation/autcache/batch/run_batch.sh <new scratch directory>    (then cmp_batch.sh <same directory>)
R=$(cd "$(dirname "$0")/../../.." && pwd)
W=$1
if [ -z "$W" ] || [ -e "$W" ]; then echo "usage: $0 <new scratch directory>"; exit 1; fi
mkdir -p "$W/order39/data/groups" "$W/order39/logs" || exit 1
W=$(cd "$W" && pwd)
ln -s "$R/scripts" "$W/order39/scripts"
ln -s "$R/validation" "$W/order39/validation"
for d in "$R"/data/*; do
  n=$(basename "$d")
  [ "$n" = groups ] || ln -s "$d" "$W/order39/data/$n"
done
grep -E '^(312101|312102|312179|312180|312233|312234);' "$R/data/stage1a/q425/u105_codes.txt" > "$W/order39/data/groups/q425.txt"
echo "FS39_DIR := \"$W/order39\";" > "$W/setdir.g"
cd "$R" || exit 1
gap -q -b -o 4g -l ";$R/../../gap" "$W/setdir.g" scripts/stage1b2_batch.g \
  -c 'SetInfoLevel( InfoFusionSystems, 1 ); FS39_RunStage1b2Batch( "q425", 0, [ 312101, 312179, 312180, 312233, 312234, 312102 ], "'"$W"'/part.txt" ); Print( "# done; autcache hits ", FS39_AutCacheHits, "\n" ); QUIT;' \
  > "$W/run.out" 2>&1 < /dev/null
grep "^# done" "$W/run.out"
sh "$R/validation/autcache/batch/cmp_batch.sh" "$W"
