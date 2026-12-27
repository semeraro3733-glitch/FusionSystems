# nu_3(|L|) for the finite simple groups of Lie type in characteristic prime to 3, and in characteristic 3; list those with nu_3 in 6..9
def nu(n):
    k = 0
    while n % 3 == 0: n //= 3; k += 1
    return k
from math import gcd, factorial
def g3(a, b): return nu(gcd(a, b))
# representatives q (integers) with 3 | q - eps, 3^e || q^2 - 1
def qs(e): return (1 + 3**e, -1 + 3**e) if e >= 1 else ()
res = {}
def add(n, name): 
    if 6 <= n <= 9: res.setdefault(n, []).append(name)
for e in range(1, 12):
    qp = 1 + 3**e if e > 0 else None        # 3^e || q - 1
    qm = 3**e - 1                            # 3^e || q + 1
    for q, s in ((qp, 'q-1'), (qm, 'q+1')):
        assert nu(q*q - 1) == e
        # A_n and 2A_n
        for n in range(2, 40):
            for eps in (1, -1):
                v = sum(nu(q**i - eps**i) for i in range(2, n + 1)) - g3(n, q - eps)
                if n >= 3 or eps == 1: add(v, 'PSL_%d^%s e=%d 3|%s' % (n, '+' if eps == 1 else '-', e, s))
        for m in range(2, 20):
            v = sum(nu(q**(2*i) - 1) for i in range(1, m + 1)); add(v, 'PSp_%d/Omega_%d e=%d 3|%s' % (2*m, 2*m + 1, e, s))
        for n in range(4, 20):
            for eps in (1, -1):
                v = sum(nu(q**(2*i) - 1) for i in range(1, n)) + nu(q**n - eps); add(v, 'POmega_%d^%s e=%d 3|%s' % (2*n, '+' if eps == 1 else '-', e, s))
        ex = {'G2': [2, 6], 'F4': [2, 6, 8, 12], 'E7': [2, 6, 8, 10, 12, 14, 18], 'E8': [2, 8, 12, 14, 18, 20, 24, 30]}
        for t, d in ex.items(): add(sum(nu(q**i - 1) for i in d), '%s e=%d 3|%s' % (t, e, s))
        add(sum(nu(q**i - 1) for i in (2, 5, 6, 8, 9, 12)) - g3(3, q - 1), 'E6 e=%d 3|%s' % (e, s))
        add(nu(q**2 - 1) + nu(q**5 + 1) + nu(q**6 - 1) + nu(q**8 - 1) + nu(q**9 + 1) + nu(q**12 - 1) - g3(3, q + 1), '2E6 e=%d 3|%s' % (e, s))
        add(nu(q**2 - 1) + nu(q**6 - 1) + nu(q**8 + q**4 + 1), '3D4 e=%d 3|%s' % (e, s))
        if s == 'q+1': add(nu(q**6 + 1) + nu(q**4 - 1) + nu(q**3 + 1) + nu(q - 1), '2F4 (q = 2^odd) e=%d' % e)
for n in (6, 7, 8, 9):
    print('n =', n)
    seen = {}
    for x in res.get(n, []):
        print('   ', x)
# characteristic 3: 3^(aN) with N positive roots (twisted: q^N for the group over F_q in the usual notation), 2G2: 3a
N = {'A%d' % n: n*(n+1)//2 for n in range(1, 8)}
N.update({'2A%d' % n: n*(n+1)//2 for n in range(2, 8)})
N.update({'B%d/C%d' % (n, n): n*n for n in range(2, 6)}); N.update({'D%d' % n: n*(n-1) for n in range(4, 7)}); N.update({'2D%d' % n: n*(n-1) for n in range(4, 7)})
N.update({'G2': 6, '3D4': 12, 'F4': 24, 'E6': 36, '2E6': 36, '2G2': 3})
for n in (6, 7, 8, 9): print('char 3, n =', n, [(t, 'q=3^%d' % (n // k)) for t, k in N.items() if n % k == 0])
for n in range(5, 40):
    if 6 <= nu(factorial(n)) <= 9: print('Alt', n, nu(factorial(n)))
