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
# Unfinished attempts: a sweep attempt ran to its time limit; for a long run
# ("long run" or "bigmem run") the time from its start to the line "not
# finished" is used (these runs mostly stopped at the memory limit long before
# the time limit).  Long runs which were interrupted without such a line (the
# restart of the machine at about 14:50 on 19 Nov, and the runs of 34047 and
# 34049 stopped at 17:09 when the twelve groups of data/stage2_theory.txt were
# decided otherwise) are counted from their start to the interruption.
from datetime import datetime
def ts(l):
    m = re.search(r'(\d{4}-\d\d-\d\dT\d\d:\d\d:\d\dZ)', l)
    return datetime.strptime(m.group(1), '%Y-%m-%dT%H:%M:%SZ') if m else None
INTERRUPTS = [datetime(2026, 11, 19, 14, 50, 0), datetime(2026, 11, 19, 17, 9, 22)]
tu = 0.0
if os.path.exists(d + '/logs/stage2_attempts.txt'):
    started = {}
    for l in open(d + '/logs/stage2_attempts.txt'):
        if l.startswith('#'): continue
        m = re.match(r'(\d+) (long run|bigmem run) started', l)
        if m:
            key, t1 = (m.group(1), m.group(2)), ts(l)
            if key in started:
                # an earlier start of the same run which was interrupted
                t0 = started[key]
                ends = [t for t in INTERRUPTS if t0 < t < t1] + [t1]
                tu += (min(ends) - t0).total_seconds() / 3600
            started[key] = t1; continue
        m = re.match(r'(\d+) (long run|bigmem run) \((\d+) s\) not finished', l)
        if m:
            t0 = started.pop((m.group(1), m.group(2)), None)
            tu += min(int(m.group(3)), (ts(l) - t0).total_seconds()) / 3600 if t0 else int(m.group(3)) / 3600
            continue
        m = re.search(r'\((?:seed \d+, )?(\d+) s\) not finished', l)
        if m: tu += int(m.group(1)) / 3600
    # runs started but neither finished nor marked unfinished: until the next interruption
    for key, t0 in started.items():
        if os.path.exists(d + '/logs/stage2_%s_result.log' % key[0]): continue
        ends = [t for t in INTERRUPTS if t > t0]
        if ends: tu += (ends[0] - t0).total_seconds() / 3600
print('Stage 1a %.1f h, Stage 1b %.1f h, check without (R0) %.1f h, Stage 2 %.1f h (finished runs) + %.1f h (unfinished attempts); total %.0f h'
      % (t1a, t1b, tr0, t2, tu, t1a + t1b + tr0 + t2 + tu))
