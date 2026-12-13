#!/usr/bin/env python3
"""Totals for the 3^9 part of the addendum (13 December 2026).

The groups treated by Stage 1a, the survivors of Stage 1a and Stage 1b and the Stage 2 results, summed over the
families covered by Theorem Thmp^9 and, separately, over the partial work in the families r4c3 and r5c3 (3-class 3,
d(S) = 4, 5), which the theorem does not cover.  The counts come from the functions of scripts/progress.py (the
same as the progress table of README.md).  The family p9 mixes residual groups of r3c3 (covered) with groups of
r4c3/r5c3, and p3 groups of r4c3 and r5c3; both are listed with the partial work.  The 3-class 2 groups
(pclass2/, family pc2fibre) are counted from README.md (2247 groups collected; 784 survive Stage 1b; 731 Stage 2
results).

    python3 -I writeup/totals39.py        (from order39/)
"""
import os, importlib.util

D = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
spec = importlib.util.spec_from_file_location('progress', os.path.join(D, 'scripts', 'progress.py'))
pr = importlib.util.module_from_spec(spec)
spec.loader.exec_module(pr)

COVERED = ['r1c9', 'r2c3', 'r2c4', 'r2c5', 'r2c6', 'r2c7', 'r2c8', 'r3c2', 'r3c3', 'q122', 'r3c4', 'r3c5', 'r3c6',
           'r3c7', 'r4c4', 'r4c5', 'r4c6', 'r5c4', 'r5c5', 'r6c3', 'q9302', 'r6c4', 'r7c3', 'r8c2', 'r9c1']
PARTIAL = ['r4c3', 'q425', 'q469', 'q453', 'q440', 'p3', 'p9', 'known']


def row(fam):
    a, s, e = pr.stage1a_counts(D, fam)
    n1b, s1b = pr.stage1b_counts(D, fam)
    n2, sysn, withsys, inc = pr.stage2_counts(D, fam)
    return [fam, a, s, e, n1b, s1b, n2, sysn, inc, withsys]


def table(fams, title):
    print('##', title)
    print('%-8s %10s %8s %5s %8s %7s %7s %6s %4s  %s' % ('family', '1a done', 'surv 1a', 'err', '1b done', 'surv 1b', '2 done', 'syst', 'inc', 'groups with systems'))
    tot = [0] * 8
    for f in fams:
        r = row(f)
        print('%-8s %10d %8d %5d %8d %7d %7d %6d %4d  %s' % tuple(r[:9] + [' '.join(r[9])]))
        tot = [x + y for x, y in zip(tot, r[1:9])]
    print('%-8s %10d %8d %5d %8d %7d %7d %6d %4d' % tuple(['total'] + tot))
    return tot


t = table(COVERED, 'families covered by Theorem Thmp^9 (without 3-class 2)')
print('with the 3-class 2 groups of pclass2/ (2247 collected, 784 survive Stage 1b, 731 Stage 2 results):',
      'Stage 1a %d, survive 1b %d, Stage 2 %d' % (t[0] + 2247, t[4] + 784, t[5] + 731))
print()
table(PARTIAL, 'partial work in r4c3 and r5c3 (and the p9 units of r3c3)')
