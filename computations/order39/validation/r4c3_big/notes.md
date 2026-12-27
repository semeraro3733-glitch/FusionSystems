# The descendants of 729#469, #453 and #440 in r4c3 (60 557 120 groups): Z-mover filters (8 December 2026)

Goal: the reduction of `../r4c3_425/notes.md` (729#425) for the next three parents of r4c3, the groups Q =
SmallGroup(729, PID), PID in {469, 453, 440}, of exponent 3, class 2 and rank 4 with Z(Q) = Phi(Q) = Q' of order 9.
Their descendants S of order 3^9 have |P_2(S)| = 27 and 3-class 3.  For each S a filter decides from the parameters of
S whether a saturated fusion system F with O_3(F) = 1 is possible on S; an orbit ladder plus an enumeration in C runs the
filter on one representative of every isomorphism class.

**Status (8 December 2026, 06:30 UTC).**  The filter, the ladders and the enumerations are done for all three parents and
both nucleus orbits of #453 and #440.  The case list behind the filter is checked by `cases39.g` configuration by
configuration (no case left open).  60 557 120 groups go in and 111 505 are left by the filter.  The lemmas of the
section "Aut(S) a 3-group" exclude a further 95 810, those with Aut(S) a 3-group (apart from the #453 groups with the
M1 bit 4).  So 15 695 groups are left for the pipeline as the families `q469`, `q453` and `q440` (units `units<PID>p`,
built by `pred39.py`; runs not started).  The check of the ladder's |Aut(S)|_{3'} against autpgrp for all 111 505 groups
(`aut39.g`) is running.

| parent | nucleus orbit (length) | descendants | ladder nodes | filter survivors | Aut(S) a 3-group (excluded) | left for the pipeline |
|---|---|---|---|---|---|---|
| 729#469 (UT_3(9)) | one orbit (40) | 12 120 699 | 3 805 | 50 424 | 49 106 | 1 318 (`q469`) |
| 729#453 (3^{1+2} x 3^{1+2}) | orbit 1 (8) | 6 122 942 | 2 422 | 18 595 | 9 492 | 9 103 (`q453`; 1 310 with the M1 bit 4) |
| | orbit 2 (32) | 24 257 718 | 7 722 | 23 154 | 20 964 | 2 190 (`q453`) |
| 729#440 | orbit 1 (4) | 1 840 263 | 822 | 19 332 | 16 248 | 3 084 (`q440`) |
| | orbit 2 (36) | 16 215 498 | 5 238 | 22 704 | - | 0 (Lemma U) |
| total | | **60 557 120** | 20 009 | 134 209 | 95 810 | **15 695** |

The numbers of orbits are the numbers of descendants of order 3^9 of the three parents (12 120 699, 30 380 660 and
18 055 761), so every descendant is tested exactly once.

## Setting and notation
`par39.g` gives S by pc generators x1..x4 (V = S/Phi), w1, w2 (W = Phi/Z) and e1, e2, e3 (Z = P_2(S)).  Its
parameters are 12 vectors P[1..12] of GF(3)^3:
* P[1..4], the nucleus: the free values of beta(w_k, x_i).  The other values of beta are fixed by the Jacobi identity.
* P[5..8]: the Z-parts of the four commutators [x_j, x_i] that do not define w1 or w2.
* P[9..12]: the cubes x_i^3.

S is a descendant iff P[1..4] spans GF(3)^3, and every descendant arises in this way (`check39.g`).  Throughout:
* **Z** = P_2(S) = <e1, e2, e3>: central and elementary abelian of order 27.
* **Phi** = Phi(S) = <w1, w2> Z: elementary abelian of order 3^5.  It is abelian because [P_1, P_1] <= P_3 = 1.  It has
  exponent 3 because [a, b]^3 = [a, b^3] = 1 (class 3, b^3 in Z).
* **f** : V x V -> W, the commutator form of Q:
  * #453: [x2, x1] = w1, [x4, x3] = w2, with V1 = <x1, x2> and V2 = <x3, x4> orthogonal.
  * #469: UT_3(9), V = GF(9)^2.  The isotropic planes are the 10 GF(9)-lines.
  * #440: [x2, x1] = w1, [x4, x3] = w1, [x3, x1] = w2.
* **beta** : W x V -> Z, beta(w, v) = [w~, v~]: bilinear.
* **kappa** : V -> Z, kappa(v) = (v~)^3: independent of the lift.  It is not linear, but kappa(u + v) - kappa(u) - kappa(v)
  lies in <beta(f(u, v), u), beta(f(u, v), v)> (Hall-Petrescu).
* For U <= V: W_U = {w : beta(w, U) = 0}.  A tilde denotes a lift or a preimage (W~_U <= Phi contains Z).
* V0 = {v : beta(W, v) = 0}.  G1' means V0 = 0, i.e. C_S(Phi) = Phi.

**Nucleus orbits.**  `l0_39.g` and the ladder's level 0 give the orbits of G_M (Aut(Q) acting on the multiplicator) on the
40 nucleus parts.  The representatives used by the ladder and the filters, with beta(w1, x_i) and beta(w2, x_i) for
i = 1..4:
* #469, one orbit of length 40: (0, e1, e2, e3) and (e1, 0, e3, -e2); G1'.
* #453 orbit 1, length 8 (nodes 1..2422): (0, e1, 0, 0) and (0, 0, e2, e3); V0 = <x1>.
* #453 orbit 2, length 32 (nodes 2423..10144): (e1, e2, 0, 0) and (0, 0, e3, e2); G1'.
* #440 orbit 1, length 4 (nodes 1..822): (0, 0, e1, 0) and (e2, e1, e3, 0); V0 = <x4>.
* #440 orbit 2, length 36 (nodes 823..6060): (e1, 0, e2, 0) and (0, e2, e3, -e1); G1'.

In P-codes (c1 + 3 c2 + 9 c3 per row): rows 1..4 are 0, 1, 3, 9 for orbit 1 of #453 and of #440, and 1, 3, 0, 9 for
orbit 2 of #440.

## Lemmas
F is saturated on S with O_3(F) = 1.  The following are used as in `../r4c3_425/notes.md`, section "Z-movers":
* Lemma Z: there is a Z-mover, i.e. a fully normalized essential E such that L = O^{3'}(Aut_F(E)) does not normalize Z.
* Lemma Mov: a characteristic chain 1 = X_0 <= ... <= X_k with Z <= X_k and [X_i, N_S(E)] <= X_{i-1} forces L to
  centralize Z.
* Lemma C, and Henke's theorem with its consequences (H1)-(H3).

Here (C3) reads: Phi <= N_S(E) (as [E, Phi] <= Z <= E), and E cap Phi = C_Phi(Z(E)).  Out_S(E) is a section of S/Z = Q,
so it has exponent 3.

* **Lemma R (a prime r).**  Suppose L/O_{3'}(L) is simple of order divisible by a prime r, and E has a characteristic
  series whose factors are elementary abelian of rank at most m, where r does not divide |GL_d(3)| for any d <= m.  Then
  E is not essential.

  Proof.  Let M be one of the factors.  If C_L(M) <= O_{3'}(L), then r divides |L/C_L(M)|, which is impossible.  So
  C_L(M) O_{3'}(L) = L, L/C_L(M) is a 3'-group, and L = O^{3'}(L) acts trivially on M.  Then L lies in the stability
  group of the series, which is a 3-group.

  The cases used, with 3 of order 4, 6 and 8 modulo 5, 7 and 41:
  * Out_S(E) = 3^2: L/O_{3'}(L) in {A6, L3(4), M11} (r = 5, m = 3).  This is **Lemma Q**.
  * Out_S(E) of order 27: L/O_{3'}(L) in {L_2(27), U_3(3)} (r = 7, m = 5).
  * Out_S(E) = 3^4: L_2(81) (r = 41, m = 7).

  These lists follow from the classification of groups with a strongly 3-embedded subgroup (GLS3, 7.6), since the Sylow
  subgroups have exponent 3.
* **Lemma U (U_3(3)).**  Suppose E is an elementary abelian normal subgroup of S of order 3^6 with C_S(E) = E and
  S/E = 3^{1+2}_+.  If E is essential, then |C_E(S)| = 9.

  Proof.  T = Aut_S(E) = 3^{1+2}_+ is a Sylow subgroup of L = O^{3'}(Aut_F(E)) <= GL_6(3), so L/O_{3'}(L) = U_3(3).
  Hence 7 divides |L| (and |GL_6(3)|_7 = 7).  Put N = O_{3'}(L).
  1. **E is L-irreducible.**  For an invariant 0 < A < E, the image of L in GL(A) x GL(E/A) is a 7'-group, and the kernel
     is a 3-group.
  2. **An element y of order 7 centralizes N.**  The y-invariant Sylow subgroups of N (one for each prime) generate N.
     If y acts nontrivially on one, it acts nontrivially on a minimal y-invariant r-subgroup Q_0.  Then Q_0 is special
     or elementary abelian, y is irreducible and fixed-point-free on Q_0/Phi(Q_0), and y is trivial on Phi(Q_0)
     (coprime action, minimal non-trivial subgroups).
     * Q_0 abelian (all r in {5, 11, 13}: the Sylow subgroups of GL_6(3) for these primes are abelian): y permutes the
       non-trivial weights of Q_0 on E (over the algebraic closure) in orbits of length 7, so dim E >= 7.
     * Q_0 special (r = 2): y fixes every weight lambda of Z(Q_0).  For lambda <> 1 occurring in E, the form
       lambda([., .]) on Q_0/Z(Q_0) is y-invariant and non-zero, so non-degenerate (y is irreducible), of rank divisible
       by 3 and by 2, hence at least 6.  Then Q_0/ker(lambda) is extraspecial of order >= 2^7 and acts faithfully on the
       weight space E_lambda, so dim E >= 8.
  3. **Case (b) is impossible.**  If C_L(N) <= N, then y would lie in N, but 7 does not divide |N|.  So C_L(N) N = L.
     L/C_L(N) is then a 3'-group, and since L = O^{3'}(L), N <= Z(L).  By Schur's lemma N acts by scalars of the field
     D = End_L(E).
  4. **E is the natural module.**  K = L^infinity is a perfect central extension of U_3(3), so K = U_3(3) (its Schur
     multiplier is trivial).  T <= K, and E is an irreducible DK-module.  The case D = GF(27) is impossible
     (2^5 does not divide |GL_2(27)|), and D = GF(729) is impossible as well.  So E|_K is the unique 6-dimensional
     irreducible GF(3)U_3(3)-module (for D = GF(9), the restriction of scalars of a 3-dimensional GF(9)-module).
     GAP (`IrreducibleModules(SU(3,3), GF(3), 12)`) gives dimensions 1, 6, 7 and 12 only, and dim C_E(T) = 2 for the
     6-dimensional module.

## The configurations of a Z-mover
Let E be a Z-mover.  Put X = E Phi/Phi, Y = Z(E) Phi/Phi and b = 2 - dim W_Y.
1. E cap Phi = W~_Y and Z(E) cap Phi = W~_X.  The first is (C3); for the second, phi in E cap Phi is central iff
   beta(phi, X) = 0.
2. Y <= X <= C_V(Y).  Y is isotropic and f(X, X) <= W_Y, because [E, E] <= E cap Phi.
3. N_S(E) = NV~ Phi with NV = {v : f(X, v) <= W_Y}, and |Out_S(E)| = 3^{dim NV - dim X + b}.  This is |NV| |Phi| over
   |E| = 3^{dim X + 3 + dim W_Y}, with C_S(E) <= E.
4. Y <> 0 or W_X <> 0; otherwise Z(E) = Z is characteristic.

Three cases:
* **A**: Phi <= E and Y = 0.  Then E = X~ Phi and Z(E) = W~_X.
* **B0**: Phi <= E and Y <> 0.  Then beta(W, Y) = 0, so Y = V0.  This happens only in orbit 1 of #453 and #440.
* **B**: Phi not <= E.  Then W_Y <> W and Y <> 0.

`cases39.g` lists every pair (Y, X) for each nucleus orbit and names the rule below that excludes it, or "TEST" when
the filter tests it.  The rules use only f and beta, so they hold for every group in the orbit.  The output is in
`cases_<PID>.out` (summary at the end of each orbit), with no configuration left open.

## The rules
Each rule names the configuration it excludes, followed by its proof.

**Case A**
* **A01** (A with dim X <= 1):
  * dim X = 0 (E = Phi): Out_S(E) = S/Phi = 3^4 needs L_2(81).  Lemma R (r = 41), since |E| = 3^5.
  * dim X = 1: E = X~ Phi is non-abelian (X is not in V0) of order 3^6, and Out_S(E) = V/X = 3^3 needs L_2(27).
    Lemma R (r = 7) on 1 < Phi(E) < E, whose factors have rank <= 5.
* **A2i** (A with dim X = 2 and W_X cap f(X, X) = 0):
  * Out_S(E) = 3^2.  Phi(E) <= f(X, X)~, so D = Z(E) cap Phi(E) <= Z.
  * D contains beta(W, X) <> 0, and dim W_X = 1 (W_X = W would need dim V0 >= 2).
  * The chain 1 <= D <= Z(E) <= E then has factors of rank <= 3, 3 and 3.  Lemma Q.
* **A2ii** (A with dim X = 2, W_X = f(X, X) and dim beta(W, X) <= 2):
  * E' = <w_X~ z> beta(W, X) has rank 2 or 3 and lies in Z(E) = W~_X.
  * The chain 1 < E' < Z(E) < E has factors of rank <= 3.  Lemma Q.
* **A3** (A with dim X = 3): E = M1 (#453 orbit 1) or M4 (#440 orbit 1), treated below.  In the other orbits W_X = 0
  for all X of dimension 3.

**Case B0**
* **R0** (B0-1, X = V0): E = R0 = V0~ Phi is abelian of order 3^6 and normal, and Out_S(E) = V/V0 = 3^3 is an offender
  (|E : C_E(S)| <= |E : Z| = 27).
  * By Henke, L = SL_2(27).  If E is elementary abelian, it is the natural module, and [E, Out_S(E)] has order 27.  But
    [R0, S] >= <w1~ z> Z has order 81.
  * If kappa(v0) <> 0, then |Phi(E)| = 3: Lemma R (r = 7).
* **B02** (B0-2, X = <v0, u> isotropic): E = X~ Phi has a central lift of v0, and Out_S(E) = 3^2.
  * Phi(E) <= Z: E' = <[v0~, u~], beta(W, u)>, and the cubes lie in Z.  Z(E) = <central lift> W~_X.
  * The chain 1 <= Phi(E) <= Z(E) <= E has factors of rank <= 3 (Lemma Q) except when dim W_X = 1 and |Phi(E)| = 3.
    Then M = Z(E)/Phi(E) has rank 4.
  * L acts non-trivially on M (otherwise Lemma Q), so C_L(M) is a 3'-group.
  * Some u' outside X has beta(W_X, u') = 0 (checked), so |[M, u'~]| <= |[Z(E), u'~]| <= 3 and u'~ acts non-trivially on
    M.  Hence <u'~> is an offender of order 3 for the faithful action of L/C_L(M), which has a strongly 3-embedded
    subgroup.
  * (H1) then gives |Out_S(E)| = 3, not 9.
* **B0-3** (dim X = 3): M1 or M4 with a central lift, treated below.

**Case B with dim X <= 2** (dim X = 1, and the 1/2, 2/2 cases are by dim Y / dim X)
* **X1** (dim X = 1, so Y = X): E = <x~> W~_Y is abelian.
  * Any phi in Phi \ E has |[E, phi]| <= 3: an offender of order 3, so |Out_S(E)| = 3 by (H1).
  * But dim NV >= 4 - b, so |Out_S(E)| >= 27.
* **void** (1/2, b = 2): E = <y~, x~> Z with y~ central is abelian, so Y = X.
* **Mov1** (1/2, b = 1, NV = X), with W_Y = <w0>:
  * Phi(E) <= Z, since E' = <beta(w0, x)> and the cubes lie in Z.
  * [Z(E), N_S(E)] = beta(W, y) = <beta(w0, x)> <= Phi(E) (checked).
  * Lemma Mov on 1 <= Phi(E) <= Z(E).
* **Q1** (1/2, b = 1, dim NV = 3): |E| = 3^6 and Out_S(E) = 3^2.
  * W_X = 0 (otherwise E is abelian), so |Z(E)| = 81.
  * Phi(E) <= Z contains beta(w0, x) <> 0.
  * Lemma Q on Phi(E) <= Z(E) <= E.
* **N27**:
  * (1/2, b = 1, dim NV = 4): |Out_S(E)| = 27 needs a characteristic factor of rank 6 (Lemma R, r = 7), but E is
    non-abelian of order 3^6.
  * "B-dim" (2/2, b = 2, NV > X): E abelian of order 3^5 with |Out_S(E)| >= 27.  Lemma R (r = 7 or 41).
* **H2** (2/2 with Y = X, b = 2, NV = X, minrk 1; minrk = min over w <> 0 of dim beta(w, X)):
  * E = X~ Z is abelian, and Out_S(E) = Phi E/E = 3^2 is an offender (|E : C_E(Phi)| <= 9).  So n = 2.
  * (H2) gives |[E/Phi(E), u]| >= 9 for 3-elements u, but some w~ has |[E, w~]| = 3.
* **Off3** (2/2 with Y = X, b = 1, NV > X, and some w not in W_Y with dim beta(w, X) = 1): w~ is an offender of order 3 on
  the abelian E, so |Out_S(E)| = 3 by (H1), not >= 9.
* **U33** (#440 orbit 2 only; 2/2 with Y = X = <x2, x4>, W_Y = <w1>, NV = V): E = <x2~, x4~, w1~> Z is abelian of order
  3^6 and normal, and S/E = 3^{1+2}_+ ([x3, x1] = w2 is not in E).  Treated below.

**Case B with dim X = 3**
* **Mov3** (1/3, b = 1, NV = X), with W_Y = <w0>:
  * [W~_X, N_S(E)] = beta(W_X, X) = 0, so [Z(E) cap Phi(E), N_S(E)] = 1.
  * [Z(E), N_S(E)] = beta(W, y) <= beta(W_Y, X) <= E' (checked).
  * Lemma Mov on 1 <= Z(E) cap Phi(E) <= Z(E).
* **pure-point TEST** (#453, 1/3 with Y = <g>, g in V1 or V2, not Mov3): the 453 pure points below.
* **B3 TEST** (#469, 2/2 with Y = X, b = 2, NV = X, minrk 2): 9 of the 10 GF(9)-lines.  The tenth has minrk 1 (H2).

## The tested configurations (filt39.h)
**#469, B3** (`f469_plane`).  E = X~ Z, X a GF(9)-line, and Out_S(E) = Phi E/E = 3^2 is an offender.  Henke and (H3)
give L = SL_2(9) and E/Phi(E) = N + T, with N natural and T = C(L).  Necessary conditions:
* (ii) kappa(X) = 0.  Otherwise E = C9 x 3^3 and Omega_1(E)/Phi(E) is an L-invariant hyperplane of E/Phi(E) = N.
* (i) dim beta(W, X) = 2, since [E, Phi] = [N, A] = C_N(A) has rank 2.
* (iii) E abelian for some lifts: [x_u~, x_v~] in beta(W, X) for a basis u, v of X.

Level 1 (rows 5..8 open) tests (i) and (ii) only.  50 424 groups are flagged (116 at two lines).

**#453, pure points** (`f453_pure` for orbit 2, `f453_pure1` for orbit 1).  g is a point of V_i (i = 1, 2) and V_o the
other factor, with basis a, b.  Y = <g>, X = <g> + V_o, W_Y = <w_o>, and NV = X, so Out_S(E) = 3.  E = <g~, a~, b~>
<w_o~> Z with the lifts of a, b taken modulo w_i.
* Z(E) = <g'> Z for a central lift g' of g, so W_X = 0.  The existence of g' is condition (d): c, d_a, d_b with
  [g~ w_o^c, a~ w_i^{d_a}] = 1 = [g~ w_o^c, b~ w_i^{d_b}].
* (b) kappa(g) = 0.  Otherwise Omega_1(Z(E)) = Z is characteristic.
* N_S(E) = E <w_i~>, so [Z(E), N_S(E)] = <beta_i(g)>.
* Phi(E) = <w_o~ z> <beta_o(a), beta_o(b), kappa(g), kappa(a), kappa(b)>, where kappa is additive on X modulo
  beta_o(V_o) <= E'.
* Lemma Mov on 1 <= Z(E) cap Phi(E) <= Z(E), with Z(E) cap Phi(E) = Phi(E) cap Z central, gives condition
  (a') beta_i(g) not in <beta_o(V_o), kappa(a), kappa(b)>.

In orbit 2 (beta_1, beta_2 injective, beta_o(V_o) a plane), (a') is "(a) beta_i(g) not in beta_o(V_o), and (c)
kappa(V_o) <= beta_o(V_o)".  For the representative, x2 and x4 fail (a): beta_1(x2) = e2 = beta_2(x4).  These are the
two Mov3 cases; 6 pure points are tested.  In orbit 1 the pure point x1 spans V0 (case B0), and 7 points are tested.
Level 1 drops (d).

**#453 orbit 1, M1 = <x1~, x3~, x4~> Phi** (X = <x1, x3, x4> = C_V(x1), W_X = <w1>).  Out_S(M1) = <x2~> and Z(M1) cap Phi =
<w1~> Z.

*A3, without a central lift of x1, is impossible.*  Then Z(E) = <w1~> Z (E = M1).
1. Z_2(E) = <x1~, w2~> Z(E), and tau = c_{x2~} acts trivially on E/Z(E).  On Z(E) it is a transvection with centre
   <e1> and axis Z ([w1~, x2~] = e1).
2. L1 = C_L(E/Z(E)) is normal in L and contains tau.  K0, the kernel of L1 on Z(E), is a normal 3-subgroup of L (a
   stability group), so it lies in Aut_S(E) and equals Inn(Z_2(E)).
3. The image of L1 in GL(Z(E)) has Sylow subgroups of order 3, the images of conjugates of Aut_S(E).  As L moves Z =
   C_{Z(E)}(tau), some conjugate tau^h generates a different subgroup.  Two such transvections do not commute (their
   group would be 3^2).  If one centre lies in the other's axis, the group is a 3-group of order >= 27.  Otherwise
   H0 = <tau, tau^h> = SL_2(3), acting naturally on U = <e1, centre of tau^h> and trivially on C = the intersection of
   the axes.  Z(E) = U + C, and C <= axis(tau) = Z.
4. Let t in L1 be a 2-element mapping to the central involution of H0 (-1 on U, 1 on C).  Then [E, t] <= Z(E) and
   [E, t] = [E, t, t] = U, so E = U x C_E(t).
5. t normalizes P = K0 <tau> and centralizes P/K0, so (coprime action) some tau' in tau K0 commutes with t.
6. Write x1~ = n c with n in U and c in C_E(t).  Then [c, tau'] lies in C_E(t) cap Z(E) = C <= Z, and
   [n, tau'] lies in [U, tau] <= <e1>.  So [x1~, tau'] is in Z.
7. But K0 = Inn(Z_2(E)) fixes x1~ (beta(w2, x1) = 0) and fixes Z(E), so [x1~, tau'] = [x1~, x2~], which is w1~^{-1}
   modulo Z.  This contradicts step 6.

*B0-3, with a central lift x1~ w2~^c* (`f453_m1`).  Then M1' = <w2~ z', e2, e3>, and Phi(M1) = <w2~ z'> <e2, e3,
kappa(x1), kappa(x3), kappa(x4)>, with Z(M1) cap Phi(M1) = Phi(M1) cap Z.  If some kappa(x_i) has a non-zero
e1-coordinate, this is Z, which is then characteristic.  The filter flags the rest (bit 4).

**#440 orbit 1, M4 = <x1~, x2~, x4~> Phi** (X = C_V(x4), W_X = <w1>; `f440_m4`).
* M4 has class 2, and M4' <= <w1~> Z.
* Out_S(M4) = <x3~>.
* Phi(M4) = <w1~ z> Z0 with Z0 = <e1, e2, [x4, x1], [x4, x2], kappa(x1), kappa(x2), kappa(x4)>; kappa is linear on X.

(beta) If e3 is not in Phi(M4), the group is flagged (bit 4).

(alpha) Otherwise Phi(M4) = <w1~> Z, and x3~ is a transvection on W = M4/Phi(M4) with [W, x3~] = <w2>.  Henke (n = 1)
and (H3) give L/C_L(W) = SL_2(3) and W = N_W + T_W.  Here N_W = <w2, n> with n = x1 x2^al x4^be is natural, and
T_W = <x2 w2^a, x4 w2^b> = C_W(L).
* C_L(W) is trivial on Phi(M4), which is the image of Lambda^2 W + W under the L-maps given by commutators and cubes.  So
  Phi(M4) = N_Phi + T_Phi is semisimple.
* e1 = [w2~, x2~] lies in N_Phi (from N_W tensor T_W).
* T_Phi = C_Phi(M4)(L) <= C(x3~) = Z is a plane without e1.
* Necessary conditions:
  * (K) kappa(n) = 0: kappa is an L-map that kills w2, and N_W is irreducible.
  * (C1) [n, x4~ w2~^b] = 1: u -> [u, x4~ w2~^b] is an L-map on N_W that kills w2, since beta(w2, x4) = 0.
  * (T) e1 is not in <[w2~, n~], [x2~ w2~^a, x4~ w2~^b], kappa(x2), kappa(x4)>, all of which lie in T_Phi.
  * (Zc) b = c when x4~ w2~^c is central.  Z(M4)/Phi(M4) is then an L-invariant line, so it lies in T_W.
* Level 1 keeps (beta) without the two commutators, and (K) and (T) without [x2 w2^a, x4 w2^b].
* The A3 case (no central lift) and B0-3 (a central lift, with (Zc)) are both covered.
* Z = T_Phi + <e1> is not L-invariant here, so these conditions only flag (bit 8).

**#440 orbit 2: no group survives.**  The case list leaves only U33, E = <x2~ w2~^a, x4~ w2~^b, w1~> Z.
* If no choice of a and b makes E elementary abelian, then |Phi(E)| >= 3 and rank E/Phi(E) <= 5, which contradicts
  Lemma R (r = 7).
* Otherwise Lemma U gives |C_E(S)| = 9.  But Z <= C_E(S) has order 27.

The filter flags the 22 704 groups where E can be elementary abelian, the e3-coordinate of [x4, x2] and kappa(x2),
kappa(x4) being zero.  Lemma U excludes them all.  (Check: Stage 1a rejects 116 of a sample of 120 of them; Stage 2
gives 0 systems for the other 4, in about 5 s each.)

## Aut(S) a 3-group: Lemmas N, P and T469 (8 December 2026, second reduction)
For most groups of the three families Aut(S) is a 3-group.  `aut39.g`, run by `run_aut39.sh`, computes |Aut(S)| with
autpgrp for every group of the units.  The results are in `aut/<PID>_u<i>.txt`, with lines idx;mask;|Aut(S)|;3'-part;
prediction.  The prediction is the 3'-part of |Stab(node)| / (orbit size mod T), from the ladder.  It is |Aut(S)|_{3'}
because Aut(S) maps onto Stab_{Aut(Q)}(U), the stabilizer of the allowable subgroup, with kernel a 3-group: the
automorphisms trivial on S/Z are trivial on Z = [Phi, S] as well.  The lemmas below exclude every group with Aut(S) a
3-group, except the groups of #453 whose mask contains the M1 bit 4.

Two general facts, for F saturated on S with Aut(S) a 3-group:
* **(A0)** Aut_F(S) = Inn(S), because Inn(S) is a Sylow 3-subgroup of Aut_F(S).  Hence N_{Aut_F(R)}(Aut_S(R)) = Aut_S(R)
  for every R normal in S.  (R is fully normalized, so receptive; for phi normalizing Aut_S(R), N_phi = S, and phi
  extends to an element of Aut_F(S) = Inn(S).)
* **(A1)** Let G = Aut_F(R) with P = Aut_S(R) in Syl_3(G), and pi : G -> GL(A) the action on a characteristic section A
  of R.  By the Frattini argument (P is a Sylow subgroup of P ker(pi)), N_{pi(G)}(pi(P)) = pi(P) pi(N_G(P)).  With (A0),
  pi(P) is self-normalizing in pi(G).

**Lemma N (a normal Z-mover).**  Let E be a Z-mover that is normal in S, with Aut(S) a 3-group.  Let A be a
characteristic elementary abelian section of E on which Inn(E) acts trivially and Aut_S(E) acts as a group <tau> of
transvections of order 3.  Then L acts on A as <tau>.

Proof.  Every 3-element of L is L-conjugate into Aut_S(E).  So the image of L is generated by conjugates of tau, and
its Sylow 3-subgroups have order 3.  If it is not <tau>, two conjugates of tau generate different subgroups, and (as in
step 3 of M1/A3) they generate SL_2(3).  The central involution of this SL_2(3) centralizes tau, which contradicts (A1).

**Lemma P (the pure points of #453, both orbits).**  If Aut(S) is a 3-group, no Z-mover is a pure point.

Proof.  Let E be a fully normalized Z-mover that is a pure point.  So g is a point of V_i (not x1 in orbit 1), V_o is
the other factor, X = <g> + V_o, E = <g~, a~, b~> <w_o~> Z, and M = N_S(E) = X~ Phi, a maximal subgroup of S.  Let tau
be the action of w_i~ on E.
1. Z(E) = <g'> Z is elementary abelian (condition (b)).  tau acts on it as a transvection with centre <beta_i(g)> and
   axis Z.  Inn(E) is trivial on Z(E), and Aut_S(E) = Inn(E) <tau> (|M : E| = 3), so the image of L on Z(E) is
   generated by conjugates of tau and has Sylow 3-subgroups of order 3.  Some conjugate tau' = tau^h (h in L) does not
   normalize Z, since otherwise L would.  Then the centre c of tau' is not in Z and its axis is not Z.  So tau and
   tau' do not commute, and tau' moves beta_i(g): otherwise both would be unipotent on the flag <beta_i(g)> <
   <beta_i(g), c> < Z(E), and would generate a 3-group of order at least 27.  Hence <tau, tau'> = SL_2(3), acting
   naturally on U = <beta_i(g), c> and trivially on Z(E)/U (the kernel of the action on U is unipotent, so it is
   trivial).  Its central involution z centralizes tau, so it normalizes the axis Z.  It is -1 on U, so it inverts
   Z(E)/Z = (U + Z)/Z.
2. By the Frattini argument (as in (A1), for A = Aut_F(E) acting on Z(E)), z = tau^k pi(y) with y in
   N_A(Aut_S(E)).  The 2-part t of y^3 maps to z.
3. E is fully normalized, so receptive.  N_t = M, so t extends to an element t^ of Aut_F(M) that normalizes E.  A
   suitable power of t^ is a 2-element with the same restriction t (t is a 2-element), so t^ may be taken to be a
   2-element.
4. Z(M) = Z: Z(M) <= C_S(Phi), which is Phi in orbit 2 and Phi <x1~> in orbit 1.  An element of Phi is central in M
   only if it lies in Z, since W_X = 0.  When x1 is in X (orbit 1, g in V_2), x1~ is not central in M, because it does
   not commute with x2~.
   Phi(M) Z = <w_o~> Z, and Mbar = M / Phi(M) Z = X + <w_i>.  The commutator map Mbar x Mbar -> Phi(M) Z / Z = <w_o> is
   well defined ([<w_o~> Z, M] <= Z) and Aut(M)-equivariant.  It is non-degenerate on V_o and has radical
   Rad = <gbar, wbar_i>, which is therefore Aut(M)-invariant.
5. Inn(M) is trivial on Mbar.  An element h~ with h in V_i \ <g> acts on Rad as the transvection T : gbar ->
   gbar + f(g, h).  So Aut_S(M) acts on Rad as <T>.  By (A0) and (A1) (M is normal), <T> is a self-normalizing Sylow
   subgroup of the image of Aut_F(M) in GL(Rad) = GL_2(3).  So that image is <T> (`gl23.g`: no other subgroup of
   GL_2(3) has a self-normalizing Sylow 3-subgroup of order 3).
6. t^ normalizes Z(E) and Phi(M) Z, so it acts on the line Z(E) Phi(M) Z / Phi(M) Z of Rad.  This line is isomorphic to
   Z(E)/Z (Z(E) cap Phi(M) Z = Z), so t^ acts on it as -1.  But the image of t^ in GL(Rad) is a 2-element of <T>, so
   it is trivial.

**Lemma T469.**  If S is a descendant of #469 and Aut(S) is a 3-group, then there is no F.

Proof.  Let E = X~ Z be a fully normalized Z-mover.  It is of type B3 (the only configuration of #469), with E1 = N_S(E)
= X~ Phi normal in S, L = SL_2(9), and E = N + T elementary abelian.
1. Z(E1) = Z, since C_S(Phi) = Phi and W_X = 0.  Moreover Z = C_E(E1) = C_E(U) = C_N(U) + T, where U = Aut_S(E) is a
   Sylow subgroup of L.
2. A torus element t of N_L(U), of order 8, acts on E/Z = N/C_N(U) as a scalar of order 8 of GF(9).  t normalizes U,
   so it extends to t^ in Aut_F(E1) (N_t = E1), and t^ normalizes E.
3. E1/Z = X + W, and the commutator map c of E1/Z vanishes on X and on W.  Aut(E1) acts on E1/Z through the group
   A_c of the automorphisms of c.  `heis469.g` checks, for each of the 9 B3 lines:
   * A_c has order 11 520 (= |GammaL_2(9)|; E1/Z with c is the Heisenberg structure over GF(9)).
   * There are exactly 10 c-isotropic planes ("lines").
   * The elements of A_c trivial on W and on (E1/Z)/W form a group R of order 9.
   * Stab_{A_c}(W) normalizes R.
   * R fixes W and is transitive on the other 9 lines.
4. The image of Aut_S(E1) in GL(E1/Z) is trivial on W and on (E1/Z)/W.  Its order is |S : E1| = 9, since C_S(E1/Z) =
   E1 (f(v, .) is non-zero on X for v not in X).  So this image is R.  By (A0) and (A1), R is a self-normalizing Sylow
   subgroup of the image G of Aut_F(E1).  Hence Stab_G(W) <= N_G(R) = R.
5. If G fixes W, then G = R.  Otherwise G is transitive on the 10 lines, and the stabilizer of X has order 9.  Either
   way the stabilizer of the line X = E/Z in G is a 3-group.  But it contains the image of t^, which is non-trivial
   (step 2) and of order prime to 3 after replacing t^ by its 2-part.

**#440 orbit 1 (M4), cases (alpha) and (beta).**  If Aut(S) is a 3-group, M4 is not a Z-mover.  Here E = M4 is normal in S,
and tau = c_{x3~}.
* (alpha): tau acts on W = M4/Phi(M4) as a transvection, and L/C_L(W) = SL_2(3) (Henke, above).  This contradicts
  Lemma N.
* (beta): Phi(M4) = <w1~ z0> Z1 with Z1 = <e1, e2> = Phi(M4) cap Z, and Phi(M4) <= Z(M4), since w1~ is central in M4.
  * A3 (no central lift of x4): Z(M4) = <w1~> Z, and tau is a transvection on it with axis Z.  By Lemma N, L normalizes
    Z.
  * B0-3 with a central lift x4' = x4~ w2~^c and x4'^3 <> 1: Omega_1(Z(M4)) = <w1~> Z, and the same argument applies.
  * B0-3 with x4'^3 = 1:
    * tau is a transvection on Phi(M4) with centre <e1> and axis Z1.  By Lemma N, L acts on Phi(M4) as <tau>, so
      trivially on Z1.
    * On Z(M4)/Phi(M4) = <x4', e3>, tau is trivial or a transvection with centre <e3>.  By Lemma N, L normalizes
      <e3> Phi(M4) = Z Phi(M4).
    * tau and Inn(M4) are trivial on Z Phi(M4)/Z1.  So L is trivial on Z Phi(M4)/Z1 and on Z1, and it normalizes every
      subgroup between Z1 and Z Phi(M4), Z among them.

**M1 (#453 orbit 1, bit 4) is not covered.**  In case B0-3 with x1'^3 = 1, tau acts on Z(M1)/Z1 (Z1 = <e2, e3>) by a
Jordan block of size 3.  A4 and 13:3 are then not excluded.  Lemma N does cover the case x1'^3 <> 1, where
Omega_1(Z(M1)) = <w1~> Z.  The filter does not separate the two cases, so all groups with bit 4 stay in the pipeline.

**Counts** (`pred39.py`; the prediction of |Aut(S)|_{3'} is the ladder's, column 5 of `aut/<PID>_u<i>.txt`):

| family | groups | Aut(S) a 3-group, excluded | left | 3'-parts of \|Aut(S)\| of the groups left |
|---|---|---|---|---|
| q469 | 50 424 | 49 106 | 1 318 | 2: 1 195, 4: 103, 8: 16, 16: 3, 32: 1 |
| q453 | 41 749 | 30 456 | 11 293 | 1 (M1 bit 4): 657, 2: 8 948, 4: 1 411, 8: 228, 16: 39, 32: 7, 64: 3 |
| q440 | 19 332 | 16 248 | 3 084 | 2: 2 844, 4: 231, 8: 9 |

Every 3'-part is a power of 2.  The autpgrp check (`run_aut39.sh`, two workers, about 0.45 s per group) compares column 4 with
column 5 for all 111 505 groups.  It finished on 8 December 2026 at 19:32 UTC (`aut/log.txt`; `aut/<PID>_u<i>.txt`,
fields 3-5: |Aut(S)|, its 3'-part, the 3'-part above): 50 424 + 41 749 + 19 332 = 111 505 lines, as many as the
manifests list, and no difference (checked 13 December 2026).

## Masks
* #469: 1 = flagged, 3 = more than one line.
* #453 orbit 2: 1 and 3 as for #469.
* #453 orbit 1: bit 1 flagged, 2 more than one configuration, 4 M1, 8 a pure point of V1, 16 a pure point of V2.
* #440 orbit 1: 1 | 4 (beta) or 1 | 8 (alpha).
* #440 orbit 2: 1.
* 128 (never set): G1' fails, or P is not a representative of the ladder.

## Ladder, enumeration and units
* `setup39.g` computes the action of Aut(Q) on the multiplicator M (12 x 12 matrices, `mats<PID>.g`) and the central
  automorphisms.
* `ladder39.g` works on the points P (rank P_N = 3) up to G_M x GL_3(3), with normal form (P_N)^T in reduced echelon
  form.  The flag N < N + cubes < M is invariant.  Level 0 is rows 1..4 and level 1 is rows 9..12 (the cubes).  For each
  level-1 orbit (node) the affine action of its stabilizer on the 12 coordinates of rows 5..8 is written to
  `nodes<PID>.txt`; the kernel K acts there by translations.
  * #469: 3 805 nodes.
  * #453: 2 + 10 144 nodes (orbit 1: 2 422, orbit 2: 7 722).
  * #440: 2 + 6 060 nodes (822, 5 238).
  * Logs in `ladder_453_440.log`.
* `enum39.c` (with `grp39.h`, the arithmetic of S in C, and `filt39.h`) finds, for each node, the orbits on
  GF(3)^12/T (T spanned by the translations) by breadth-first search, and tests one point per orbit.  Nodes where
  `f39_node` shows that no completion can be flagged are only counted.

| range | orbits | points mod T | untested (rejected nodes) | survivors and bits |
|---|---|---|---|---|
| #469, all | 12 120 699 | 24 964 605 | 11 970 656 (3 744 nodes) | 50 424 (mask 3: 116) |
| #453 orbit 1 | 6 122 942 | 15 890 742 | 5 610 763 (2 140 nodes) | 18 595 (bit 2: 444, M1: 1 310, V1: 6 036, V2: 11 646) |
| #453 orbit 2 | 24 257 718 | 50 664 042 | 23 701 216 (7 494 nodes) | 23 154 (mask 3: 273) |
| #440 orbit 1 | 1 840 263 | 5 393 142 | 1 623 636 (678 nodes) | 19 332 ((beta): 12 546, (alpha): 6 786) |
| #440 orbit 2 | 16 215 498 | 34 366 518 | 16 148 037 (5 206 nodes) | 22 704 (U33, excluded) |

Each run takes 6-17 s.  The survivor files `surv469.txt`, `surv453_o1.txt` and so on are not committed: they are
regenerated by `enum39 PID nodes<PID>.txt [first last]`, and the units contain them.

**Families** (`run39.sh PID W`, Stage 1a by `unit39.g`; Stage 1b/2 by `scripts/helper_follow.sh q<PID>`):
* The units of the filter (all 111 505 survivors; not run):
  * `units469/u1-u17`: the 50 424 survivors of #469.
  * `units453/u1-u15`: u1-u8 hold the 23 154 survivors of orbit 2 (idx 1..23 154), and u9-u15 the 18 595 of orbit 1
    (idx 23 155..41 749).
  * `units440/u1-u7`: the 19 332 survivors of orbit 1.
* The units run (from 8 December 2026): `units469p/u1-u3` (1 318 groups), `units453p/u1-u23` (11 293) and
  `units440p/u1-u7` (3 084).  These are the lines of the units above that the Aut(S) lemmas leave (`pred39.py`), with
  their original idx, 500 per unit.  `run39.sh` takes them by default (UNITSUF= takes the full units).

Unit lines are "<idx> <36 digits of P> <mask> <node> <orbit size mod T>", 3000 per unit (500 in `units<PID>p`).
`manifest.txt` gives the unit, first and last idx, count, and the sha256 of the uncompressed unit.

## Checks
* `check39.g`, for each parent:
  * Qs/M = Q, |Qs| = |PqPCover(Q)|, M is central elementary abelian, and the nucleus is <m1..m4>.
  * The relators evaluate to m1..m12.
  * Random descendants have order 3^9, rank 4, 3-class 3, S/P_2(S) = Q and |P_2(S)| = 27.
* `arith39.g` / `arithtest.c`: grp39.h agrees with GAP on 3000 random (P, g, h): products, cubes and commutators.
* The numbers of orbits equal the numbers of descendants (above).
* Regression: after the orbit-1 code was added to `filt39.h`, #440 nodes 823..1000 still give the same 888
  survivors.
* `cases39.g`: no open configuration.
* Soundness samples (`enum39 -s N` writes every N-th orbit with its mask, a uniform sample).  Stage 1a on the
  filter-rejected sample groups (mask 0) must reject all of them, and it does: **1 539 of 1 539**.
  * #469: 303.
  * #453 orbit 2: 303.
  * #440 orbit 2: 324.
  * #440 orbit 1: 306.
  * #453 orbit 1: 304 (the 305th line of that sample is a survivor, mask 27, and it passes Stage 1a).
* Stage 1a on samples of survivors:
  * #469: 100 of 100 pass.  Stage 2 of two of them: 0 systems.  The two Stage 1a candidates (orders 3^7 and 3^5)
    together with [S, Aut(S)] do not generate S, so O^3(F) < F always; this is rule (R6) of Stage 1b.
  * #453 orbit 2: 57 of 60 pass.
  * #453 orbit 1: 44 of 120 pass.
  * #440 orbit 1: 5 of 121 pass.
  * #440 orbit 2: 4 of 120 pass (0 systems in Stage 2, see above).
