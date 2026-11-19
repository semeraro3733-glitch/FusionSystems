#!/usr/bin/env python3
"""CPU time of the campaign for the order 5^7 (hours), from the times recorded
in the data files: Stage 1a (first pass), Stage 1b (with the second pass of
Stage 1a), Stage 2 (finished runs), plus the time limits of the unfinished
attempts of Stage 2 (logs/stage2_attempts.txt) and the check without (R0).
The look-up tables and the validation runs are not included.
usage: python3 -I scripts/cputime.py"""
import glob, os, re
d = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
def lastnum(line):
    try: return float(line.rstrip('\n').split(';')[-1])
    except ValueError: return 0.0
t1a = sum(lastnum(l) for f in glob.glob(d + '/data/stage1a_pass1/part_*.txt') for l in open(f)) / 3.6e6
t1b = sum(lastnum(l) for f in glob.glob(d + '/data/stage1b/part_*.txt') for l in open(f)) / 3.6e6
tr0 = sum(lastnum(l) for l in open(d + '/data/stage1b/r0check.txt')) / 3.6e6 if os.path.exists(d + '/data/stage1b/r0check.txt') else 0
t2 = 0.0
for f in glob.glob(d + '/logs/stage2_*_result.log'):
    w = open(f).read().split(';')
    try: t2 += float(w[2]) / 3.6e6
    except (IndexError, ValueError): pass
tu = 0.0
if os.path.exists(d + '/logs/stage2_attempts.txt'):
    for l in open(d + '/logs/stage2_attempts.txt'):
        m = re.search(r'\((?:seed \d+, )?(\d+) s\) not finished', l)
        if m: tu += int(m.group(1)) / 3600
print('Stage 1a %.1f h, Stage 1b %.1f h, check without (R0) %.1f h, Stage 2 %.1f h (finished runs) + %.1f h (unfinished attempts); total %.0f h'
      % (t1a, t1b, tr0, t2, tu, t1a + t1b + tr0 + t2 + tu))
