#!/usr/bin/env python3
"""The R3a lines of the fibre enumeration (pclass2/fibre/*.txt) as GAP specs
[ n, P, R, M, eps, m ] for FS39_R3aCheckFibre (scripts/r3a_check.g).

A line is n;P;R;M;eps;status;reason;ms.  The label does not say which
elementary abelian maximal subgroup N of P was used when P has several classes
(FB_PairsP( n ) lists them in order), so m is recovered from the order of the
lines: for each (R, M) the pairs (P, N) are run through in the order of
FB_PairsP and eps in [ 1, 2 ], so the m-th line with the same P and eps in the
block of (R, M) belongs to the m-th pair with this P.

usage: python3 -I fibre_specs.py FILE... > specs.g   (prints FS39_FibreSpecs := [ ... ];)
"""
import sys

R3A = "a single candidate is left, normal in S (R3a)"
R3A_1A = "a single candidate essential subgroup, normal in S"

specs = []
for fn in sys.argv[1:]:
    block = None
    seen = {}
    for line in open(fn):
        if line.startswith("#") or not line.strip():
            continue
        w = line.rstrip("\n").split(";")
        n, P, R, M, eps = (int(x) for x in w[:5])
        if (n, R, M) != block:
            block = (n, R, M)
            seen = {}
        m = seen.get((P, eps), 0) + 1
        seen[(P, eps)] = m
        reason = ";".join(w[6:-1])     # the reason may contain ";"
        if w[5] == "reject" and (R3A in reason or R3A_1A in reason):
            specs.append((n, P, R, M, eps, m))
specs.sort(key=lambda s: (s[0], s[2], s[3], s[1], s[5], s[4]))
print("FS39_FibreSpecs := [")
print(",\n".join("[ %d, %d, %d, %d, %d, %d ]" % s for s in specs))
print("];")
sys.stderr.write("%d specs, m > 1 for %d\n" % (len(specs), sum(1 for s in specs if s[5] > 1)))
