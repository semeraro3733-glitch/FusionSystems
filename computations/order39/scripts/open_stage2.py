#!/usr/bin/env python3
"""The groups of a family that survive Stage 1b and have no Stage 2 result yet (25 December 2026).

The survivors are read as in scripts/progress.py (stage1b_counts): the Stage 1b lines here (data/stage1b/<fam>.txt
and its part files), the inferred lines of data/stage1b/<fam>_lost15dec.txt for groups without a real line, and the
survivor lists of the helper B records (data/helpers/<fam>.txt) for groups without a line here.  A group has a result
when logs/stage2_<fam>.<id>_result.log exists or a helper S record covers it.  Also lists the groups whose Stage 1b
is not known here yet (in a helper A record or a unit file, without any Stage 1b line or B record).

usage: open_stage2.py FAM [DIR]
"""
import os, sys, gzip, glob

def helper_records(d, fam):
    """the records of the helper sessions for the family, by type (as in scripts/progress.py, which cannot be
    imported: it runs its main function when read)"""
    recs = {'A': [], 'B': [], 'S': [], 'D': [], 'I': []}
    f = os.path.join(d, 'data', 'helpers', fam + '.txt')
    if os.path.exists(f):
        for line in open(f):
            w = line.split()
            if w and w[0] in recs: recs[w[0]].append(w)
    return recs

def main():
    fam = sys.argv[1]
    d = sys.argv[2] if len(sys.argv) > 2 else os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    here = {}
    for g in [os.path.join(d, 'data', 'stage1b', fam + '.txt')] + glob.glob(os.path.join(d, 'data', 'stage1b', fam + '_part*of*.txt')):
        if os.path.exists(g):
            for line in open(g):
                w = line.split(';')
                if w[0].isdigit(): here[int(w[0])] = len(w) > 1 and w[1] == 'survive'
    lf = os.path.join(d, 'data', 'stage1b', fam + '_lost15dec.txt')
    if os.path.exists(lf):
        for line in open(lf):
            w = line.split(';')
            if w[0].isdigit() and int(w[0]) not in here: here[int(w[0])] = len(w) > 1 and w[1] == 'survive'
    hr = helper_records(d, fam)
    for w in hr['B']:
        if w[4] != '-':
            for x in w[4].split(','):
                if int(x) not in here: here[int(x)] = True
    # the Stage 1a survivors (helper A records, else the unit files here) without a Stage 1b line or B survivor entry
    s1a = set()
    for w in hr['A']:
        if w[6] != '-': s1a.update(int(x) for x in w[6].split(','))
    for u in glob.glob(os.path.join(d, 'data', 'stage1a', fam, 'u*.txt.gz')):
        with gzip.open(u, 'rt') as g:
            s1a.update(int(x.split(';', 1)[0]) for x in g if x.split(';')[1:2] == ['survive'])
    # a B record covers all Stage 1a survivors of its unit (A record of the same unit, else the unit file here)
    bunits = set(w[1] for w in hr['B'])
    surv1a = {w[1]: ([] if w[6] == '-' else [int(x) for x in w[6].split(',')]) for w in hr['A']}
    btreated = set()
    for u in bunits:
        su = surv1a.get(u)
        if su is None:
            fu = os.path.join(d, 'data', 'stage1a', fam, 'u%s.txt.gz' % u)
            su = []
            if os.path.exists(fu):
                with gzip.open(fu, 'rt') as g:
                    su = [int(x.split(';', 1)[0]) for x in g if x.split(';')[1:2] == ['survive']]
        btreated.update(su)
    covered = set()
    for w in hr['S']:
        for p in w[2].split(','):
            covered.add(int(p.split(':')[0]))
    surv = sorted(i for i, s in here.items() if s)
    openg = [i for i in surv if i not in covered and not os.path.exists(os.path.join(d, 'logs', 'stage2_%s.%d_result.log' % (fam, i)))]
    print('%s: %d Stage 1b survivors known here, %d without a Stage 2 result:' % (fam, len(surv), len(openg)))
    print(' '.join(str(i) for i in openg))
    no1b = sorted(i for i in s1a if i not in here and i not in btreated)
    print('%d Stage 1a survivors without a Stage 1b line here or a helper B record:' % len(no1b))
    print(' '.join(str(i) for i in no1b))

if __name__ == '__main__':
    main()
