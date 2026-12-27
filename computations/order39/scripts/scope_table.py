#!/usr/bin/env python3
"""Two Markdown tables for README.md, from data/grps39_class_matrix.g and the results:

1. the numbers of groups of order 3^9 by rank and p-class (GRPS39), the families treated in bold;
2. one row per family of the first campaign: groups, survivors of Stage 1a and 1b, Stage 2, systems, time.

usage: scope_table.py [DIR]
"""
import os, re, sys, glob, collections

# the families of the first campaign; the families of the second campaign have their own table
# (scripts/progress.py) until they are finished
FIRST = {(1, 9), (2, 3), (2, 4), (2, 5), (2, 6), (2, 7), (2, 8), (3, 2), (3, 6), (3, 7), (4, 6), (5, 5), (6, 4), (8, 2), (9, 1)}

def main():
    d = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
    text = open(os.path.join(d, 'data', 'grps39_class_matrix.g')).read()
    text = re.sub(r'#.*', '', text)
    m = re.search(r'GRPS39_CLASS_MATRIX\s*:=\s*(\[.*?\]);', text, re.S)
    cm = eval(m.group(1).replace('\n', ' '))
    count = lambda r, c: sum(t[2] for t in cm[r - 1][c - 1]) if cm[r - 1][c - 1] else 0
    fams = {}
    for f in glob.glob(os.path.join(d, 'data', 'groups', 'r*c*.txt')):
        mm = re.match(r'r(\d+)c(\d+)\.txt$', os.path.basename(f))
        fams[(int(mm.group(1)), int(mm.group(2)))] = sum(1 for _ in open(f))
    # which families are complete?
    summ = {}
    for line in open(os.path.join(d, 'data', 'summary.txt')):
        mm = re.match(r'(r(\d+)c(\d+)): (\d+) groups; Stage 1a: (\d+) treated, (\d+) survive, (\d+) errors \(([\d.]+) h\); Stage 1b: (\d+) treated, (\d+) survive, (\d+) errors; '
                      r'Stage 2: (\d+) of (\d+) done, (\d+) incomplete; (\d+) systems on (\d+) groups (.*); (\w+)$', line.rstrip('\n'))
        if mm:
            g = mm.groups()
            summ[(int(g[1]), int(g[2]))] = dict(name=g[0], n=int(g[3]), t1=int(g[4]), s1=int(g[5]), e1=int(g[6]), h1=float(g[7]), t1b=int(g[8]), s1b=int(g[9]), e1b=int(g[10]),
                                               d2=int(g[11]), n2=int(g[12]), inc=int(g[13]), sys=int(g[14]), gsys=int(g[15]), which=g[16], status=g[17])
    done = {k for k, v in summ.items() if v['status'] == 'complete'}
    print('| rank \\ p-class | ' + ' | '.join(str(c) for c in range(1, 10)) + ' | all |')
    print('|---|' + '---:|' * 10)
    for r in range(1, 10):
        cells = []
        for c in range(1, 10):
            n = count(r, c)
            if (r, c) == (8, 2) and n == 0:
                n = fams.get((8, 2), 0)
            if n == 0:
                cells.append('')
            elif (r, c) in done:
                cells.append('**%d**' % n)
            else:
                cells.append(str(n))
        print('| %d | ' % r + ' | '.join(cells) + ' | %d |' % sum(count(r, c) for c in range(1, 10)))
    print('| all | ' + ' | '.join(str(sum(count(r, c) for r in range(1, 10))) for c in range(1, 10)) + ' | %d |' % sum(count(r, c) for r in range(1, 10) for c in range(1, 10)))
    print()
    print('| family | groups | survive Stage 1a | survive Stage 1b | Stage 2 done | systems | groups with systems | Stage 1a CPU hours |')
    print('|---|---:|---:|---:|---:|---:|---|---:|')
    tot = collections.Counter()
    for k in sorted(summ):
        v = summ[k]
        if v['t1'] == 0 or k not in FIRST:
            continue
        st2 = '%d of %d' % (v['d2'], v['n2']) + (' (%d incomplete)' % v['inc'] if v['inc'] else '')
        which = v['which'].strip()
        which = ', '.join(re.findall(r"'([^']+)'", which)) if which else ''
        print('| %s (rank %d, p-class %d) | %d%s | %d | %d | %s | %d | %s | %.1f |'
              % (v['name'], k[0], k[1], v['n'], '' if v['t1'] == v['n'] else ' (%d treated)' % v['t1'], v['s1'], v['s1b'], st2, v['sys'], which, v['h1']))
        for x in ('n', 's1', 's1b', 'd2', 'n2', 'sys', 'gsys'):
            tot[x] += v[x]
        tot['h1'] += v['h1']
    print('| total | %(n)d | %(s1)d | %(s1b)d | %(d2)d of %(n2)d | %(sys)d | on %(gsys)d groups | %(h1).1f |' % tot)

main()
