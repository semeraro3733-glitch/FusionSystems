import re, os, glob
from collections import defaultdict, Counter
import os
REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../../.."))  # the top directory of the repository
D = os.path.join(REPO, 'computations/order39'); os.chdir(D)
text = re.sub(r'#.*', '', open('data/grps39_class_matrix.g').read())
cm = eval(re.search(r'GRPS39_CLASS_MATRIX\s*:=\s*(\[.*?\]);', text, re.S).group(1).replace('\n', ' '))
par = cm[3][2]; cnt = {(o, i): c for o, i, c in par}
inU = set()
for l in open('data/stage1a/r4c3_units.txt'):
    w = l.strip().split(';')
    if w[0].isdigit() and 448 <= int(w[0]) <= 670:
        for x in w[3].split(','):
            pi, r = x.split(':'); o, i, c = par[int(pi) - 1]
            a, b = (r.split('-') + r.split('-'))[:2]
            inU.add((o, i))
plist = [int(x) for x in open('validation/c3p3/parents3_r4c3_C.txt') if x.strip()]
print('parents in units 448-670:', len(inU), Counter(o for o, i in inU), '| list', len(plist), 'distinct', len(set(plist)))
print('list == parents of units 448-670:', {(6561, p) for p in plist} == inU)
T = {}
for l in open('data/helpers/c3p3.txt'):
    w = l.split()
    if len(w) == 5 and w[0] == 'T': T[int(w[1])] = (int(w[2]), int(w[3]))
ok = 0; bad = []; res = {}; viaT = 0
for p in set(plist):
    c = cnt[(6561, p)]
    f = 'validation/c3p3/enum3x_6561_%d.log' % p
    t = open(f).read() if os.path.exists(f) else ''
    m = re.search(r'COUNT OK: all \d+ nodes, (\d+) orbits, expected (\d+)', t)
    if m:
        if int(m.group(1)) != c or int(m.group(2)) != c: bad.append((p, 'count', m.group(1), c))
        rf = 'validation/c3p3/res3x_6561_%d.txt' % p
        res[p] = [l for l in open(rf).read().splitlines() if l.strip()] if os.path.exists(rf) else []
        ok += 1
    elif p in T:
        if T[p][0] != c: bad.append((p, 'T count', T[p][0], c))
        res[p] = T[p][1]; viaT += 1
    else: bad.append((p, 'no COUNT OK and no T record'))
print('parents with COUNT OK here', ok, 'by helper record', viaT, 'problems', len(bad), bad[:10])
n = sum(cnt[(6561, p)] for p in set(plist))
nres = sum(r if isinstance(r, int) else len(r) for r in res.values())
print('groups of these parents', n, '| residual', nres)
print('T residual > 0 without a residual file here:', [p for p, r in res.items() if isinstance(r, int) and r > 0][:10])
f = [p for p, r in res.items() if not isinstance(r, int) and r][0]
print('example residual', f, res[f][:2])
import json; json.dump({str(p): (r if isinstance(r, int) else len(r)) for p, r in res.items()}, open('<scratch>/audit_r4c3/c3p3_res.json', 'w'))
