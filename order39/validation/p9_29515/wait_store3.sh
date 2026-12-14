#!/bin/sh
# wait_store3.sh (14 December 2026, 10:57 UTC): waits until the class-3 store (a second store file in
# c9e5_cache_u145, written by the run of p9.86614 with c9e5_orbits.g) exists, then runs helper A's class-3 groups.
cd "$(dirname "$0")/../.." || exit 1
until [ "$(ls validation/p9_29515/c9e5_cache_u145/ | grep -c '\.g$')" -ge 2 ]; do sleep 60; done
sh validation/p9_29515/c9e5list2.sh validation/p9_29515/c9e5_cache_u145 p9.89938 p9.89929 p9.89887
