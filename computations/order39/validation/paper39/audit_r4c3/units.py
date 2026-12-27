import re, os, glob
from collections import defaultdict, Counter
import os
REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../../.."))  # the top directory of the repository
D = os.path.join(REPO, 'computations/order39')
os.chdir(D)
text = re.sub(r'#.*', '', open('data/grps39_class_matrix.g').read())
cm = eval(re.search(r'GRPS39_CLASS_MATRIX\s*:=\s*(\[.*?\]);', text, re.S).group(1).replace('\n', ' '))
par = cm[3][2]
units = {}; rng = defaultdict(list)
for l in open('data/stage1a/r4c3_units.txt'):
    w = l.strip().split(';')
    if not w[0].isdigit(): continue
    u = int(w[0]); units[u] = (int(w[1]), int(w[2]), [])
    for x in w[3].split(','):
        pi, r = x.split(':'); pi = int(pi) - 1
        a, b = (r.split('-') + r.split('-'))[:2]
        rng[pi].append((int(a), int(b), u)); units[u][2].append(pi)
# each parent's ranges partition 1..count
bad = 0
for pi, L in rng.items():
    L.sort(); nxt = 1
    for a, b, u in L:
        if a != nxt: bad += 1; print('range gap/overlap', par[pi], a, nxt, u)
        nxt = b + 1
    if nxt != par[pi][2] + 1: bad += 1; print('range end', par[pi], nxt)
print('parents with bad ranges:', bad)
# unit counts match their ranges
print('unit count mismatches:', sum(1 for u, (f, n, ps) in units.items() if n != sum(b - a + 1 for pi in set(ps) for a, b, v in rng[pi] if v == u)))
A = defaultdict(list); B = defaultdict(list); S = defaultdict(list); I = []
for l in open('data/helpers/r4c3.txt'):
    w = l.split()
    if not w: continue
    if w[0] == 'A': A[int(w[1])].append(w)
    elif w[0] == 'B': B[int(w[1])].append(w)
    elif w[0] == 'S': S[int(w[1])].append(w)
    elif w[0] == 'I': I.append(w)
def lst(x): return [] if x in ('-', '') else [int(y) for y in x.split(',')]
c3 = [u for u in units if 448 <= u <= 670]
st1 = [u for u in units if not 448 <= u <= 670]
miss = [u for u in st1 if u not in A]
print('units outside 448-670:', len(st1), 'groups', sum(units[u][1] for u in st1), '; without A record:', miss[:10])
nA = sv = 0; prob = []; s1b = 0; s2 = {}; nob = []; noS = []
for u in st1:
    if u not in A: continue
    w = A[u][-1]; n, ns, ne = int(w[2]), int(w[3]), int(w[4]); surv = lst(w[6]) if len(w) > 6 else []
    if n != units[u][1]: prob.append((u, 'n', n, units[u][1]))
    if ne: prob.append((u, 'errors', ne))
    if len(surv) != ns: prob.append((u, 'survlist', len(surv), ns))
    first = units[u][0]
    if any(not first <= g < first + n for g in surv): prob.append((u, 'survivor outside unit range'))
    nA += n; sv += ns
    if ns:
        if u not in B: nob.append(u); continue
        b = B[u][-1]; nb = int(b[2]); s1 = b[4] if len(b) > 4 else '-'
        if nb != ns: prob.append((u, 'B count', nb, ns))
        s1 = surv if s1 == 'all' else lst(s1)
        if not set(s1) <= set(surv): prob.append((u, 'B survivors not subset'))
        s1b += len(s1)
        if s1:
            if u not in S: noS.append((u, s1)); continue
            got = {}
            for x in S[u][-1][2].split(','):
                g, k = x.split(':'); got[g] = int(k)
            if 'all' in got: got = {str(g): got['all'] for g in s1}
            if set(map(int, got)) != set(s1): prob.append((u, 'S groups differ', sorted(set(s1) - set(map(int, got)))[:5]))
            for g, k in got.items(): s2[int(g)] = k
print('A records outside 448-670: groups', nA, 'survivors', sv)
print('units with survivors but no B:', nob, '| units with 1b survivors but no S:', noS)
print('1b survivors', s1b, '| Stage 2 results', len(s2), 'systems', sum(s2.values()))
print('I records:', I)
print('problems:', len(prob), prob[:20])
print('A records in 448-670:', sorted((u, A[u][-1][2]) for u in A if 448 <= u <= 670))
for g in ('246994975', '246995025'):
    f = 'logs/stage2_r4c3.%s_result.log' % g
    print(g, 'result log:', open(f).read().strip()[:120] if os.path.exists(f) else None, '| in S records:', s2.get(int(g)))
