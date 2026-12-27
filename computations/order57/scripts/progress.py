#!/usr/bin/env python3
"""The state of the campaign for the order 5^7: counts of the stages and of
the reasons of rejection (from data/stage1a_pass1, data/stage1b, logs/stage2_*).
usage: python3 scripts/progress.py [-v]"""
import glob, os, re, sys, collections
d = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
TOTAL = 34297
def lines(pattern):
    for f in sorted(glob.glob(os.path.join(d, pattern))):
        for l in open(f):
            l = l.rstrip('\n')
            if l and not l.startswith('#'): yield l
p1 = {}
for l in lines('data/stage1a_pass1/part_*.txt'):
    w = l.split(';')
    p1[int(w[0])] = w
surv1 = sorted(i for i, w in p1.items() if w[1] == 'survive')
err1 = sorted(i for i, w in p1.items() if w[1] == 'error')
b = {}
for l in lines('data/stage1b/part_*.txt'):
    w = l.split(';')
    b[int(w[0])] = w
rej1a2 = [i for i, w in b.items() if w[1] == 'reject' and len(w) > 3 and w[3].startswith('Stage 1a')]
rej1b = [i for i, w in b.items() if w[1] == 'reject' and not (len(w) > 3 and w[3].startswith('Stage 1a'))]
surv1b = sorted(i for i, w in b.items() if w[1] == 'survive')
err1b = sorted(i for i, w in b.items() if w[1] == 'error')
res = {}
for f in glob.glob(os.path.join(d, 'logs', 'stage2_*_result.log')):
    l = open(f).read().replace('\\\n', '').strip()
    if l:
        w = l.split(';')
        res[int(w[0])] = w
tmo = [int(x) for x in open(os.path.join(d, 'logs', 'stage2_timeout.txt')).read().split()] if os.path.exists(os.path.join(d, 'logs', 'stage2_timeout.txt')) else []
theory = {}
for l in lines('data/stage2_theory.txt'):
    w = l.split(';')
    theory[int(w[0])] = w
for i, w in theory.items():
    res.setdefault(i, w)
withsys = sorted((i, int(w[1])) for i, w in res.items() if int(w[1]) > 0)
inc = sorted(i for i, w in res.items() if w[-1] == 'INCOMPLETE')
print('Stage 1a, first pass: %d of %d groups (%.1f%%); survive %d, errors %d' % (len(p1), TOTAL, 100.0 * len(p1) / TOTAL, len(surv1), len(err1)))
print('Stage 1a second pass + Stage 1b: %d of %d survivors treated; rejected by Stage 1a (final tests) %d, by Stage 1b %d, survive %d, errors %d'
      % (len(b), len(surv1), len(rej1a2), len(rej1b), len(surv1b), len(err1b)))
print('Stage 2: %d of %d done; time limit exceeded %d; incomplete %d; groups with systems %d, systems %d'
      % (len([i for i in surv1b if i in res]), len(surv1b), len([i for i in tmo if i not in res]), len(inc), len(withsys), sum(n for i, n in withsys)))
if withsys: print('  groups with systems: ' + ', '.join('%d (%d)' % x for x in withsys))
if theory: print('  decided without Stage 2 (data/stage2_theory.txt, Proposition p:abfactor): %d groups' % len(theory))
if '-v' in sys.argv:
    c = collections.Counter(re.sub(r'\d+', 'N', w[2]) if w[1] == 'reject' else w[1] for w in p1.values())
    print('first pass:'); [print('  %6d %s' % (n, k)) for k, n in c.most_common()]
    c = collections.Counter((w[3] if w[1] == 'reject' else w[1]) for w in b.values())
    print('second pass / Stage 1b:'); [print('  %6d %s' % (n, re.sub(r'\d+', 'N', k))) for k, n in collections.Counter(re.sub(r'\d+', 'N', k) for k in c.elements()).most_common()]
    if err1: print('errors 1a:', err1[:20])
    if err1b: print('errors 1b:', err1b[:20])
    t = [i for i in tmo if i not in res]
    if t: print('time limit:', t)
    ms = sum(int(w[-1]) for w in p1.values() if w[-1].isdigit())
    print('CPU time first pass: %.1f h' % (ms / 3.6e6))
