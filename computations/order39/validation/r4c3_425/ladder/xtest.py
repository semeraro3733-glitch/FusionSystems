import sys, random
from filt2 import *
n = int(sys.argv[1]); rng = random.Random(int(sys.argv[2]))
lines = []; flags = []
for i in range(n):
    P = randP(rng)
    # bias: sometimes zero out some vectors to hit rare cases more often
    if rng.random() < 0.5:
        for k in range(13):
            if rng.random() < 0.25 and k >= 5: P[k] = (0, 0, 0)
        if rng.random() < 0.3:
            for k in (2, 3, 4):
                if rng.random() < 0.4: P[k] = (0, 0, 0)
        if rank(P[:5]) < 3: continue
    G = G425(P)
    f = 0
    if g1fail(G): f |= 1
    if II0(G): f |= 2
    if II2i(G): f |= 4
    if II2ii(G): f |= 8
    if II3(G): f |= 16
    if I23(G): f |= 32
    if I24(G): f |= 64
    lines.append("".join("%d%d%d" % v for v in P)); flags.append(f)
open("xt_in.txt", "w").write("\n".join(lines) + "\n")
open("xt_py.txt", "w").write("\n".join(map(str, flags)) + "\n")
print(len(lines), "cases; flag counts:", [sum(1 for f in flags if f >> b & 1) for b in range(7)])
