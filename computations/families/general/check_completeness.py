#!/usr/bin/env python3
"""Checks for the theorem that the two families contain all fusion systems with abelian essential subgroups of the given kind
(the section "The two families contain all fusion systems of this kind" of ../../../writing/addendum).  Pure Python, a few seconds.
usage: python3 -I check_completeness.py
 1  the lemma on weights: K(i) is the additive group of GF(q), q = p^a, on which kappa acts as the multiplication by kappa^i.  An equivariant
    additive map K(i) -> K(k) is a sum of maps t -> c t^(p^x) with i p^x = k mod q-1, and an equivariant biadditive map K(i) x K(j) -> K(k)
    is a sum of maps (t,w) -> c t^(p^x) w^(p^y) with i p^x + j p^y = k mod q-1; a trivial module is the case k = 0.  All solutions (x,y)
    are listed and compared with the lemma, for p <= 13 and a <= 6
 2  the Lie rings L_b^m of the second family, 3 <= m <= p-1: the Jacobi identity, the torus, and the isomorphisms L_b^m -> L_b'^m of the
    proposition on isomorphisms, on random elements, for q = 25, 125, 49, 343, 121, 169
 3  the groups T(Y;b,e,c) with q = 9, b <> 0 and |Y| = 3: the four subgroups of order 9 of S/R which are abelian modulo the last term of the
    lower central series, and the set of one or three of them which is used in the proof of the theorem on isomorphisms"""
import itertools
import random
from math import gcd

rs = random.Random(7)
bad = []


def check(ok, text):
    print(("ok    " if ok else "FAIL  ") + text, flush=True)
    ok or bad.append(text)


# ---------------------------------------------------------------------- 1
def hom(p, a, i, k):
    return [x for x in range(a) if (i * p**x - k) % (p**a - 1) == 0]


def bil(p, a, i, j, k):
    return [(x, y) for x in range(a) for y in range(a) if (i * p**x + j * p**y - k) % (p**a - 1) == 0]


for p in (3, 5, 7, 11, 13):
    ok = [True] * 6
    for a in range(2, 7):
        n = p**a - 1
        weights = [-1] + list(range(1, p + 1))
        for i in weights:
            # the smallest subfield which contains all kappa^i is GF(q), so that K(i) is irreducible
            ok[1] &= min(d for d in range(1, a + 1) if (p**d - 1) % (n // gcd(i, n)) == 0) == a and hom(p, a, i, 0) == []
            for k in weights:
                ok[1] &= hom(p, a, i, k) == ([0] if i == k else [a - 1] if (i, k) == (p, 1) else [1] if (i, k) == (1, p) else [])
        for i in range(2, p + 1):
            for j in range(i, p + 1):
                for k in range(1, i):
                    expected = []
                    if k == 1 and i + j == p:
                        expected = [(a - 1, a - 1)]
                    elif k == 1 and (i, j) == (p - 1, p):
                        expected = [(a - 1, (a - 2) % a)]
                    elif k == 2 and i == j == p:
                        expected = [(a - 1, a - 1)]
                    ok[2] &= bil(p, a, i, j, k) == expected
        for j in range(2, p + 1):
            for k in range(1, j):
                ok[3] &= bil(p, a, -1, j, k) == ([(0, 0)] if k == j - 1 else [])
        for i in range(1, p + 1):
            for j in range(i, p + 1):
                ok[4] &= bool(bil(p, a, i, j, 0)) == (a == 2 and i == j == p - 1)
            ok[4] &= bool(bil(p, a, -1, i, 0)) == (i in (1, p))
        ok[5] &= (p + 1) % n != 0 and hom(p, a, p + 1, 2) == [] and bil(p, a, p + 1, 2, 0) == []
    for i in range(1, 6):
        check(ok[i], "lemma on weights (%d), p = %d, a = 2, ..., 6" % (i, p))


# ---------------------------------------------------------------------- 2
class Field:
    """GF(p^a); the elements are tuples of length a, and exp, log belong to a generator of the multiplicative group"""

    def __init__(self, p, a):
        self.p, self.a, self.q = p, a, p**a
        self.zero, self.one = (0,) * a, (1,) + (0,) * (a - 1)
        x = (0, 1) + (0,) * (a - 2)
        for self.mod in itertools.product(range(p), repeat=a):          # x^a = sum of mod[i] x^i, until x has order q-1
            self.exp = [self.one]
            while len(self.exp) < self.q:
                y = self.product(self.exp[-1], x)
                if y == self.one or not any(y):
                    break
                self.exp.append(y)
            if len(self.exp) == self.q - 1 and any(y):
                break
        self.log = {y: i for i, y in enumerate(self.exp)}

    def product(self, u, v):
        p, a = self.p, self.a
        r = [0] * (2 * a - 1)
        for i, x in enumerate(u):
            for j, y in enumerate(v):
                r[i + j] += x * y
        for k in range(2 * a - 2, a - 1, -1):
            for i, c in enumerate(self.mod):
                r[k - a + i] += r[k] * c
        return tuple(x % p for x in r[:a])

    def mul(self, *factors):
        if self.zero in factors:
            return self.zero
        return self.exp[sum(self.log[u] for u in factors) % (self.q - 1)]

    def power(self, u, n):
        return self.zero if u == self.zero else self.exp[self.log[u] * n % (self.q - 1)]

    def add(self, *summands):
        return tuple(sum(c) % self.p for c in zip(*summands))

    def neg(self, u):
        return tuple(-x % self.p for x in u)

    def rho(self, u):
        return self.power(u, self.p**(self.a - 1))

    def random(self):
        return tuple(rs.randrange(self.p) for _ in range(self.a))

    def unit(self):
        return self.exp[rs.randrange(self.q - 1)]


def bracket(K, m, b, f, g):
    """the bracket of L_b^m; the elements are lists (v, x_1, ..., x_m)"""
    p = K.p
    r = [K.zero] * (m + 1)
    for i in range(1, m):
        r[i] = K.add(K.mul(f[0], g[i + 1]), K.neg(K.mul(g[0], f[i + 1])))
    for i in range(p - m, m + 1):
        t = K.mul(b, K.rho(K.mul(f[i], g[p - i])))
        r[1] = K.add(r[1], K.neg(t) if i % 2 else t)
    return r


for p, a in ((5, 2), (5, 3), (7, 2), (7, 3), (11, 2), (13, 2)):
    K = Field(p, a)
    for m in range(3, p):
        ok = [True] * 4
        for b in [K.zero] if m == p - 1 or 2 * m < p else [K.zero, K.one, K.exp[1]]:
            add = lambda *l: [K.add(*x) for x in zip(*l)]
            B = lambda f, g: bracket(K, m, b, f, g)
            for _ in range(200):
                f, g, h = ([K.random() for _ in range(m + 1)] for _ in range(3))
                ok[1] &= B(f, f) == [K.zero] * (m + 1) == add(B(B(f, g), h), B(B(g, h), f), B(B(h, f), g))
                k = K.unit()
                torus = lambda u: [K.mul(K.power(k, i or -1), x) for i, x in enumerate(u)]
                ok[2] &= torus(B(f, g)) == B(torus(f), torus(g))
                al, ga, e = K.unit(), K.unit(), rs.randrange(a)
                phi = lambda u: K.power(u, p**e)
                b1 = K.mul(phi(b), K.power(al, m - 1), K.power(K.rho(al), p - 2 * m), ga, K.power(K.rho(ga), -2))
                psi = lambda u: [K.mul(al, phi(u[0]))] + [K.mul(K.power(al, m - i), ga, phi(u[i])) for i in range(1, m + 1)]
                ok[3] &= psi(B(f, g)) == bracket(K, m, b1, psi(f), psi(g))
                ok[3] &= b == K.zero or (K.log[b1] - K.log[phi(b)]) % gcd(p - 2, K.q - 1) == 0
        check(all(ok), "L_b^m for q = %d, m = %d: Jacobi identity, torus, isomorphisms" % (K.q, m))

# ---------------------------------------------------------------------- 3
K = Field(3, 2)
elements = [K.zero] + K.exp[:8]
cube = lambda t: K.power(t, 3)                                          # for q = 9 this is also rho, and rho^2 = 1
number = {1: 0, 3: 0}
ok = True
for b in K.exp[:8]:
    for e in K.exp[:8]:
        beta = lambda r: K.add(K.mul(b, r), K.neg(K.mul(e, cube(r))))
        Y = {beta(r) for r in elements}
        if len(Y) != 3:
            continue
        pairs = list(itertools.product(elements, repeat=2))             # S/R, the elements (s,w)
        bra = lambda f, g: (K.add(K.mul(f[0], g[1]), K.neg(K.mul(g[0], f[1]))),
                            beta(K.add(K.mul(cube(f[0]), g[1]), K.neg(K.mul(cube(g[0]), f[1])))))
        spaces = set()
        for f, g in itertools.product(pairs, repeat=2):
            if bra(f, g) == (K.zero, K.zero):
                span = {tuple(K.add(*[f[c]] * i, *[g[c]] * j, K.zero) for c in (0, 1)) for i in range(3) for j in range(3)}
                if len(span) == 9:
                    spaces.add(frozenset(span))
        value = lambda u, f: K.add(K.neg(K.mul(f[0], u[0])), K.mul(b, cube(u[0]), f[1]), K.mul(u[1], cube(f[1])))
        annihilators = {frozenset(f for f in pairs if value(u, f) == K.zero) for u in itertools.product(elements, Y) if any(map(any, u))}
        W = spaces & annihilators
        first, second = frozenset((s, K.zero) for s in elements), frozenset((K.zero, w) for w in elements)
        k = K.exp[1]
        torus = lambda M: frozenset((K.mul(K.power(k, -1), s), K.mul(cube(k), w)) for s, w in M)
        ok &= len(spaces) == 4 and first in W and second in spaces - W and len(W) in number and torus(first) == first
        ok &= all(torus(M) in W and torus(M) != M for M in W - {first})
        number[len(W)] += 1
check(ok and sum(number.values()) == 32, "q = 9, |Y| = 3, b <> 0: the set W has one element for %d and three elements for %d pairs (b,e)" % (number[1], number[3]))

print("ALL CHECKS PASSED" if not bad else "%d CHECKS FAILED" % len(bad))
