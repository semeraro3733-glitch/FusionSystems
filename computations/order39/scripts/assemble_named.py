#!/usr/bin/env python3
"""Assemble the Stage 1a part files of a family given by its name (scripts/run_stage1a_named.sh) into
data/stage1a/<name>.txt: the lines of data/stage1a/<name>_part*of*.txt, sorted by index, with the error
lines replaced by the lines of data/stage1a/<name>_reruns.txt (scripts/rerun_errors.sh) where these exist.
Checks that every index 1..N of data/groups/<name>.txt occurs exactly once.
usage: assemble_named.py name [--dry-run]
"""
import os, sys, glob
d = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
name = sys.argv[1]; dry = '--dry-run' in sys.argv[2:]
N = sum(1 for _ in open(os.path.join(d, 'data', 'groups', name + '.txt')))
lines = {}
for f in sorted(glob.glob(os.path.join(d, 'data', 'stage1a', name + '_part*of*.txt'))):
    for l in open(f):
        if not l.strip(): continue
        i = int(l.split(';')[0])
        if i in lines and lines[i].split(';')[1] != 'error':
            if l.split(';')[1] != 'error' and l.split(';')[1:-1] != lines[i].split(';')[1:-1]:
                sys.exit('index %d twice with different results' % i)
            continue
        lines[i] = l.rstrip('\n')
reruns = {}
rf = os.path.join(d, 'data', 'stage1a', name + '_reruns.txt')
if os.path.exists(rf):
    for l in open(rf):
        if l.strip(): reruns[int(l.split(';')[0])] = l.rstrip('\n')
replaced = 0
for i, l in reruns.items():
    if i in lines and lines[i].split(';')[1] == 'error':
        lines[i] = l; replaced += 1
missing = [i for i in range(1, N + 1) if i not in lines]
extra = [i for i in lines if not 1 <= i <= N]
errors = sorted(i for i, l in lines.items() if l.split(';')[1] == 'error')
surv = sum(1 for l in lines.values() if l.split(';')[1] == 'survive')
print('%s: %d groups, %d lines, %d missing, %d out of range, %d survive, %d error lines left, %d replaced by reruns'
      % (name, N, len(lines), len(missing), len(extra), surv, len(errors), replaced))
if errors: print('error lines left:', errors[:20])
if missing: print('first missing:', missing[:10])
if not dry and not missing and not extra:
    out = os.path.join(d, 'data', 'stage1a', name + '.txt')
    with open(out, 'w') as g:
        for i in sorted(lines): g.write(lines[i] + '\n')
    print('written', out)
