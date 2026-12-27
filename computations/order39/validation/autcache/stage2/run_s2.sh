#!/bin/sh
# Stage 2 of six q425 groups in one GAP process with the cache of scripts/autcache.g (9 December 2026, 07:39 UTC;
# run then with the prepared scripts/stage2.g.new, which is now scripts/stage2.g).  The profile wrapper is that of
# validation/flag_check_once/prof.g; the logs go to this directory and are compared with logs/stage2_q425.<i>.log.
cd "$(dirname "$0")/../../.." || exit 1
D=validation/autcache/stage2
exec gap -q -b -o 4g -l ";$(pwd)/../../gap" scripts/stage2.g validation/flag_check_once/prof.g -c "PROFDIR := \"$D\"; Print( \"# AUTCACHE \", FS39_AUTCACHE, \" CHECK_ONCE \", FS39_FLAG_CHECK_ONCE, \" PEC_EARLY \", FS39_PEC_EARLY, \"\\n\" ); PROF( 312132 ); PROF( 312116 ); PROF( 312131 ); PROF( 312117 ); PROF( 312118 ); PROF( 312272 ); Print( \"# hits \", FS39_AutCacheHits, \"\\n\" ); QUIT;" < /dev/null
