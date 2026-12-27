# Invariance test of the C filter under Aut(Q) x GL_3(3): for random P (biased as in xtest.py), P' = A^-1 P g with
# A^-1 from randinv.txt and random g in GL_3(3). Writes inv_a.txt (P) and inv_b.txt (P'); compare ftest outputs.
import sys, random, itertools
sys.path.insert(0, ".")
from filt2 import randP, rank
n = int(sys.argv[1]); rng = random.Random(int(sys.argv[2]))
INV = []
for line in open("randinv.txt"):
    d = [int(ch) for ch in line.strip()]
    INV.append([d[13 * i:13 * i + 13] for i in range(13)])
def det3(g):
    return (g[0][0] * (g[1][1] * g[2][2] - g[1][2] * g[2][1]) - g[0][1] * (g[1][0] * g[2][2] - g[1][2] * g[2][0])
            + g[0][2] * (g[1][0] * g[2][1] - g[1][1] * g[2][0])) % 3
GL3 = [g for g in (list(map(list, (t[0:3], t[3:6], t[6:9]))) for t in itertools.product(range(3), repeat=9)) if det3(g)]
fa = open("inv_a.txt", "w"); fb = open("inv_b.txt", "w"); m = 0
while m < n:
    P = randP(rng)
    if rng.random() < 0.6:
        for k in range(5, 13):
            if rng.random() < 0.3: P[k] = (0, 0, 0)
        if rng.random() < 0.3:
            for k in (2, 3, 4):
                if rng.random() < 0.4: P[k] = (0, 0, 0)
        if rank(P[:5]) < 3: continue
    B = rng.choice(INV); g = rng.choice(GL3)
    Q = [[sum(B[i][j] * P[j][k] for j in range(13)) % 3 for k in range(3)] for i in range(13)]
    Q = [[sum(Q[i][j] * g[j][k] for j in range(3)) % 3 for k in range(3)] for i in range(13)]
    fa.write("".join("%d%d%d" % tuple(v) for v in P) + "\n"); fb.write("".join("%d%d%d" % tuple(v) for v in Q) + "\n"); m += 1
fa.close(); fb.close()
