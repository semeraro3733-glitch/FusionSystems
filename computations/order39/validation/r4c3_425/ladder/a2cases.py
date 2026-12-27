# Cases of A.2* (notes.md, section "Z-movers"): random P (biased) with E = <R, a', h>, Z_0(E) = Z, z_h in Z(E),
# sigma(h, h') <> 0.  Writes a GAP file with, per case, P, h, j, K_E and for all p, v, x the values predicted by the
# formulas of the filter for kappa(n_2), [n_2, y z_h'^p], [z_h', n_2], [y z_h'^p, h]; a2check.g compares them with S.
import sys, random
sys.path.insert(0, ".")
from filt2 import *
n = int(sys.argv[1]); rng = random.Random(int(sys.argv[2])); out = open(sys.argv[3], "w")
def neg(u): return sm(2, u)
cases = 0; tries = 0
out.write("A2CASES := [\n")
while cases < n:
    tries += 1
    P = randP(rng)
    for k in range(5, 13):
        if rng.random() < 0.35: P[k] = (0, 0, 0)
    if rng.random() < 0.5:
        for k in (2, 3, 4):
            if rng.random() < 0.3: P[k] = (0, 0, 0)
    if rank(P[:5]) < 3: continue
    G = G425(P)
    for h in LINESB:
        hp = COMP[h]
        if G.sigma(h, hp) == Z0: continue
        Nh = G.N((0, h[0], h[1], 0)); kh = G.kappa((0, h[0], h[1], 0))
        for j in F3:
            v0 = smB(j, hp); ap = (1, v0[0], v0[1], 0); Na = G.N(ap)
            Z0E = span(list(Na) + list(Nh) + [G.kappa(ap), kh, G.ky])
            if len(Z0E) != 27: continue
            KE = [r for r in NZ3 if Napp(Na, r) == Z0 and Napp(Nh, r) == Z0]
            if (0, h[0], h[1]) not in KE: continue
            sig = G.sigma(h, hp); naz = G.beta(hp, ap); ga = G.gamma(ap); gh = G.gamma((0, h[0], h[1], 0))
            vals = []
            for p in F3:
                for v in F3:
                    for x in F3:
                        kn = add(G.kappa(ap), add(sm(x, G.ky), sm(v, kh)))
                        cnt = neg(add(add(ga, sm(p, naz)), add(sm(v, gh), sm(v * p, sig))))
                        czn = add(naz, sm(v, sig))
                        ctt = add(gh, sm(p, sig))
                        vals.append("[%d,%d,%d,%s,%s,%s,%s]" % (p, v, x, list(kn), list(cnt), list(czn), list(ctt)))
            out.write("rec( P := %s, h := %s, hp := %s, j := %d, KE := %s, a2 := %s, vals := [%s] ),\n" % (
                [list(u) for u in P], list(h), list(hp), j, [list(r) for r in KE], "true" if A2star(G, h, hp, ap, KE) else "false", ",".join(vals)))
            cases += 1
            break
        else:
            continue
        break
out.write("];\n")
out.close()
print(cases, "cases from", tries, "tries")
