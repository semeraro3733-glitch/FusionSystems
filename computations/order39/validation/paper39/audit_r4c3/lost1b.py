# Inferred Stage 1b lines (lost in the stop of 15 December): every "survive" must have a complete Stage 2
# result log, every "reject" must be confirmed by the recomputation in validation/lost15dec.
import os, re, glob
from collections import Counter
import os
REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../../.."))  # the top directory of the repository
os.chdir(os.path.join(REPO, 'computations/order39'))
tot = Counter()
for fam in ['q425', 'q469', 'q453', 'q440', 'p9', 'p3', 'q9302']:
    sv = []; rj = []
    for l in open('data/stage1b/%s_lost15dec.txt' % fam):
        w = l.rstrip('\n').split(';')
        if w[0].isdigit(): (sv if w[1] == 'survive' else rj).append(int(w[0]))
    c = Counter(); bad = []; ks = 0
    for x in sv:
        k = '%s.%d' % (fam, x); f = 'logs/stage2_%s_result.log' % k
        t = open(f, errors='replace').read().strip().split('\n')[-1] if os.path.exists(f) else ''
        w = t.split(';')
        ok = len(w) >= 3 and w[0] == k and w[1].isdigit() and 'INCOMPLETE' not in t
        if ok: ks += int(w[1])
        c['ok' if ok else 'BAD'] += 1
        if not ok: bad.append(x)
    redo = {}; dup = 0
    for f in glob.glob('validation/lost15dec/%s_stage1b_redo*.txt' % fam):
        for l in open(f, errors='replace'):
            w = l.rstrip('\n').split(';')
            if len(w) > 1 and w[0].isdigit() and w[1] in ('survive', 'reject'):
                if int(w[0]) in redo and redo[int(w[0])] != w[1]: dup += 1
                redo[int(w[0])] = w[1]
    r = Counter(redo.get(x, 'none') for x in rj)
    print('%-5s survive %4d: Stage 2 results %s, systems %d, bad %s | reject %4d: recomputed %s, contradictions between files %d' %
          (fam, len(sv), dict(c), ks, bad[:5], len(rj), dict(r), dup))
