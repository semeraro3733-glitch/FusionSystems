#!/usr/bin/env python3
"""Collect the results of the stages for the families of groups of order 3^9.

For every family r<rank>c<pclass> with a file data/groups/<family>.txt:
  Stage 1a  data/stage1a/<family>.txt        (index;reject;reason;ms | index;survive;inv;cands;ms | index;error;...)
  Stage 1b  data/stage1b/<family>.txt
  Stage 2   logs/stage2_<family>.<index>_result.log  (label;number of systems;ms;descriptions[;INCOMPLETE])
Writes data/stage2.txt (the result lines of all groups treated by Stage 2, sorted)
and data/summary.txt (one line per family), and prints the summary.  The results for the
Sylow 3-subgroups of known groups (data/groups/known.txt, logs/stage2_known.<i>_result.log) are added
at the end of both files; they are not counted in the totals.

usage: assemble.py [DIR]
"""
import os, re, sys, glob, collections

def fam_key(name):
    m = re.match(r'r(\d+)c(\d+)$', name)
    return (int(m.group(1)), int(m.group(2)))

def main():
    d = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
    fams = sorted((os.path.basename(f)[:-4] for f in glob.glob(os.path.join(d, 'data', 'groups', 'r*c*.txt'))), key=fam_key)
    lines2 = []; out = []
    tot = collections.Counter()
    for fam in fams:
        n = sum(1 for _ in open(os.path.join(d, 'data', 'groups', fam + '.txt')))
        f1 = os.path.join(d, 'data', 'stage1a', fam + '.txt')
        s1 = {}; reasons = collections.Counter(); t1 = 0
        if os.path.exists(f1):
            for line in open(f1):
                w = line.rstrip('\n').split(';')
                s1[int(w[0])] = w[1]
                if w[1] == 'reject':
                    reasons[re.sub(r'of order \d+', 'of order *', w[2])] += 1
                try:
                    t1 += int(w[-1])
                except ValueError:
                    pass
        surv1 = sorted(i for i, s in s1.items() if s == 'survive')
        err1 = sorted(i for i, s in s1.items() if s == 'error')
        f1b = os.path.join(d, 'data', 'stage1b', fam + '.txt')
        s1b = {}
        if os.path.exists(f1b):
            for line in open(f1b):
                w = line.rstrip('\n').split(';')
                s1b[int(w[0])] = w[1]
        surv1b = sorted(i for i, s in s1b.items() if s == 'survive')
        err1b = sorted(i for i, s in s1b.items() if s == 'error')
        done2 = {}; inc = []
        for i in surv1b:
            f2 = os.path.join(d, 'logs', 'stage2_%s.%d_result.log' % (fam, i))
            if os.path.exists(f2) and os.path.getsize(f2) > 0:
                line = open(f2).read().rstrip('\n')
                w = line.split(';', 3)
                done2[i] = int(w[1])
                if line.endswith(';INCOMPLETE'):
                    inc.append(i)
                lines2.append((fam_key(fam), i, line))
        nsys = sum(done2.values())
        withsys = sorted(i for i, k in done2.items() if k > 0)
        status = 'complete' if (len(s1) == n and not err1 and len(s1b) == len(surv1) and not err1b and len(done2) == len(surv1b) and not inc) else 'INCOMPLETE'
        out.append('%s: %d groups; Stage 1a: %d treated, %d survive, %d errors (%.1f h); Stage 1b: %d treated, %d survive, %d errors; Stage 2: %d of %d done, %d incomplete; %d systems on %d groups %s; %s'
                   % (fam, n, len(s1), len(surv1), len(err1), t1 / 3.6e6, len(s1b), len(surv1b), len(err1b), len(done2), len(surv1b), len(inc), nsys, len(withsys),
                      ['%s.%d' % (fam, i) for i in withsys] if withsys else '', status))
        tot['groups'] += n; tot['s1'] += len(s1); tot['surv1'] += len(surv1); tot['surv1b'] += len(surv1b); tot['done2'] += len(done2); tot['sys'] += nsys; tot['withsys'] += len(withsys)
        if os.path.isdir(os.path.join(d, 'data', 'stage1a', fam)):
            # a large family treated in units (scripts/run_units.sh): its family file holds only the
            # survivors of Stage 1a (scripts/finish_units.sh); the whole family is in README.md
            out.append('    (treated in units: the family file holds the %d survivors of Stage 1a; the numbers for the whole family are in README.md)' % n)
        if reasons:
            out.append('    Stage 1a rejections: ' + '; '.join('%s: %d' % (k, v) for k, v in reasons.most_common()))
    # the Sylow 3-subgroups of known groups (data/groups/known.txt), outside the families
    known = []
    fk = os.path.join(d, 'data', 'groups', 'known.txt')
    if os.path.exists(fk):
        for line in open(fk):
            i = int(line.split(';')[0])
            f2 = os.path.join(d, 'logs', 'stage2_known.%d_result.log' % i)
            if os.path.exists(f2) and os.path.getsize(f2) > 0:
                res = open(f2).read().rstrip('\n')
                w = res.split(';', 3)
                known.append(((99, 99), i, res))
                out.append('known.%d: Stage 2 done, %s systems%s' % (i, w[1], ' (INCOMPLETE)' if res.endswith(';INCOMPLETE') else ''))
            else:
                out.append('known.%d: Stage 2 not done' % i)
    lines2.extend(known)
    out.append('total: %(groups)d groups in the family files; Stage 1a: %(s1)d treated, %(surv1)d survive; Stage 1b: %(surv1b)d survive; Stage 2 done for %(done2)d; %(sys)d systems on %(withsys)d groups' % tot)
    with open(os.path.join(d, 'data', 'stage2.txt'), 'w') as f:
        for _, _, line in sorted(lines2):
            f.write(line + '\n')
    with open(os.path.join(d, 'data', 'summary.txt'), 'w') as f:
        f.write('\n'.join(out) + '\n')
    print('\n'.join(out))

main()
