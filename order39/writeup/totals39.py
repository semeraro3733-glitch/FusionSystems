#!/usr/bin/env python3
"""Totals for the 3^9 part of the addendum (13 December 2026; --final added 14 December 2026).

The groups treated by Stage 1a, the survivors of Stage 1a and Stage 1b and the Stage 2 results, summed over the
families covered by Theorem Thmp^9 and, separately, over the work in the families r4c3 and r5c3 (3-class 3,
d(S) = 4, 5).  The counts come from the functions of scripts/progress.py (the same as the progress table of
README.md).  The family p9 mixes residual groups of r3c3 with groups of r4c3/r5c3, and p3 groups of r4c3 and r5c3;
both are listed with r4c3/r5c3.  The 3-class 2 groups (pclass2/, family pc2fibre) are counted from README.md (2247
groups collected; 784 survive Stage 1b; 731 Stage 2 results).  The family `known` (the positive controls known.1-6)
is not counted: each of these groups is isomorphic to a group of a family (known.4 = p9.118925).

    python3 -I writeup/totals39.py           (from order39/)  interim form: covered families, then r4c3/r5c3 apart
    python3 -I writeup/totals39.py --final   all families together, the numbers of the computation paragraph
                                             (intro39_draft.tex, piece computation_final) and the column "left" of
                                             Table t:r4c3r5c3 (r4c3r5c3_draft.tex)
"""
import os, re, sys, importlib.util

D = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
spec = importlib.util.spec_from_file_location('progress', os.path.join(D, 'scripts', 'progress.py'))
pr = importlib.util.module_from_spec(spec)
spec.loader.exec_module(pr)

COVERED = ['r1c9', 'r2c3', 'r2c4', 'r2c5', 'r2c6', 'r2c7', 'r2c8', 'r3c2', 'r3c3', 'q122', 'r3c4', 'r3c5', 'r3c6',
           'r3c7', 'r4c4', 'r4c5', 'r4c6', 'r5c4', 'r5c5', 'r6c3', 'q9302', 'r6c4', 'r7c3', 'r8c2', 'r9c1']
PARTIAL = ['r4c3', 'q425', 'q469', 'q453', 'q440', 'p3', 'p9']
# 3-class 2 (README.md, pclass2/notes.md): groups collected, Stage 1b survivors, Stage 2 results
PC2 = (2247, 784, 731)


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


def sp(n):
    """the number with thin spaces as in the LaTeX text"""
    s = str(n)
    if len(s) <= 4: return s
    out = ''
    while len(s) > 3: out = '\\,' + s[-3:] + out; s = s[:-3]
    return s + out


def parts_left(lines):
    """the column "left" of Table t:r4c3r5c3: parts 2 and 7 from the progress table (c3p3 residuals), the others final"""
    txt = '\n'.join(lines)
    m2 = re.search(r'filter of `validation/c3p3` instead of Stage 1a: (\d+) of 223 units done, (\d+) groups left over', txt)
    m7 = re.search(r'r5c3 with \|P_2\(S\)\| = 3 .*?: (\d+) of (\d+) parents done \((\d+) groups\), (\d+) left over', txt)
    m3 = re.search(r'Family `p3`[^:]*: (\d+) groups of (\d+) parents in (\d+) units', txt)
    left = {1: 1341000, 3: 287791, 4: 258920, 5: 15695, 6: 105154, 8: 26521}
    left[2] = int(m2.group(2)) if m2 else None
    left[7] = int(m7.group(4)) if m7 else None
    state = {'part 2 units done (of 223)': int(m2.group(1)) if m2 else None,
             'part 7 parents done': (int(m7.group(1)), int(m7.group(2))) if m7 else None,
             'p3 groups in units': int(m3.group(1)) if m3 else None}
    return left, state


def pr_lines():
    """the progress table as scripts/progress.py prints it (without updating README.md)"""
    import subprocess
    out = subprocess.run([sys.executable, '-I', os.path.join(D, 'scripts', 'progress.py')], capture_output=True,
                         text=True, cwd=D).stdout
    return out.splitlines()


if '--final' not in sys.argv:
    t = table(COVERED, 'families covered by Theorem Thmp^9 (without 3-class 2)')
    print('with the 3-class 2 groups of pclass2/ (2247 collected, 784 survive Stage 1b, 731 Stage 2 results):',
          'Stage 1a %d, survive 1b %d, Stage 2 %d' % (t[0] + PC2[0], t[4] + PC2[1], t[5] + PC2[2]))
    print()
    table(PARTIAL, 'partial work in r4c3 and r5c3 (and the p9 units of r3c3)')
else:
    t = table(COVERED + PARTIAL, 'all families of order 3^9 (without 3-class 2)')
    # q122: stage1a_counts does not read its survivors (they are in u<i>_codes.txt) and stage2_counts not its Stage 2
    # lines (data/stage2/q122); take them from the progress table: "... (724379 groups), 144 survive; Stage 2 144 done"
    lines = pr_lines()
    mq = re.search(r'Family `q122`.*?\((\d+) groups\), (\d+) survive; Stage 2 (\d+) done', '\n'.join(lines))
    q1, q2 = (int(mq.group(2)), int(mq.group(3))) if mq else (0, 0)
    print()
    print('Stage 1a done %d (+ %d groups of 3-class 2 = %d); survive Stage 1a %d + %d (q122) = %d; survive Stage 1b'
          ' %d (+ %d of 3-class 2 = %d; q122 has no Stage 1b lines); Stage 2 results %d + %d (q122) + %d (3-class 2) = %d;'
          ' systems %d (without the 134 of 3-class 2, family known); incomplete %d'
          % (t[0], PC2[0], t[0] + PC2[0], t[1], q1, t[1] + q1, t[4], PC2[1], t[4] + PC2[1], t[5], q2, PC2[2],
             t[5] + q2 + PC2[2], t[6], t[7]))
    left, state = parts_left(lines)
    print()
    print('Table t:r4c3r5c3, column "left":', ', '.join('part %d: %s' % (k, left[k]) for k in sorted(left)))
    if None not in left.values():
        print('  all: %d  (LaTeX $%s$)' % (sum(left.values()), sp(sum(left.values()))))
        print('  part 2: $%s$, part 7: $%s$' % (sp(left[2]), sp(left[7])))
    print('  state:', state)
    if state['p3 groups in units'] is not None and left[2] is not None and left[7] is not None:
        print('  p3 groups in units %d against parts 2 + 7 = %d%s' % (state['p3 groups in units'], left[2] + left[7],
              '' if state['p3 groups in units'] == left[2] + left[7] else '  (not all residuals in units yet)'))
