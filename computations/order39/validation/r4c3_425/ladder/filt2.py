# Prototype filter for the descendants of 729#425 (parameters P[0..12] as in param425.g), frequency simulation.
import random, sys, itertools
Z0 = (0, 0, 0)
def add(u, v): return ((u[0]+v[0]) % 3, (u[1]+v[1]) % 3, (u[2]+v[2]) % 3)
def sm(k, u): return ((k*u[0]) % 3, (k*u[1]) % 3, (k*u[2]) % 3)
def lin(cs, vs):
    r0 = r1 = r2 = 0
    for k, v in zip(cs, vs):
        if k:
            r0 += k*v[0]; r1 += k*v[1]; r2 += k*v[2]
    return (r0 % 3, r1 % 3, r2 % 3)
def span(vs):
    S = {Z0}
    for v in vs:
        if v in S: continue
        S = S | {add(s, sm(k, v)) for s in S for k in (1, 2)}
    return frozenset(S)
def dim(S): return {1: 0, 3: 1, 9: 2, 27: 3}[len(S)]
def rank(vs): return dim(span(vs))
F3 = range(3)
V3 = [(i, j, k) for i in F3 for j in F3 for k in F3]
NZ3 = [v for v in V3 if v != Z0]
LINES3 = [v for v in NZ3 if v[[i for i in range(3) if v[i]][0]] == 1]
LINESB = [(1, 0), (0, 1), (1, 1), (1, 2)]
COMP = {(1, 0): (0, 1), (0, 1): (1, 0), (1, 1): (0, 1), (1, 2): (0, 1)}
def addB(u, v): return ((u[0]+v[0]) % 3, (u[1]+v[1]) % 3)
def smB(k, u): return ((k*u[0]) % 3, (k*u[1]) % 3)

class G425:
    def __init__(s, P):
        s.P = P
        s.tb, s.tc, s.sbb, s.sbc, s.scc, s.w, s.ga, s.gb, s.gc, s.ka, s.kb, s.kc, s.ky = P
    def tau(s, u): return lin(u, (s.tb, s.tc))
    def sigma(s, u, v): return lin((u[0]*v[0], u[0]*v[1]+u[1]*v[0], u[1]*v[1]), (s.sbb, s.sbc, s.scc))
    def gamma(s, t): return lin(t[:3], (s.ga, s.gb, s.gc))      # t = (alpha, beta, gamma, delta)
    def beta(s, u, t): return add(sm(t[0], s.tau(u)), s.sigma(u, (t[1], t[2])))
    def N(s, t): return (s.gamma(t), s.beta((1, 0), t), s.beta((0, 1), t))   # images of ybar, z_b, z_c
    def kappa(s, t):
        al, v, de = t[0], (t[1], t[2]), t[3]
        r = lin((al, v[0], v[1], de), (s.ka, s.kb, s.kc, s.ky))
        if al:
            r = add(r, s.tau(v))
            r = add(r, sm(-al, s.sigma(v, v)))
        return r
    # elements of A = Ahat/Z: (be, ga, de, u1, u2) = be b + ga c + de y + z_(u1,u2)
    def omega(s, x, xp):
        be, ga, de, u = x[0], x[1], x[2], (x[3], x[4])
        bp, gp, dp, up = xp[0], xp[1], xp[2], (xp[3], xp[4])
        r = sm(-(be*gp - ga*bp), s.w)
        r = add(r, sm(de, lin((bp, gp), (s.gb, s.gc))))
        r = add(r, sm(-dp, lin((be, ga), (s.gb, s.gc))))
        r = add(r, s.sigma(u, (bp, gp)))
        r = add(r, sm(-1, s.sigma(up, (be, ga))))
        return r
    def kappaA(s, x): return lin((x[0], x[1], x[2]), (s.kb, s.kc, s.ky))

def Napp(Nt, r): return lin(r, Nt)
def kernel(Nt): return [r for r in NZ3 if Napp(Nt, r) == Z0]
def RtoA(r): return (0, 0, r[0], r[1], r[2])
def addA(x, y): return tuple((a+b) % 3 for a, b in zip(x, y))
def smA(k, x): return tuple((k*a) % 3 for a in x)

def g1fail(G):
    for t in LINES3:
        if G.N((t[0], t[1], t[2], 0)) == (Z0, Z0, Z0): return True
    return False

def II0(G):
    if G.ky != Z0: return False
    for t in LINES3:
        if rank(G.N((t[0], t[1], t[2], 0))) < 3: return False
    return True

def II2i(G, sharp=True):
    for h in LINESB:
        hp = COMP[h]
        if G.sigma(h, h) != Z0: continue
        shhp = G.sigma(h, hp)
        if sharp and shhp == Z0: continue
        gh = G.gamma((0, h[0], h[1], 0)); kh = G.kappa((0, h[0], h[1], 0))
        for j in F3:
            v0 = smB(j, hp)
            if add(G.tau(h), G.sigma(h, v0)) != Z0: continue
            for l1 in F3:
                for l2 in F3:
                    v = addB(v0, smB(l2, h))
                    x = (1, v[0], v[1], l1)
                    if G.kappa(x) != Z0: continue
                    gx = G.gamma(x); bx = G.beta(hp, x)
                    for m1 in F3:
                        if add(gx, sm(m1, bx)) != Z0: continue
                        if not sharp: return True
                        zp = span([bx, add(gh, sm(m1, G.sigma(hp, h))), G.ky, kh])
                        if len(zp) == 9 and shhp not in zp: return True
    return False

def II2i_summary(G):
    # summary form: h with sigma(h,h)=0, x outside Ahat with x^3=1, [z_h,x]=1, N_x(ybar+u)=0 for some u
    for h in LINESB:
        if G.sigma(h, h) != Z0: continue
        for b1 in F3:
            for b2 in F3:
                for de in F3:
                    x = (1, b1, b2, de)
                    if G.kappa(x) != Z0: continue
                    if G.beta(h, x) != Z0: continue
                    Nx = G.N(x)
                    for u in V3[:9]:
                        r = (1, u[1], u[2])
                        if Napp(Nx, r) == Z0: return True
    return False

def A2star(G, h, hp, ap, KE):
    # case A.2* (correction of 8 December 2026; see A2star in filt425.h for the conditions K, C1, T, Zc)
    sig = G.sigma(h, hp)
    ka = G.kappa(ap); kh = G.kappa((0, h[0], h[1], 0)); ky = G.ky
    ga = G.gamma(ap); gh = G.gamma((0, h[0], h[1], 0))
    naz = G.beta(hp, ap)
    for p in F3:
        TY = span([(0, h[0], h[1]), (1, p * hp[0] % 3, p * hp[1] % 3)])
        if any(r not in TY for r in KE): continue
        for v in F3:
            if add(add(ga, sm(p, naz)), add(sm(v, gh), sm(v * p, sig))) != Z0: continue
            X = span([ky, kh, add(naz, sm(v, sig)), add(gh, sm(p, sig))])
            if sig in X: continue
            for x in F3:
                if add(ka, add(sm(x, ky), sm(v, kh))) == Z0: return True
    return False

def II2ii(G, sharp=True):
    for h in LINESB:
        hp = COMP[h]
        Nh = G.N((0, h[0], h[1], 0)); kh = G.kappa((0, h[0], h[1], 0))
        Nhp = G.N((0, hp[0], hp[1], 0))
        for j in F3:
            v0 = smB(j, hp)
            ap = (1, v0[0], v0[1], 0)
            Na = G.N(ap)
            Z0E = span(list(Na) + list(Nh) + [G.kappa(ap), kh, G.ky])
            KE = [r for r in NZ3 if Napp(Na, r) == Z0 and Napp(Nh, r) == Z0]
            if not KE: continue
            if not sharp: return True
            # (Mov) on X = Z(E): chain 0 <= D <= O <= Z(E) with D = Z(E) cap Phi(E), O = Omega_1(Z(E));
            # fail iff ad_h'(D) = 0 and ad_h'(O) <= Z_0 (Z_0 = Phi(E) cap Z = Z0E)
            zh = (0, h[0], h[1])
            if len(Z0E) == 27:   # Z <= Phi(E): Z = Phi(E) cap Z(E) unless z_h is in Z(E); then case A.2*
                if zh in KE and G.sigma(h, hp) != Z0 and A2star(G, h, hp, ap, KE): return True
                continue
            if zh in KE and G.sigma(h, hp) != Z0: return True
            O = [r for r in KE if G.ky == Z0 or r[0] == 0]
            if any(Napp(Nhp, r) not in Z0E for r in O): return True
    return False

BASIS_A = [(1, 0, 0, 0, 0), (0, 1, 0, 0, 0), (0, 0, 1, 0, 0), (0, 0, 0, 1, 0), (0, 0, 0, 0, 1)]
A5 = [x for x in itertools.product(F3, repeat=5)]
LINES_A = [x for x in A5 if any(x) and x[[i for i in range(5) if x[i]][0]] == 1]

def span_A(vs):
    S = {(0, 0, 0, 0, 0)}
    for v in vs:
        if v in S: continue
        S = S | {addA(s, smA(k, v)) for s in S for k in (1, 2)}
    return S

def II3(G, sharp=True):
    PhiA = span([G.w, G.gb, G.gc, G.sbb, G.sbc, G.scc, G.kb, G.kc, G.ky])
    if len(PhiA) == 27: return False
    rad = [x for x in LINES_A if all(G.omega(x, e) == Z0 for e in BASIS_A)]
    if not rad: return False
    if not sharp: return True
    # (Mov) on X = Z(Ahat): chain 0 <= D = Phi(Ahat) <= O = Omega_1(Z(Ahat)) <= Z(Ahat): fail iff
    # [O, a] <= Phi(Ahat) and [Z(Ahat), a] <= O
    radsp = span_A(rad)
    Ol = [x for x in radsp if G.kappaA(x) == Z0]
    Na = G.N((1, 0, 0, 0))
    def comm_a(x):   # [x, a] as (in Z?, value): x = (be, ga, de, u1, u2)
        if x[0] or x[1]: return None          # [x,a] = z_v mod Z, outside Z
        return Napp(Na, (x[2], x[3], x[4]))
    for x in Ol:
        c = comm_a(x)
        if c is None or c not in PhiA: return True
    Oset = set(Ol)
    for x in radsp:
        c = comm_a(x)
        if c is None:
            # [x,a] = z_v + zeta: in O iff z_v + zeta central and of order 3 (Phi elementary abelian)
            v = (x[0], x[1])
            zv = (0, 0, 0, v[0], v[1])
            if zv not in Oset: return True
    return False

def I23(G, sharp=True):
    Nb = G.N((0, 1, 0, 0)); Nc = G.N((0, 0, 1, 0))
    for t in LINES3:
        if Napp(Nb, t) != Z0 or Napp(Nc, t) != Z0: continue
        # complement of <t> in R/Z
        comp = [r for r in LINES3 if span([t, r]) != span([t])]
        r1 = comp[0]
        r2 = [r for r in comp if len(span([t, r1, r])) == 27][0]
        qlines = [r1, r2, add(r1, r2), add(r1, sm(2, r2))]
        kt = G.kappaA(RtoA(t))
        for l1 in F3:
            for l2 in F3:
                x1 = addA((1, 0, 0, 0, 0), RtoA(add(sm(l1, r1), sm(l2, r2))))
                for m1 in F3:
                    for m2 in F3:
                        x2 = addA((0, 1, 0, 0, 0), RtoA(add(sm(m1, r1), sm(m2, r2))))
                        if G.omega(x1, x2) != Z0: continue
                        Kk = span([G.kappaA(x1), G.kappaA(x2), kt])
                        if len(Kk) > 3: continue
                        if sharp and kt == Z0 and len(Kk) == 3: continue
                        X = None; ok = True
                        for r in qlines:
                            Xr = span([Napp(Nb, r), Napp(Nc, r)] + list(Kk))
                            if len(Xr) != 9*len(Kk): ok = False; break
                            if X is None: X = Xr
                            elif Xr != X: ok = False; break
                        if not ok: continue
                        if sharp:
                            # no element x_(beta,gamma) centralized by R mod Phi(E)
                            bad = False
                            for bg in [(1, 0), (0, 1), (1, 1), (1, 2)]:
                                if all(add(sm(bg[0], Napp(Nb, r)), sm(bg[1], Napp(Nc, r))) in Kk for r in (r1, r2)):
                                    bad = True; break
                            if bad: continue
                        return True
    return False

def I24(G, sharp=True):
    for h in LINESB:
        hp = COMP[h]
        Nh = G.N((0, h[0], h[1], 0))
        if rank(list(Nh)) != 1: continue
        T = kernel(Nh)
        TS = span(T)
        t1 = T[0]; t2 = [t for t in T if span([t1, t]) != span([t1])][0]
        r0 = [r for r in NZ3 if r not in TS][0]
        Nhp = G.N((0, hp[0], hp[1], 0))
        for lam in F3:
            xh = addA((h[0], h[1], 0, 0, 0), RtoA(sm(lam, r0)))
            for mu in F3:
                xhp = addA((hp[0], hp[1], 0, 0, 0), RtoA(sm(mu, r0)))
                # the central element of E with image h is xh + t for some t in T, and
                # omega(xh + t, xhp) = omega(xh, xhp) + N_{h'}(t): so omega(xh, xhp) must lie in N_{h'}(T)
                if G.omega(xh, xhp) not in span([Napp(Nhp, t1), Napp(Nhp, t2)]): continue
                Ebasis = [RtoA(t1), RtoA(t2), xh, xhp]
                PhiE = span([Napp(Nhp, t1), Napp(Nhp, t2), G.kappaA(xh), G.kappaA(xhp),
                             G.kappaA(RtoA(t1)), G.kappaA(RtoA(t2))])
                if len(PhiE) == 27: continue
                if not sharp: return True
                # (Rad) for r0: some e in Omega_1(Z(E)) with [e, r0] not in Phi(E)
                r0A = RtoA(r0)
                ok = False
                for cs in itertools.product(F3, repeat=4):
                    if not any(cs): continue
                    e = (0, 0, 0, 0, 0)
                    for c, bvec in zip(cs, Ebasis):
                        e = addA(e, smA(c, bvec))
                    if G.kappaA(e) != Z0: continue
                    if all(G.omega(e, f) == Z0 for f in Ebasis):
                        if G.omega(e, r0A) not in PhiE: ok = True; break
                if ok: return True
    return False

def randP(rng):
    while True:
        P = [tuple(rng.randrange(3) for _ in range(3)) for _ in range(13)]
        if rank(P[:5]) == 3: return P

if __name__ == "__main__":
    n = int(sys.argv[1]); seed = int(sys.argv[2])
    rng = random.Random(seed)
    names = ["g1fail", "II0", "II2i", "II2i_unsharp", "II2i_summary", "II2ii", "II3", "II3_unsharp", "I23", "I23_unsharp", "I24", "I24_unsharp", "ANY"]
    cnt = {k: 0 for k in names}
    for i in range(n):
        G = G425(randP(rng))
        f = {}
        f["g1fail"] = g1fail(G)
        f["II0"] = II0(G)
        f["II2i"] = II2i(G)
        f["II2i_unsharp"] = II2i(G, sharp=False)
        f["II2i_summary"] = II2i_summary(G)
        f["II2ii"] = II2ii(G)
        f["II3"] = II3(G)
        f["II3_unsharp"] = II3(G, sharp=False)
        f["I23"] = I23(G)
        f["I23_unsharp"] = I23(G, sharp=False)
        f["I24"] = I24(G)
        f["I24_unsharp"] = I24(G, sharp=False)
        f["ANY"] = f["g1fail"] or f["II0"] or f["II2i"] or f["II2ii"] or f["II3"] or f["I23"] or f["I24"]
        for k in names:
            if f[k]: cnt[k] += 1
    print(n, seed, " ".join("%s=%d" % (k, cnt[k]) for k in names))
