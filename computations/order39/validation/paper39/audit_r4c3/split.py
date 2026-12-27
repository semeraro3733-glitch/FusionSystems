import re, os, glob, gzip, json
from collections import Counter, defaultdict
import os
REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../../.."))  # the top directory of the repository
D = os.path.join(REPO, 'computations/order39'); os.chdir(D)
text = re.sub(r'#.*', '', open('data/grps39_class_matrix.g').read())
cm = eval(re.search(r'GRPS39_CLASS_MATRIX\s*:=\s*(\[.*?\]);', text, re.S).group(1).replace('\n', ' '))
r4 = {(o, i) for o, i, c in cm[3][2]}
def lst(x):
    out = []
    for y in ([] if x in ('-', '') else x.split(',')):
        if '-' in y: a, b = y.split('-'); out += range(int(a), int(b) + 1)
        else: out.append(int(y))
    return out
def recs(fam):
    r = defaultdict(dict); I = []
    f = 'data/helpers/%s.txt' % fam
    if os.path.exists(f):
        for l in open(f):
            w = l.split()
            if w and w[0] in 'ABS': r[w[0]][int(w[1])] = w
            elif w and w[0] == 'I': I.append(w)
    return r, I
def groups_q(udir):
    g = {}
    for f in glob.glob(udir + '/u*.txt.gz'):
        u = int(re.search(r'u(\d+)\.txt\.gz$', f).group(1))
        with gzip.open(f, 'rt') as h: g[u] = [int(l.split()[0]) for l in h if l.strip()]
    return g
def groups_man(man, keep):
    g = {}; par = {}
    for l in open(man):
        w = l.strip().split(';')
        if not w[0].isdigit(): continue
        u, p, a, b, off = map(int, w[:5]); par[u] = p
        if keep(p): g[u] = [off + i for i in range(a, b + 1)]
    return g, par
def audit(fam, g):
    R, I = recs(fam); allg = [x for L in g.values() for x in L]
    if len(allg) != len(set(allg)): print('  duplicate group numbers!')
    st = {}; noA = []; srcA = Counter()
    for u, L in g.items():
        f = 'data/stage1a/%s/u%d.txt.gz' % (fam, u)
        if os.path.exists(f):
            with gzip.open(f, 'rt') as h:
                for l in h:
                    w = l.split(';'); st[int(w[0])] = w[1]
            srcA['file'] += 1
        elif u in R['A']:
            w = R['A'][u]; sv = set(lst(w[6]) if len(w) > 6 else [])
            if int(w[2]) != len(L) or len(sv) != int(w[3]) or int(w[4]) or not sv <= set(L): print('  A record problem unit', u, w[:5])
            for x in L: st[x] = 'survive' if x in sv else 'reject'
            srcA['helper'] += 1
        else: noA.append(u)
    rf = 'data/stage1a/%s_reruns.txt' % fam
    if os.path.exists(rf):
        for l in open(rf):
            w = l.split(';')
            if w[0].isdigit() and w[1] in ('survive', 'reject'): st[int(w[0])] = w[1]
    miss = [x for x in allg if st.get(x) not in ('survive', 'reject')]
    s1 = [x for x in allg if st.get(x) == 'survive']
    print('  Stage 1a: %d groups, units %s, units without result %s, groups without result %d, survive %d' % (len(allg), dict(srcA), noA, len(miss), len(s1)))
    b = {}; src = Counter()
    for l in open('data/stage1b/%s.txt' % fam):
        w = l.split(';')
        if w[0].isdigit() and w[1] in ('survive', 'reject'): b[int(w[0])] = (w[1], 'line')
    for u, w in R['B'].items():
        if u not in g: continue
        s = lst(w[4]) if len(w) > 4 and w[4] not in ('all',) else None
        for x in g[u]:
            if st.get(x) == 'survive' and x not in b:
                b[x] = ('survive' if (s is None or x in s) else 'reject', 'helper')
    lf = 'data/stage1b/%s_lost15dec.txt' % fam
    if os.path.exists(lf):
        for l in open(lf):
            w = l.split(';')
            if w[0].isdigit() and int(w[0]) not in b: b[int(w[0])] = (w[1], 'inferred')
    nob = [x for x in s1 if x not in b]
    for x in s1:
        if x in b: src[b[x][1]] += 1
    s2 = [x for x in s1 if x in b and b[x][0] == 'survive']
    print('  Stage 1b: %d of %d survivors have a result (%s), missing %d %s; survive %d' % (len(s1) - len(nob), len(s1), dict(src), len(nob), nob[:5], len(s2)))
    S = {}
    for u, w in R['S'].items():
        for p in w[2].split(','):
            a, k = p.split(':'); S[a] = int(k)
    inc = {}; k = {}; missing = []; srcS = Counter()
    for x in s2:
        f = 'logs/stage2_%s.%d_result.log' % (fam, x)
        if os.path.exists(f):
            t = open(f).read().strip()
            if t.endswith(';INCOMPLETE'): inc[x] = 'log'
            k[x] = int(t.split(';')[1]); srcS['log'] += 1
        elif str(x) in S: k[x] = S[str(x)]; srcS['S'] += 1
        elif any(w[1] == str(x) for w in I): inc[x] = 'I record'
        else: missing.append(x)
    print('  Stage 2: %d of %d have a result (%s), missing %d %s, INCOMPLETE %s; systems %d on %d groups' % (len(k), len(s2), dict(srcS), len(missing), missing[:5], inc, sum(k.values()), sum(1 for v in k.values() if v)))
    return {x: v for x, v in k.items() if v}

# class matrix: cm[rank-1][class-1] = list of [order of parent, number, count]
where = {}
for r in range(len(cm)):
    for c in range(len(cm[r])):
        e = cm[r][c]
        if isinstance(e, list):
            for t in e:
                if isinstance(t, list) and len(t) == 3: where[(t[0], t[1])] = (r + 1, c + 1)
tot = {}
for r, c in ((3, 3), (4, 3), (5, 3)):
    g, par = groups_man('validation/c3gen/units9s_manifest.txt', lambda p: where.get((2187, p)) == (r, c))
    if g:
        print('p9: parents of order 3^7 in r%dc%d: %d units, %d parents, %d groups' % (r, c, len(g), len(set(par[u] for u in g)), sum(map(len, g.values()))))
        audit('p9', g)
    g, par = groups_man('validation/c3p3/units3s_manifest.txt', lambda p: where.get((6561, p)) == (r, c))
    if g:
        print('p3: parents of order 3^8 in r%dc%d: %d units, %d parents, %d groups' % (r, c, len(g), len(set(par[u] for u in g)), sum(map(len, g.values()))))
        audit('p3', g)
g, par = groups_man('validation/c3gen/units9s_manifest.txt', lambda p: (2187, p) not in where)
print('p9 units of parents not in the matrix:', len(g))
