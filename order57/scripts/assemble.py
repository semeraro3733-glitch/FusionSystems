#!/usr/bin/env python3
"""Assemble the results of the campaign for the order 5^7:
  data/stage1a.txt   one line per group, id;reject;reason  or  id;survive;invariants;candidates
                     (the first pass, and for its survivors the second pass made by Stage 1b:
                     a rejection by the final tests of Stage 1a is marked "(second pass)";
                     the candidates of a survivor are those of the first pass)
  data/stage1b.txt   Stage 1b for the survivors of Stage 1a
  data/stage2.txt    Stage 2 (by ../order76/scripts/assemble_stage2.py)
and check that every library number occurs exactly once.
usage: python3 -I scripts/assemble.py"""
import glob, os, subprocess, sys
d = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
TOTAL = 34297
def lines(pattern):
    for f in sorted(glob.glob(os.path.join(d, pattern))):
        for l in open(f):
            l = l.rstrip('\n')
            if l and not l.startswith('#'): yield l
p1 = {}
dup = 0
for l in lines('data/stage1a_pass1/part_*.txt'):
    w = l.split(';')
    if int(w[0]) in p1: dup += 1
    p1[int(w[0])] = w
b = {}
for l in lines('data/stage1b/part_*.txt'):
    w = l.split(';')
    b[int(w[0])] = w
missing = [i for i in range(1, TOTAL + 1) if i not in p1]
print('first pass: %d groups, %d missing, %d duplicate lines' % (len(p1), len(missing), dup))
out1a = []; out1b = []; pending = []
for i in range(1, TOTAL + 1):
    if i not in p1: continue
    w = p1[i]
    if w[1] != 'survive':
        out1a.append(';'.join(w[:-1]))          # without the time
        continue
    if i not in b:
        pending.append(i); continue
    x = b[i]
    if x[1] == 'reject' and len(x) > 3 and x[3].startswith('Stage 1a: '):
        out1a.append('%d;reject;%s (second pass)' % (i, x[3][len('Stage 1a: '):]))
    else:
        out1a.append(';'.join(w[:-1]))
        out1b.append(';'.join(x))
print('survivors of the first pass without Stage 1b: %d' % len(pending))
open(os.path.join(d, 'data', 'stage1a.txt'), 'w').write('\n'.join(out1a) + '\n')
open(os.path.join(d, 'data', 'stage1b.txt'), 'w').write('\n'.join(out1b) + '\n')
n1 = sum(1 for l in out1a if l.split(';')[1] == 'survive')
nb = sum(1 for l in out1b if l.split(';')[1] == 'survive')
ne = sum(1 for l in out1a + out1b if l.split(';')[1] == 'error')
print('Stage 1a: %d groups, %d survive; Stage 1b: %d survive; errors: %d' % (len(out1a), n1, nb, ne))
subprocess.call([sys.executable, '-I', os.path.join(d, '..', 'order76', 'scripts', 'assemble_stage2.py'), d])
# the survivors of Stage 1b decided without Stage 2 (data/stage2_theory.txt) are
# added to data/stage2.txt, in the order of the library numbers
theory = {int(l.split(';')[0]): l for l in lines('data/stage2_theory.txt')}
if theory:
    f = os.path.join(d, 'data', 'stage2.txt')
    st2 = {int(l.split(';')[0]): l for l in open(f).read().splitlines() if l.strip()}
    clash = sorted(set(st2) & set(theory))
    if clash: print('warning: decided both by Stage 2 and by Proposition p:abfactor: %s' % clash)
    st2.update({i: l for i, l in theory.items() if i not in st2})
    open(f, 'w').write('\n'.join(st2[i] for i in sorted(st2)) + '\n')
    print('decided without Stage 2 (data/stage2_theory.txt): %d groups, %s; data/stage2.txt: %d groups' % (len(theory), sorted(theory), len(st2)))
