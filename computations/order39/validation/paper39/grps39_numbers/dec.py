# Decode codes of pc groups of order 3^9 (GAP's CodePcGroup) and compute cheap isomorphism invariants of the groups with
# parent of order 3^7 (generators g1..g5 | g6, g7 | g8, g9, elementary abelian layers), by linear algebra over F_3.
import sys
L = 9
def decode(code):
    ll = L * (L + 1) // 2 - 1            # 44 bits
    n = code
    bits = n & ((1 << ll) - 1); n >>= ll
    uc = [(bits >> i) & 1 for i in range(ll)]
    words = []
    for _ in range(sum(uc)):
        m = n % 19683; n //= 19683
        t = [0] * 9
        for k in range(8, -1, -1): t[k] = m % 3; m //= 3
        words.append(tuple(t))
    pw = {}; cm = {}; z = 0
    for i in range(L - 1):
        if uc[i]: pw[i] = words[z]; z += 1
    z2 = L - 1
    for i in range(L):
        for j in range(i + 1, L):
            if uc[z2]: cm[(j, i)] = words[z]; z += 1
            z2 += 1
    return pw, cm            # g_i^3 = word, [g_j, g_i] = word  (0-based, j > i)
Z9 = (0,) * 9
def rank2(vs):               # rank of a list of vectors of F_3^2
    vs = [v for v in vs if v != (0, 0)]
    if not vs: return 0
    a = vs[0]
    for b in vs[1:]:
        if (a[0] * b[1] - a[1] * b[0]) % 3: return 2
    return 1
def cheap(code):
    pw, cm = decode(code)
    # layers: check the shape 5 | 2 | 2
    A = [[cm.get((w, i), Z9)[7:9] for i in range(5)] for w in (5, 6)]
    for w in (5, 6):
        for i in range(5):
            assert cm.get((w, i), Z9)[:7] == (0,) * 7
    C = [pw.get(w, Z9)[7:9] for w in (5, 6)]
    pts = []
    for c in ((1, 0), (0, 1), (1, 1), (1, 2)):
        im = [tuple((c[0] * A[0][i][k] + c[1] * A[1][i][k]) % 3 for k in (0, 1)) for i in range(5)]
        cu = tuple((c[0] * C[0][k] + c[1] * C[1][k]) % 3 for k in (0, 1))
        r = rank2(im)
        pts.append((r, 0 if cu == (0, 0) else (1 if rank2(im + [cu]) == r else 2)))
    # rank of V -> Hom(W, P_3): 5 - dim C_V(W)
    M = [list(A[0][i]) + list(A[1][i]) for i in range(5)]
    rk = 0
    for c in range(4):
        p = next((r for r in range(rk, 5) if M[r][c]), None)
        if p is None: continue
        M[rk], M[p] = M[p], M[rk]
        iv = M[rk][c]; M[rk] = [(x * iv) % 3 for x in M[rk]]
        for r in range(5):
            if r != rk and M[r][c]: f = M[r][c]; M[r] = [(x - f * y) % 3 for x, y in zip(M[r], M[rk])]
        rk += 1
    allim = [A[w][i] for w in (0, 1) for i in range(5)]
    return (tuple(sorted(pts)), rk, rank2(allim), rank2(C))
