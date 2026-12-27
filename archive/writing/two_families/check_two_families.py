#!/usr/bin/env python3
"""Checks of the formulas and numbers in two_families.tex.  Pure Python, no other program is needed (about 30 seconds).
usage: python3 -I check_two_families.py
 1  Lemma 2.4: |beta(K)| for all (b,e), q = 9, 25, 27, 49
 2  Section 2: Jacobi identity in L_b, the derivations delta_w (Lemma 2.2), the torus (Lemma 2.5) and the isomorphisms of Proposition 2.6, on random elements
 3  Theorem 2.7: S_b(25) by an exhaustive search over the linear maps, the groups W_u for p = 3, the number of classes of parameters, Corollary 2.8
 4  Section 6: the groups Theta with the condition of Theorem 3.4(4) for the 54 groups of order 3^10 (compared with ../order3_10/results.txt) and for S_b(25)
 5  Section 5: the numbers in Steps 2 and 4"""
import random, itertools, os, re, sys
from math import gcd
rs = random.Random(5); bad = []
def check(ok, text): print(("ok    " if ok else "FAIL  ")+text, flush=True); ok or bad.append(text)
class Field:                                             # elements: numbers 0..q-1, digits in base p; poly = coefficients of x^a
    def __init__(F, p, poly):
        a = len(poly); q = p**a; F.p, F.a, F.q = p, a, q; dig = [[n//p**i % p for i in range(a)] for n in range(q)]; num = lambda v: sum(c*p**i for i, c in enumerate(v))
        F.add = [[num([(x+y) % p for x, y in zip(u, v)]) for v in dig] for u in dig]; F.neg = [num([-x % p for x in u]) for u in dig]
        def times_x(v): c = v[-1]; w = [0]+v[:-1]; return [(w[i]+c*poly[i]) % p for i in range(a)]
        sh = [];
        for u in dig:
            l = [u];
            for i in range(a-1): l.append(times_x(l[-1]))
            sh.append(l)
        F.mul = [[num([sum(v[i]*sh[x][i][k] for i in range(a)) % p for k in range(a)]) for v in dig] for x in range(q)]
        assert all(sorted(F.mul[x]) == list(range(q)) for x in range(1, q))
        F.inv = [0]+[F.mul[x].index(1) for x in range(1, q)]; F.frob = [F.pow(x, p) for x in range(q)]; F.rho = [F.frob.index(x) for x in range(q)]; F.rho2 = [F.rho[x] for x in F.rho]
        F.gen = next(g for g in range(2, q) if all(F.pow(g, (q-1)//r) != 1 for r in range(2, q) if (q-1) % r == 0))
    def pow(F, x, n): r = 1; [r := F.mul[r][x] for _ in range(n)]; return r
    def s(F, *l):
        r = 0
        for x in l: r = F.add[r][x]
        return r
    def m(F, *l):
        r = 1
        for x in l: r = F.mul[r][x]
        return r
    def phi(F, x, j):
        for _ in range(j): x = F.frob[x]
        return x
    def beta(F, b, e): return [F.add[F.mul[b][F.rho2[r]]][F.neg[F.mul[e][F.rho[r]]]] for r in range(F.q)]
    def rnd(F): return rs.randrange(F.q)
K = {9: Field(3, [1, 1]), 25: Field(5, [3, 1]), 27: Field(3, [2, 1, 0]), 49: Field(7, [4, 1])}
# ---------------------------------------------------------------------- 1
for q, F in K.items():
    p = F.p; pw = {F.pow(x, p-1) for x in range(1, q)}
    check(all(len(set(F.beta(b, e))) == (q//p if b and e and F.mul[b][F.inv[e]] in pw else q) for b in range(q) for e in range(q) if b or e), f"Lemma 2.4 for all (b,e), q = {q}")
# ---------------------------------------------------------------------- 2  elements of the Lie rings: tuples ( v, x_1, ..., x_m ) for L_b and ( v, x_1, ..., x_{p-1}, z ) for A
def brII(F, b):
    p = F.p; m = p-2
    def br(f, g):
        r = [0]*(m+1)
        for i in range(1, m): r[i] = F.s(F.mul[f[0]][g[i+1]], F.neg[F.mul[g[0]][f[i+1]]])
        for i in range(2, p-1):
            c = F.m(b, F.rho[F.mul[f[i]][g[p-i]]]); r[1] = F.add[r[1]][F.neg[c] if i % 2 else c]
        return tuple(r)
    return br
def brA(F):
    p = F.p
    def br(f, g):
        r = [0]*(p+1)
        for i in range(1, p-1): r[i] = F.s(F.mul[f[0]][g[i+1]], F.neg[F.mul[g[0]][f[i+1]]])
        return tuple(r)
    return br
def delta(F, b, e):
    p = F.p; be = F.beta(b, e)
    def d(w, f):
        r = [0]*(p+1); r[p-1] = F.mul[f[0]][w]; r[p] = be[F.mul[F.pow(f[0], p)][w]]
        r[1] = F.s(r[1], F.m(b, F.rho[f[p-1]], F.rho2[w]), F.mul[f[p]][F.rho[w]]); return tuple(r)
    return d
plus = lambda F, f, g: tuple(F.add[x][y] for x, y in zip(f, g))
for q, F in K.items():
    p = F.p; ok1 = ok2 = ok3 = ok4 = ok5 = True
    for _ in range(300):
        b, e, c = F.rnd(), F.rnd(), F.rnd(); w, w1 = F.rnd(), F.rnd(); al, ga, ka = (rs.randrange(1, q) for _ in range(3)); j = rs.randrange(F.a); ph = lambda x: F.phi(x, j)
        if p >= 5:
            br = brII(F, b); f, g, h = (tuple(F.rnd() for _ in range(p-1)) for _ in range(3))
            ok1 &= set(plus(F, plus(F, br(br(f, g), h), br(br(g, h), f)), br(br(h, f), g))) == {0}
            b1 = F.m(ph(b), F.pow(al, p-3), F.pow(F.inv[F.rho[al]], p-4) if p > 4 else 1, ga, F.inv[F.rho[ga]], F.inv[F.rho[ga]]); br1 = brII(F, b1)
            psi = lambda f: (F.mul[al][ph(f[0])],)+tuple(F.m(F.pow(al, p-2-i), ga, ph(f[i])) for i in range(1, p-1))
            ok5 &= psi(br(f, g)) == br1(psi(f), psi(g)); lam = lambda f: (F.mul[F.inv[ka]][f[0]],)+tuple(F.mul[F.pow(ka, i)][f[i]] for i in range(1, p-1)); ok4 &= lam(br(f, g)) == br(lam(f), lam(g))
        br, d = brA(F), delta(F, b, e); f, g, h = (tuple(F.rnd() for _ in range(p+1)) for _ in range(3))
        ok1 &= set(plus(F, plus(F, br(br(f, g), h), br(br(g, h), f)), br(br(h, f), g))) == {0}
        ok2 &= d(w, br(f, g)) == plus(F, br(d(w, f), g), br(f, d(w, g))) and plus(F, d(w, f), d(w1, f)) == d(F.add[w][w1], f)
        dd = d(w1, d(w, f)); ok3 &= dd == d(w, d(w1, f)) and set(dd[:1]+dd[2:]) == {0} and set(d(w, dd)) == {0}
        mu = F.m(F.pow(al, p-1), ga, F.inv[F.rho[ga]]); b1, e1 = F.m(mu, ph(b), F.inv[F.rho[al]], F.inv[F.rho2[ga]]), F.m(mu, ph(e), F.inv[al], F.inv[F.rho[ga]]); d1 = delta(F, b1, e1)
        def mk(al, ga, mu, ph): return lambda f: (F.mul[al][ph(f[0])],)+tuple(F.m(F.pow(al, p-i), ga, ph(f[i])) for i in range(1, p))+(F.mul[mu][ph(f[p])],)
        psi = mk(al, ga, mu, ph); ok5 &= psi(br(f, g)) == br(psi(f), psi(g)) and psi(d(w, f)) == d1(F.mul[ga][ph(w)], psi(f)) and F.m(F.pow(al, p-1), ga, ph(F.mul[c][F.rho[w]])) == F.m(mu, ph(c), F.rho[F.mul[ga][ph(w)]])
        kp = F.pow(ka, p); lam = mk(F.inv[ka], kp, 1, lambda x: x); ok4 &= lam(d(w, f)) == d(F.mul[kp][w], lam(f)) and F.m(F.pow(F.inv[ka], p-1), kp) == ka
    check(ok1, f"Jacobi identity, q = {q}"); check(ok2 and ok3, f"Lemma 2.2 (1), (2), q = {q}"); check(ok4, f"Lemma 2.5, q = {q}"); check(ok5, f"Proposition 2.6, q = {q}")
# ---------------------------------------------------------------------- 3
F = K[25]; cubes = {F.pow(x, 3) for x in range(1, 25)}; A, M, N, r1 = F.add, F.mul, F.neg, F.rho; res = {}
basis = [1, 5]                                           # additive basis of GF(25)
for b in (0, 1, F.gen):
    found = set()
    for k1, k2, k3, k4 in itertools.product(range(25), repeat=4):
        D = A[M[k1][k4]][N[M[k2][k3]]]
        if D == 0: continue
        for b1 in range(25):
            h = lambda r: A[M[M[k1][D]][r]][N[M[b1][r1[M[M[k3][D]][r]]]]]     # (2.5) for (s,w) = (1,0)
            if all(h(N[M[b][r1[t]]]) == A[M[M[k2][D]][t]][N[M[b1][r1[M[M[k4][D]][t]]]]] for t in basis) and all(h(A[M[s][t]][N[M[b][r1[M[t][w]]]]]) == A[M[A[M[k1][s]][M[k2][w]]][M[D][t]]][N[M[b1][r1[M[M[D][t]][A[M[k3][s]][M[k4][w]]]]]]] for s, w, t in [(1, 1, 1), (5, 1, 5), (7, 11, 13)]): found.add(b1)
    res[b] = found
check(res[0] == {0} and all(res[b] == {M[b][c] for c in cubes} for b in (1, F.gen)), "S_b(25): the parameters b' obtained from linear maps are those of b(K^x)^3")
check({min(M[F.phi(b, j)][c] for c in cubes for j in (0, 1)) for b in range(1, 25)}.__len__() == 2, "S_b(25), b <> 0: two isomorphism classes")
def gamma(F, Y, b, e, c):                                # all ( alpha, gamma, j ) which fix the parameters, as in Proposition 2.6(2); also mu
    p = F.p; r = []
    for al in range(1, F.q):
        for ga in range(1, F.q):
            mu = F.m(F.pow(al, p-1), ga, F.inv[F.rho[ga]])
            for j in range(F.a):
                if F.m(mu, F.phi(b, j), F.inv[F.rho[al]], F.inv[F.rho2[ga]]) == b and F.m(mu, F.phi(e, j), F.inv[al], F.inv[F.rho[ga]]) == e and F.mul[mu][F.phi(c, j)] == c and {F.mul[mu][F.phi(y, j)] for y in Y} == set(Y): r.append((al, ga, j))
    return r
def act(F, g, x): al, ga, j = g; mu = F.m(F.pow(al, F.p-1), ga, F.inv[F.rho[ga]]); b, e, c = x; return (F.m(mu, F.phi(b, j), F.inv[F.rho[al]], F.inv[F.rho2[ga]]), F.m(mu, F.phi(e, j), F.inv[al], F.inv[F.rho[ga]]), F.mul[mu][F.phi(c, j)])
def orbits(F, X):
    X = set(X); out = []; gens = [(F.gen, 1, 0), (1, F.gen, 0), (1, 1, 1)]
    while X:
        x = min(X); orb = {x}; st = [x]
        while st:
            y = st.pop()
            for g in gens:
                z = act(F, g, y)
                if z not in orb: orb.add(z); st.append(z)
        X -= orb; out.append(orb)
    return out
orb9 = None
for q in (9, 27):
    F = K[q]; size = {(b, e): len(set(F.beta(b, e))) for b in range(q) for e in range(q)}; O = orbits(F, itertools.product(range(q), repeat=3)); cnt = {}
    for o in O: k = size[min(o)[:2]]; cnt[k] = cnt.get(k, 0)+1
    if q == 9: orb9 = O; check(cnt == {1: 3, 3: 21, 9: 30}, "q = 9: 54 = 3 + 21 + 30 classes of parameters (b,e,c)")
    check(cnt[q] > q*q/(2*F.a) and sum(v == q for v in size.values()) == (q-1)*(q+3)//2, f"Corollary 2.8 for q = {q}: {cnt[q]} classes with beta(K) = K")
    ok = True
    for b, e in ([k for k in size if k != (0, 0)] if q == 9 else rs.sample([k for k in size if k != (0, 0)], 20)):
        Bi = sorted(set(F.beta(b, e)))
        for Y in ([Bi] if len(Bi) == q else [Bi, list(range(q))]):
            cl = {}
            for t in range(q):
                for y in Y:
                    if (t, y) != (0, 0): cl.setdefault(tuple(F.mul[F.inv[t]][F.add[F.m(b, F.rho[t], F.rho2[w])][F.mul[y][F.rho[w]]]] for w in range(q)) if t else "K x 0", []).append((t, y))
            ok &= all(len(l) == (len(Y)-1 if W == "K x 0" else 2 if b else q-1) for W, l in cl.items())
    check(ok, f"p = 3, proof of Theorem 2.7: number of the u with the same W_u, q = {q}")
# ---------------------------------------------------------------------- 4  classes of the groups Theta: subgroups of Gamma which contain Lambda
def thetas(F, Ga, La):
    mult = lambda g, h: (F.mul[g[0]][F.phi(h[0], g[2])], F.mul[g[1]][F.phi(h[1], g[2])], (g[2]+h[2]) % F.a); La = frozenset(La)
    cos = {g: frozenset(mult(g, l) for l in La) for g in Ga}; Q = sorted(set(cos.values()), key=min); idx = {g: Q.index(c) for g, c in cos.items()}; n = len(Q); T = [[idx[mult(min(x), min(y))] for y in Q] for x in Q]; one = idx[(1, 1, 0)]; inv = [r.index(one) for r in T]
    def gen(S):
        S = set(S) | {one}
        while True:
            N = {T[x][y] for x in S for y in S}
            if N <= S: return frozenset(S)
            S |= N
    subs = {gen([])}; new = set(subs)
    while new: new = {gen(H | {x}) for H in new for x in range(n) if x not in H}-subs; subs |= new
    out = []
    while subs:
        H = next(iter(subs)); subs -= {frozenset(T[T[x][h]][inv[x]] for h in H) for x in range(n)}; out.append([g for i in H for g in Q[i]])
    return out
F = K[9]; name = lambda x: '0' if x == 0 else 'w%d' % next(i for i in range(8) if F.pow(3, i) == x)   # 3 = the class of x: x^2 = x + 1, the element w of ../order3_10/model.g
file = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'order3_10', 'results.txt'); R = {}
for l in open(file):
    m = re.match(r'T_(\w+)_(\w+)_(\w+)\b(.*)', l.strip())
    if m: R[m.group(1, 2, 3)] = sorted(map(int, re.findall(r'Out_F\(S\)\| = (\d+)', m.group(4))))
tot = 0; ok = len(R) == 54; ngr = 0; La = [(F.inv[k], F.pow(k, 3), 0) for k in range(1, 9)]
val = lambda s: 0 if s == '0' else F.pow(3, int(s[1:]))
seen = set()
for (n1, n2, n3), sizes in R.items():                    # the group T_b1_b2_c is T(K;b,e,c) with b = b1, e = -b2
    b, e, c = val(n1), F.neg[val(n2)], val(n3); seen.add(next(i for i, o in enumerate(orb9) if (b, e, c) in o)); Ga = gamma(F, range(9), b, e, c); Bi = set(F.beta(b, e)); pred = []
    for Th in thetas(F, Ga, La):
        X = set(Bi) | {0}
        for al, ga, j in Th:
            mu = F.m(al, al, ga, F.inv[F.rho[ga]])
            for y in range(9): X.add(F.add[F.mul[mu][F.phi(y, j)]][F.neg[y]])
        while True:
            Nw = {F.add[x][y] for x in X for y in X}
            if Nw <= X: break
            X |= Nw
        if len(X) == 9: pred.append(len(Th))
    ok &= sorted(pred) == sizes; tot += len(sizes); ngr += bool(sizes)
check(ok and len(seen) == 54, f"order 3^10: for all 54 groups the computed fusion systems agree with the groups Theta of Theorem 3.4(4)"); check((tot, ngr) == (44, 34), f"order 3^10: {tot} fusion systems on {ngr} groups")
F = K[25]; La = [(F.inv[k], F.pow(k, 3), 0) for k in range(1, 25)]; exp = {0: [24, 48, 48, 72, 96, 96, 96, 144, 144, 192, 192, 192, 288, 288, 288, 384, 576, 576, 576, 1152], 1: [24, 48, 72, 144], F.gen: [24, 72]}
for b in exp:
    Ga = [(al, ga, j) for al in range(1, 25) for ga in range(1, 25) for j in (0, 1) if F.m(F.phi(b, j), al, al, F.inv[F.rho[al]], ga, F.inv[F.rho[ga]], F.inv[F.rho[ga]]) == b]
    check(sorted(map(len, thetas(F, Ga, La))) == exp[b], f"S_b(25), b = {'0' if b == 0 else '1' if b == 1 else 'omega'}: {len(exp[b])} groups Theta")
# ---------------------------------------------------------------------- 5
def vp(n, p):
    k = 0
    while n % p == 0: n //= p; k += 1
    return k
e7 = [2, 6, 8, 10, 12, 14, 18]; e8 = [2, 8, 12, 14, 18, 20, 24, 30]
check(min(sum(vp(r**d-1, 3) for d in e7) for r in (2, 4, 5, 7, 8, 11, 13, 16, 17, 19)) == 11 and min(sum(vp(r**d-1, 3) for d in e8) for r in (2, 4, 5, 7, 8, 11, 13, 16, 17, 19)) == 13, "Step 4: 3-parts of |E_7(r)| and |E_8(r)|: at least 3^11 and 3^13")
check(all((p**a-2)*(p-1)+p**a-1 > a*(p+2)*(p-1) for p in (3, 5, 7, 11, 13, 17, 19, 23) for a in range(2, 9)), "Step 4: q-2+(q-1)/(p-1) > a(p+2)")
spor = {'M11': (2, 1), 'M12': (3, 1), 'M22': (2, 1), 'M23': (2, 1), 'M24': (3, 1), 'J1': (1, 1), 'J2': (3, 2), 'J3': (5, 1), 'J4': (3, 1), 'HS': (2, 3), 'McL': (6, 3), 'He': (3, 2), 'Ru': (3, 3), 'Suz': (7, 2), "O'N": (4, 1), 'Co3': (7, 3), 'Co2': (6, 3), 'Co1': (9, 4), 'Fi22': (9, 2), 'Fi23': (13, 2), "Fi24'": (16, 2), 'HN': (6, 6), 'Ly': (7, 6), 'Th': (10, 3), 'B': (13, 6), 'M': (20, 9), 'Tits': (3, 2)}   # exponents of 3 and 5
check({g for g, v in spor.items() if v[0] >= 8} == {'Fi22', 'Co1', 'Th', 'Fi23', 'B', "Fi24'", 'M'} and {g for g, v in spor.items() if v[1] >= 8} == {'M'}, "Step 2: the sporadic groups with |L|_3 >= 3^8 and with |L|_5 >= 5^8")
sub = {'Fi22': 7+2, 'Co1': 5+4, 'Fi23': 9+3+1, 'B': 9+4, "Fi24'": 11+5, 'M': 13+7}      # 3^{1+6}..3^2; 3^{1+4}.U_4(2); 3^{1+8}..3^{1+2}..S_4; 3^{1+8}..U_4(2); 3^{1+10}:U_5(2); 3^{1+12}.Suz; |U_4(2)|_3 = 3^4, |U_5(2)|_3 = 3^5, |Suz|_3 = 3^7
check(all(spor[g][0] == k for g, k in sub.items()), "Step 2: the 3-local subgroups contain a Sylow 3-subgroup")
print("ALL CHECKS PASSED" if not bad else "FAILED: "+"; ".join(bad)); sys.exit(bool(bad))
