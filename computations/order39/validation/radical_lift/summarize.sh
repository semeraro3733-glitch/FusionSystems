#!/bin/sh
# summary of the audit outputs (old_vs_fixed.g): one line per candidate class
for f in "$@"; do
  echo "== $f: $(grep -c '^#A' $f) #A lines"
  grep -A4 "^#A" $f | tr -d '\n' | sed 's/#A/\n#A/g' | sed 's/  */ /g' | grep "^#A" > /tmp/scratch/sum.tmp
  echo "  classes proven empty by a lemma: $(grep -c 'candidates function gives 0 candidates' /tmp/scratch/sum.tmp)"
  echo "  candidates function gives candidates: $(grep -c 'candidates function gives [1-9]' /tmp/scratch/sum.tmp)"
  echo "  not the radical path: $(grep -c 'not the radical path' /tmp/scratch/sum.tmp)"
  echo "  radical path with abars = 0: $(grep -c 'abars := 0' /tmp/scratch/sum.tmp)"
  echo "  radical path with abars > 0: $(grep 'radical path:' /tmp/scratch/sum.tmp | grep -vc 'abars := 0')"
  echo "  DIFFERENT: $(grep -c DIFFERENT /tmp/scratch/sum.tmp)   ERROR: $(grep -c ERROR /tmp/scratch/sum.tmp)   done: $(grep -c '#A done' $f)"
  grep 'radical path:' /tmp/scratch/sum.tmp | grep -v 'abars := 0' | cut -c1-220 | head -5
done
