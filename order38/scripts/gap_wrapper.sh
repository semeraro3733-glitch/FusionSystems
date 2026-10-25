#!/bin/bash
# GAP 4.16.1 from the passagemath-gap wheel (bundles AutPGrp, sglppow + data,
# ClassicalMaximals, forms, recog).  The binary has no built-in root, so the
# wheel's gap directory is put in front of every -l argument (and passed as
# the root when no -l is given).
ROOT=/opt/gapenv/lib/python3.11/site-packages/gap
args=(); hasl=0; next=0
for a in "$@"; do
  if [ $next = 1 ]; then
    case "$a" in ";"*) a="$ROOT$a";; *) a="$ROOT;$a";; esac
    next=0; hasl=1
  elif [ "$a" = "-l" ]; then next=1
  fi
  args+=("$a")
done
if [ $hasl = 0 ]; then exec $ROOT/gap -l "$ROOT" "${args[@]}"; else exec $ROOT/gap "${args[@]}"; fi
