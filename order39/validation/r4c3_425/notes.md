# The descendants of 729#425 in r4c3 (117 484 863 groups): towards a reduction (started 7 December 2026, 18:55 UTC)

Goal: a reduction like the one for 3^6#122 (`../r3c3_122/notes.md`, 87 994 384 groups -> 724 379), for the largest
parent of r4c3. If it works, the same method may apply to the other large parents of 3-class 3 (r4c3: 729#453
30 380 660, 729#440 18 055 761, 729#469 12 120 699; r5c3: 2187#9131 328 132 998, 2187#9135 98 929 998, ...).
Status (8 December 2026, 03:15 UTC): the filter, the orbit ladder and the enumeration are done (section "State of the
reduction" below); the 333 157 groups left form the family `q425` (Stage 1a units, `run425.sh`).  The case list behind
the filter is written up with proofs in the section "Z-movers"; writing it up found a gap in test II.2(ii) (case A.2*),
fixed in version 2 of the filter, and the enumeration rerun with version 2 leaves the same 425 047 survivors and the
same family `q425`.  The sections after "Z-movers" are the exploratory notes of 7 December.

## State of the reduction (8 December 2026, 01:35 UTC)
* **Filter** (`ladder/filt425.h`, C; `ladder/filt2.py`, the Python prototype): necessary conditions for a saturated
  fusion system F with O_3(F) = 1 on a descendant S, from the case list of the possible "Z-movers" (an essential
  subgroup E with Aut_F(E) not normalizing Z = P_2(S): one exists when O_3(F) = 1, as Z lies in every essential
  subgroup and is characteristic in S).  Bits: 1 G1 fails (C_S(R) > R; such groups are kept), 2 II.0 (E = R),
  4 II.2(i), 8 II.2(ii), 16 II.3 (E = Ahat), 32 I.2-3, 64 I.2-4.  Mask 0: no such F.
  * Correction of 7 December, 21:30 UTC: in I.2-4 the central element of E with image h is x_h + t (t in T), so the
    condition is omega(x_h, x_h') in N_h'(T), not omega(x_h, x_h') = 0.  Checks: C and Python agree on all test
    inputs (`ladder/xtest.py`), and the flags are invariant under G_M: 60 000 pairs (P, P^g) with random g
    (`ladder/randmats.g`, `ladder/invtest.py`), no difference (the uncorrected version differs on 152 pairs).
  * **Version 2 (8 December, 03:00 UTC).**  Writing up the case list (section "Z-movers") showed that II.2(ii) skipped
    a maximal E = <R, a', h> whenever Z <= Phi(E); that is wrong when z_h lies in Z(E) and sigma(h, h') <> 0 (case A.2*,
    where O^{3'}(Aut_F(E)) = SL_2(3) can move Z).  Version 2 flags A.2* under the necessary conditions (K), (C1), (T), (Zc)
    of that section (`a2star`).  Checks: C = Python on 19 339 inputs (`xtest.py`, seed 81); invariance under G_M on
    60 000 pairs (`invtest.py`, seed 82), no difference; the formulas of A.2* against the groups (Phi(E), Z(E) and the
    27 x 4 values per case) on 150 cases (`a2cases.py`, `a2check.g`), no failure.  Version 1: `filt425_v1.h`,
    `filt2_v1.py`.
* **Orbit ladder** (`ladder/ladder425.g`): G_M (soluble, order 2^6 3^11 = 11 337 408, as a pc group through its action
  on 892 vectors) acts on the parameters P; levels L0 (rows 1-5), L1 (row 13), L2 (rows 11, 12), L3 (row 10), and the top
  level (rows 6-9, 12 coordinates) is left to the enumeration, where the central automorphisms (3^5, `ladder/kmats.g`)
  act by translations.  Nodes per level: 16, 102, 5830, 84 667 (`ladder/ladder425.log`, 20 minutes).
* **Enumeration** (`ladder/enum425.c` with the filter): for each of the 84 667 nodes the orbits of its stabilizer on the
  top-level fibre (modulo the translations), and the filter on one point of each orbit.  Result (`ladder/enum_a.log`,
  `ladder/enum_b.log`): **117 484 863 orbits, the number of descendants of 729#425 of order 3^9**, and 425 047 survivors:
  mask 8: 124 980, 2: 91 890, 1: 84 119, 64: 74 237, 16: 34 111, 4: 5 868, several bits: 9 842.
  **Rerun with version 2** (8 December, 03:00-03:10 UTC; `ladder/enum2_a.log`, `ladder/enum2_b.log`, compared by
  `ladder/cmp_v1v2.py`): again 117 484 863 orbits and the same 425 047 survivors (no group lost, none new); the only
  change is that the 5 868 groups of mask 4 now have mask 12 (they satisfy the conditions of A.2*).  So the survivors
  whose mask is not in {2, 4, 6} (the groups not excluded by Lemma II.0 and B1) are, with version 2, exactly the
  333 157 groups of mask other than 2 that make up `q425`.  The unit files keep the masks of version 1 (4 instead of
  12 on those 5 868 lines; the masks are for information only, Stage 1a does not use them).
* **Lemma II.0. R is not essential in any saturated fusion system on a descendant S of 729#425.**  Proof: suppose it is.
  R is abelian, normal in S and F-centric, and Out_S(R) = S/R is elementary abelian of order 27 (Q/Z(Q) has exponent 3 and
  class 1).  By Lemma 1 of the section "Lemmas on essential subgroups" below, L = Aut_F(R) has O^{3'}(L) = SL_2(27) acting
  on R as on the natural module F_27^2.  The central involution of SL_2(27) is characteristic in O^{3'}(L), hence central
  in L, and it acts on R as -1; so H^2(L, R) = 0.  The model G of N_F(R) has C_G(R) = R (O_{3'}(G) = 1 and R = C_S(R)),
  so G is an extension of R by L, which splits: S = R : U with U a Sylow 3-subgroup of SL_2(27), whose elements act on
  F_27^2 as transvections, (u - 1)^2 = 0.  Then S has exponent 3 ((ru)^3 = r^{1 + u + u^2} = r^{(u - 1)^2} = 1) and
  Phi(S) = S' = [R, U] has order 27, so S has rank 6.  But S has rank 4.  Hence the 91 890 groups whose only flag is II.0
  carry no saturated fusion system with O_3(F) = 1.  (Check: Stage 1a rejects all 13 of a sample spread over them, each
  with R as the single candidate, characteristic in S.)  Their list is `units/ii0_excluded.txt.gz`.
  **General form (8 December 2026).** The proof uses only that R is abelian, normal and self-centralizing in S with
  S/R elementary abelian of order 27: *if |S| = 3^9 and E is an abelian normal subgroup of S with C_S(E) = E and S/E
  elementary abelian of order 27, then E is essential in a saturated fusion system on S only if S is isomorphic to
  UT_3(27)* (which has rank 6 and 3-class 2).  (E is F-centric as it is abelian, normal and self-centralizing; the
  groups with a strongly 3-embedded subgroup and elementary abelian Sylow 3-subgroups of order 27 involve L_2(27), and
  a faithful action on a module of order 3^6 forces O^{3'}(Aut_F(E)) = SL_2(27) on the natural module; it contains a
  Sylow 3-subgroup of Aut_F(E), whose order is |S/E| = 27; then the splitting as above.)  Such candidates are frequent
  among the survivors of Stage 1a of r3c3, but there the GL_6(3) tables of Stage 2 already drop them (no SL_2(27)
  among the automizer candidates of an elementary abelian E with this Out_S(E)), so the lemma is not needed as a
  separate filter.  A post-filter of Stage 1a with it (drop such candidates, then (R3), (R3'), (R3a) again), tried on
  80 survivors of q425 on 8 December, rejected none of them: a candidate of order 3^7 with |N_S(E) : E| = 9 is left,
  and only `pattern32.g` removes it.
* **Family q425**: the other 333 157 survivors, in the order of `enum425`, numbered 1 .. 333 157, in 112 units of 3000
  (`units/u<i>.txt.gz`, checked against `units/manifest.txt`).  Stage 1a: `unit425.g` with `run425.sh`; results in
  `data/stage1a/q425/` as for the units of the families; Stage 1b and Stage 2: `scripts/helper_follow.sh q425` (it takes
  a family name from 8 December).  Tests: 40 groups of the masks 1, 4, 8, 9, 16, 24, 32 (7 survive Stage 1a; the same
  lines with and without the radical-chain test, about 2 s per group on a loaded machine); Stage 1b of the 7 survivors:
  5 rejected by the filters before Stage 1b (e34.g, R3a), 2 survive; Stage 2 of one of them gives 0 systems in 1.7 s.
* **The characteristic-subgroup test before Stage 1b (8 December 2026, 20:35 UTC).**  Of the first 1 745 survivors of
  Stage 1a that went through Stage 1b, 1 499 survived it (about 10.6 s each), and Stage 2 rejected every one of them in
  its setup (`the setup gives the answer: 0 systems`, about 2 s; all 1 530 Stage 2 logs of q425 end so).  The reason:
  after the filters `pattern32.g` (the candidates of order 3^7) and `e34.g` (the elementary abelian candidate of order
  3^6) two candidates are left, and a non-trivial subgroup of their intersection is characteristic in S and in both
  (`FS_CharacteristicSubgroupTest` of the package, which the setup of Stage 2 applies to the proto-essential subgroups).
  From 20:35 UTC this test ends the prefilter of Stage 1b (`FS39_PreFilter1b` in `scripts/stage1b.g`, for p-class > 2,
  on the candidates left by `pattern32.g` and `e34.g`), so such a group is rejected before Stage 1b proper.
  * Soundness, as for (R3'): every essential subgroup of a saturated F with O_3(F) = 1 is F-conjugate to a fully
    normalized one that is S-conjugate to a candidate left by the filters.  A subgroup W <> 1 of all those candidates
    that is characteristic in S and in each of them is normal in S, hence characteristic in each S-conjugate as well,
    and it is invariant under Aut_F(S) and under Aut_F(E) for every fully normalized essential E; by Alperin's theorem
    W is normal in F, against O_3(F) = 1.  (R3') is the same argument for the subgroups of `FS38_CharListPlus` only;
    the test of the package runs through all characteristic subgroups of S inside the intersection (through
    generators of Aut(S)).
  * Checks (`prefilter_char/`): on 80 survivors of Stage 1a (40 of u109, 40 of u107, u108, u110) the prefilter rejects
    all 80, in 5.7 s on average (3.4-7.1 s) (FS38_Cheap included; Stage 1b and Stage 2 took about 12.8 s); positive control: all
    17 groups of p-class > 2 with known systems (`data/systems`; those of r3c4 and r4c4 from their codes) are kept.
    Steps on 16 of them (`timing.g`): FS38_Cheap 2.8-3.9 s, Aut(S) 0.4-0.6 s, `pattern32.g` and `e34.g` 0.02-0.17 s, the
    test on the two candidates left 0.7-1.6 s; on all candidates of Stage 1a the test fails, so the filters are needed.
  * Faster form (8 December 2026, 21:44 UTC; `scripts/stage1b.g`, `FS39_CharacteristicSubgroupTestCands`): the
    largest subgroup characteristic in S and in every candidate, computed from the intersection of the candidates by
    X := X meet X^a over generators of Aut(S) and of each Aut(E) until X is stable (the Aut(E) from the records of
    Stage 1a); the test succeeds iff it is not trivial, exactly when the package test does.  23 ms instead of 1.9 s on
    24 survivors of u106, same outcomes there, on 32 survivors of Stage 1b of q453/q469 and on the 17 groups with
    known systems (`prefilter_char/README.md`).
* **Stage 1a with the prefilter of Stage 1b in one process (`unit425b.g`, from 8 December 2026, 20:47 UTC).**  For a survivor the
  follow loop computed the candidates of Stage 1a a second time (about 3 s of about 5 s per survivor).  `run425.sh`
  now runs `unit425b.g` in the context of `scripts/stage1b2_batch.g`: Stage 1a as before (FS38_Cheap with the shortcuts
  with the same outcome, without the caches of `scripts/stage1a.g`), and for each survivor the prefilter of Stage 1b on
  the same group with the candidates just computed; its rejections become the part file
  `data/stage1b/q425_partu<i>of1.txt` (lines of Stage 1b) when the unit is done, which the follow loop merges.  The
  survivors it keeps go through Stage 1b and Stage 2 in the follow loop as before.  The switch came during u106, which
  resumed at its group 2668 with the new runner (the 2667 groups before have no such lines; the follow loop treats
  them).  Check (`prefilter_char/README.md`): on the first 60 groups of u109 and the first 20 of u107 the Stage 1a lines
  (without the time) and the code lines are those of the finished units, and the prefilter rejects all 20 survivors.

## Z-movers: the case list behind the filter (8 December 2026)
Notation as in the sections below: Z = P_2(S) (order 27, central), Phi = Phi(S) (elementary abelian of order 3^5),
R = <Phi, y> (abelian of order 3^6, the preimage of Z(Q)), Ahat = <b, c, R> (the preimage of the abelian maximal subgroup A
of Q), V = S/Phi, U = <b, c>, z_u = [u, a] for u in U (z_b = z1, z_c = z2, so Phi/Z = {z_u Z}).  For t in S,
N_t : R/Z -> Z, r -> [r, t], is linear in r and in t mod R: N_t(y^{r_y} z_u) = r_y gamma(t) + beta(z_u, t) with
beta(z_u, a^alpha v) = alpha tau(u) + sigma(u, v).  omega is the commutator form on A = Ahat/Z, kappa the cube map (it depends
only on x Phi, and is linear on Ahat).  Isotropy: [alpha a + v, alpha' a + v'] = z_{alpha' v - alpha v'} mod Z, so two elements
of S \ R commute modulo Z iff both lie in Ahat or they span the same line modulo R.  Throughout, F is saturated on S with
O_3(F) = 1, and **G1** holds: C_S(R) = R, i.e. N_t <> 0 for t outside R (a group failing G1 gets bit 1 and is kept).
Henke's theorem is used in the form of the section "Lemmas on essential subgroups", W = E/Phi(E) (faithful for Out_F(E)).

**Lemmas.**
* **Lemma Z.** Some fully normalized essential E has L = O^{3'}(Aut_F(E)) not normalizing Z (a *Z-mover*).  By AKO Thm
  I.3.5, F is generated by Aut_F(S) and the groups O^{3'}(Aut_F(P)) (P fully normalized essential); Z is characteristic in
  S and lies in every essential subgroup (Z <= Z(S) <= P); if all these groups normalized Z, Z would be normal in F.
* **Lemma Mov.** If X char E, Z <= X, and 1 = X_0 <= ... <= X_k = X are characteristic in E with [X_i, N_S(E)] <= X_{i-1},
  then L centralizes Z: in the image of Aut_F(E) in Aut(X) the subgroup acting trivially on the factors is a normal
  3-subgroup containing the image of the Sylow subgroup Aut_S(E), so it contains the image of L, and it centralizes Z.
* **Lemma C.** If g in N_S(E), [E, g] <= Z(E) and [Z(E), g] = 1, then g in E (c_g lies in the stability group of
  1 <= Z(E) <= E, a normal 3-subgroup, so in Inn(E)).  (Rad): likewise g in N_S(E) \ E cannot act trivially on the factors
  of a characteristic series of E.  **(C3)**: R and Phi normalize E ([E, R] <= Z), and E cap R = C_R(Z(E)), the
  intersection of the ker N_t over t in Z(E) (Lemma C for one inclusion, R abelian for the other).
* **Lemma P.** If G has a strongly 3-embedded subgroup M and N_1, N_2 are normal with N_1 cap N_2 = 1, one of them is a
  3'-group (N_1 x N_2 is normal; a normal subgroup N of order divisible by 3 has the strongly 3-embedded subgroup N cap M,
  and X x Y with 3 dividing |X| and |Y| has none: one containing a Sylow subgroup P_X x P_Y contains N(P_Y) >= X and
  N(P_X) >= Y).  For G = Out_F(E) and an invariant series 0 < M < E/Phi(E),
  C_G(M) cap C_G((E/Phi(E))/M) is a normal 3-subgroup, hence 1.
* **Henke, consequences.** If 1 <> A <= Out_F(E) is elementary abelian with |W : C_W(A)| <= |A|, then L/C_L(W) = SL_2(3^n)
  with W/C_W(O^3(L)) natural, and (H1) 3^n = |Out_S(E)| and A is a Sylow subgroup (|W : C_W(A)| >= 3^n); (H2) every
  3-element u <> 1 of L has |[W, u]| >= 3^n; (H3) for n = 2, W = N_W + T_W with N_W natural and T_W = C_W(L) (an element of L
  mapping to -1 acts as -1 on N_W and trivially on C_W(O^3(L)); SL_2(9) is perfect), and the same for n = 1 when some
  3-element u has |[W, u]| = 3 (with N_W = [W, O^3(L)]).  The L-submodules of N_W + T_W are N' + T' with N' in {0, N_W}.

**Cases.** Let E be a Z-mover.  A: Z(E) <= R, so R <= E by (C3).  B1: Z(E) not in R, E not in Ahat.  B2: Z(E) not in R,
E <= Ahat.
* **B1 is impossible.**  For g in Z(E) \ R and e in E \ R, [e, g] = 1 gives eR in <gR> by isotropy; so g is outside Ahat
  and E = <g> K with K = C_R(g) (C3), abelian.  Out_R(E) = R/K is an offender (C_E(R) = K, |E : K| = 3), (H2) gives
  3^n <= |[E, r]| = 3, so |Out_S(E)| = 3 and rank N_g = 1; then ker N_g contains some z_h (h in U \ 0), and h normalizes E
  ([g, h] in z_h^{+-1} Z <= K), so |N_S(E) : E| >= |<g, h> R : <g> K| >= 9.  (Test II.2(i), bit 4: the configuration of
  B1 with rank N_x = 1, not needed.  Its "sharp" conditions are (K), (C1), (T) of A.2* below with x = l1, v = l2, p = m1,
  without (Zc) and with a plane of dimension exactly 2 in (T).)
* **A.0 (E = R) is impossible**: Lemma II.0 (test II.0, bit 2: the conditions of Lemma 1).
* **A.1 (R <= E, |S : E| = 9) is impossible.**  E = <s> R is normal in S, Out_S(E) = S/E = 3^2, Z(E) = K = C_R(s) (G1),
  E' = N_s(R), Phi(E) = <E', kappa(s), kappa_y> <= Z, rk = rank N_s, d = dim Phi(E).
  rk = 3: Z(E) = Z.  rk = 2: R/K is the only isotropic plane of E/K, so R is characteristic; if d = 3, Phi(E) = Z;
  otherwise Phi(E) = E', Out_S(E) is an offender on R/E' (order 3^4, [R/E', S] <= Z/E' of order 3; the kernel on R/E' is a
  3'-group), and (H2) for SL_2(9) needs |[R/E', u]| >= 9.  rk = 1: Out_S(E) meets C_G(E/K) (E/K = 3^2), so by Lemma P,
  C_G(K/Phi(E)) is a 3'-group and Out_S(E) acts faithfully on K/Phi(E), an offender as [K, S] <= Z.  d = 3: Phi(E) = Z.
  d = 2: the natural SL_2(9)-module (dimension 4) is not a quotient of K/Phi(E) (dimension 3).  d = 1: K/E' is natural for
  L = SL_2(9), L acts trivially on E/K (the image of C_G(E/K) in G/C_G(K/E') is normal and contains a 3-element, so it
  contains SL_2(9) and C_G(E/K) a Sylow subgroup), and by (H3) E/E' = K/E' + T_E with T_E = C(L)
  mapping onto E/K; an element t of the preimage of T_E in sK is outside R with [t, S] <= E' <= Z, so tZ in Z(Q) = R/Z.
* **A.2 (E = <R, a', h>, maximal, E <> Ahat): test II.2(ii), bit 8.**  h in U \ 0, h' a complement, a' = a + j h' (12 groups);
  Z(E) = K_E = C_R(a') cap C_R(h) (by B1), Out_S(E) = <h'>, [a', h] = z_h^{-1} zeta_0, and Phi(E) = <z_h zeta_0> Z_0(E) with
  Z_0(E) = Phi(E) cap Z = <N_a'(R), N_h(R), kappa(a'), kappa_h, kappa_y> (the cubes of <a', h, y> span <kappa(a'), kappa_h,
  kappa_y, N_a'(z_h), N_h(z_h)>).  If K_E = Z, Z(E) = Z.  Lemma Mov with 1 <= D = Z(E) cap Phi(E) <= O = Omega_1(Z(E))
  <= Z(E): [Z(E), S] <= Z <= O; [O, S] <= D iff N_h'(O) <= Z_0(E); [D, S] = 1 unless z_h in K_E and sigma(h, h') <> 0
  (D = Z_0(E) or <z_h> Z_0(E)).
  **A.2\* (the correction of version 2).**  Version 1 skipped E when Z_0(E) = Z.  That is right when z_h is not in Z(E)
  (then Z = Phi(E) cap Z(E)) or sigma(h, h') = 0 (then the chain applies), not otherwise: if Z_0(E) = Z, z_h in Z(E) and
  sigma = sigma(h, h') <> 0, then Phi(E) = <z_h> Z <= Z(E), E has class 2, h' is a transvection on W = <a', h, y, z_h'> mod
  Phi(E) ([W, h'] = <z_h'>), so L = SL_2(3), W = N_W + T_W by (H3), Phi(E) = N_Phi + T_Phi (an L-quotient of Lambda^2 W + W
  by the commutator and cube maps, so semisimple, with [Phi(E), h'] = <sigma>), and Z = C_Phi(E)(h') = <sigma> + T_Phi is
  not L-invariant: no characteristic X >= Z gives Lemma Mov.  Necessary conditions, from the L-equivariance of the
  commutator map Lambda^2 W -> Phi(E) and the cube map W -> Phi(E), with T_W = <y + p z_h', h + q z_h'> and
  N_W = <z_h', n_2 = a' + x y + v h> for some p, q, x, v: (K) the cube map kills N_W (it kills z_h'):
  kappa(a') + x kappa_y + v kappa_h = 0; (C1) [n_2, y z_h'^p] = 1 (c(., t) : N_W -> Phi(E) is an L-map killing z_h'):
  gamma(a') + p N_a'(z_h') + v gamma(h) + v p sigma = 0; (T) kappa_y, kappa_h (cubes of T_W), [z_h', n_2] = N_a'(z_h') + v sigma
  (in c(Lambda^2 N_W)) and [y z_h'^p, h z_h'^q] = gamma(h) + p sigma lie in T_Phi = C_Phi(E)(L), a plane of Z without sigma;
  (Zc) Z(E)/Phi(E) <= T_W cap R/Phi(E), i.e. ker N_a' cap ker N_h <= <z_h, y + p z_h'> in R/Z (`a2star` in filt425.h).
* **E = Ahat (A.3, and B2 with E = Ahat): test II.3, bit 16.**  Phi(Ahat) = <w, gamma_b, gamma_c, sigma, kappa_b, kappa_c,
  kappa_y> <= Z.  If Phi(Ahat) = Z or Z(Ahat) = Z, Z is characteristic.  Otherwise Lemma Mov with 1 <= Phi(Ahat) <=
  Omega_1(Z(Ahat)) <= Z(Ahat): the test flags iff [Omega_1(Z(Ahat)), a] is not in Phi(Ahat) or [Z(Ahat), a] is not in
  Omega_1(Z(Ahat)).
* **B2 with E < Ahat.**  Ahat <= N_S(E) (Ahat' <= Z).  Y = Z(E)R/R <> 0 and E_U = ER/R are subspaces of U, and
  K_E = E cap R = intersection of the ker N_u over u in Y (C3).  R acts on E with C_E(R) = K_E (G1) and
  [E, r] = {N_u(r) : u in E_U}, so Out_R(E) = R/K_E is an offender when |E : K_E| <= |R : K_E|; then by (H1)
  N_S(E) = RE contains Ahat, so E_U = U, and by (H2) 3^n <= |[E, r]| <= 9.
  (a) Y = U: E = <x_b, x_c> K_E with x_b, x_c central, abelian, K_E/Z = ker N_b cap ker N_c of dimension k.  k = 0:
  Out_R(E) of order 27 is an offender, against 3^n <= 9.  k = 2: N_b, N_c (non-zero by G1) have the same kernel, so
  N_u = lambda(.) n_u for all u in U with n : U -> Z injective (G1); sigma(b, c) = sigma(c, b) forces lambda(Phi/Z) = 0, so
  sigma = 0 and tau, sigma span at most a plane, but they span Z = P_2(S).  **k = 1: test I.2-3, bit 32**: E/Z =
  <t, x1, x2>, n = 2, and by (H1)-(H3) [W, r] = [E, r] Phi(E)/Phi(E) has order 9 and is the same for all r in R \ K_E
  (= C_{N_W}(Out_S(E))), so |Phi(E)| <= 3; by dimensions C_W(Out_R(E)) = K_E/Phi(E), so no x_u (u <> 0) has
  [x_u, R] <= Phi(E); if |Phi(E)| = 3, Omega_1(E)/Phi(E) is an L-invariant hyperplane, so it is N_W, and kappa(t) <> 0
  (otherwise 0 <> T_W <= K_E/Phi(E) <= N_W).
  (b) Y = E_U = <h>: E = <x_h> K_E is abelian, |E : K_E| = 3, Out_R(E) is an offender, but N_S(E) >= Ahat > RE.
  (c) Y = <h>, E_U = U: E = <x_h, x_h'> K_E, K_E/Z = ker N_h, rk = rank N_h.  rk = 3: E is abelian, so Y = U.  rk = 2:
  |E| = 3^6, Out_R(E) of order 9 is an offender, n = 2, C_W(Out_R(E)) = K_E/Phi(E) by dimensions does not contain x_h, so
  the L-module Z(E)/Phi(E) contains N_W, |E : Z(E)| <= 3^{2 - dim Phi(E)}, E is abelian and Y = U.  **rk = 1: test I.2-4,
  bit 64**: E/Z = <t1, t2, x_h, x_h'> (T = ker N_h = <t1, t2>, x_h = h + lambda r0, x_h' = h' + mu r0); the central element
  with image h is x_h t (t in T), so omega(x_h, x_h') is in N_h'(T); Phi(E) = <N_h'(T), kappa(x_h), kappa(x_h'), kappa(T)>
  <> Z; and (Rad) for r0 in Ahat \ E on 1 <= Phi(E) <= Omega_1(Z(E)) <= Z(E) <= E: some e in Omega_1(Z(E)) has [e, r0]
  outside Phi(E).

**Conclusion.** If S satisfies G1 and carries a saturated F with O_3(F) = 1, then the Z-mover is of type A.2, E = Ahat,
B2(a) with k = 1 or B2(c) with rk = 1, and the corresponding test flags S (version 2 of the filter).  So a group of mask 0
carries no such F, and neither does a group whose only bits are among 2 (Lemma II.0) and 4 (B1).

**Refinement of I.2-4 (9 December 2026; `i24/`).**  In B2(c) with rk = 1, suppose sigma(h, .) = 0, i.e. N_h(z_u) =
sigma(u, h) = 0 for all u.  Then E is not essential.
* *Structure.*  T = ker N_h contains Phi/Z, so T = Phi/Z (both have dimension 2), K_E = Phi, r0 = y, and
  E = <x_h, x_h'> Phi with x_h = h y^lam and x_h' = h' y^mu.  The element a normalizes E: [x_h, a] = z_h modulo Z lies
  in Phi, likewise for x_h', and [Phi, a] <= Z.  So N_S(E) = S, and Out_S(E) = <aE, yE> is elementary abelian of order
  9 (cubes lie in Z).
* *Z.*  Z = [Phi, S] is spanned by tau(U) and sigma(U, U) = <sigma(h', h')>.  So tau(h), tau(h'), sigma(h', h') form a
  basis of Z; in particular dim tau(U) = 2.
* *The action on W = E/Phi(E).*  Here Phi(E) <= Z, and Phi(E) <> Z (if Phi(E) = Z, Z is characteristic in E and E is
  not a Z-mover; the test skips that case).
  * y: [x_h, y] = gamma(h)^-1, [x_h', y] = gamma(h')^-1 and [Phi, y] = 1.  So (y - 1)^2 = 0, and rank(y - 1) is the
    dimension of gamma(U) Phi(E)/Phi(E).
  * g = a y^i (i = 0, 1, 2): (g - 1) x_h = z_h c with c in Z, and (g - 1) z_h = [z_h, a] = tau(h).  So
    (g - 1)^2 x_h = tau(h) and (g - 1)^2 x_h' = tau(h') modulo Phi(E), and the image of g - 1 contains z_h and z_h'
    modulo Z.
* *The pattern.*
  * If tau(U) is not in Phi(E), then (g - 1)^2 <> 0 for the three subgroups <a y^i>, while (y - 1)^2 = 0.
  * If tau(U) <= Phi(E), then Phi(E) = tau(U).  In that case rank(y - 1) <= dim Z/tau(U) = 1, while rank(g - 1) = 2
    for the other three.
  * Either way the Jordan types on W of the four subgroups of order 3 of Out_S(E) split 1 + 3, which `pattern32.g`
    excludes (A_6, L_3(4), M_11: fusion pattern [2, 2] or [4]).  The exception is when y acts trivially on W.  Then
    the image of y lies in the normal 3-subgroup C_{Out_F(E)}(W), against O_3(Out_F(E)) = 1.
* *Version 3 of the filter.*  `t_I24` skips the lines h with sigma(h, .) = 0 (`i24/filt425_v3.h`, switch
  I24_PATTERN).  On the 333 157 groups of q425 the flags of version 2 and version 3 differ as follows:
  * 28 743 groups go from mask 64 to mask 0 (list `i24/new0_idx.txt`), and these are excluded;
  * 360 groups go from mask 80 to mask 16;
  * every other group keeps its mask.
* *Checks* (`i24/check.g`, outputs `i24/check.run`, `i24/checkA2.run`, `i24/checkC2.run`).  The claim is that
  |E| = 3^7, N_S(E) = S, and `FS39_Pattern32Candidates( S, E ) = []` or y acts trivially on W.  It was tested on every
  E = <h y^lam, h' y^mu, Phi> with Phi(E) <> Z, for every h with rank N_h = 1 and sigma(h, .) = 0:
  * 300 random parameter sets with sigma(b, .) = 0 and gam_b <> 0: 360 subgroups, all as claimed;
  * 40 groups spread over the 28 743: 107 subgroups, all as claimed.
  * Stage 1a and the prefilter of Stage 1b on 12 of those 40: three are rejected by Stage 1a and nine by the
    prefilter.  `pattern32.g` drops their candidate of order 3^7 with |N_S(E) : E| = 9, and `e34.g` drops the
    rest.
  * The same on 60 more of the 28 743 (`i24/sample2_lines.txt`): 44 are rejected by Stage 1a, 16 by the prefilter,
    and none is kept.
* *Use.*  From 9 December 2026 the runner of the units (`unit425b.g`) writes the Stage 1a line
  `idx;reject;I.2-4 refinement ...` for the groups of `i24/new0_idx.txt` without computing them.

**Refinement of I.2-4, second step (9 December 2026; `i24/`).**  Let E be as in test I.2-4 with sigma(h, .) <> 0, so
that N_S(E) = Ahat and Out_S(E) = <t>, t = c_{r0}, has order 3.  Write W = E/Phi(E).

*Lemma (transvection).*  If [W, t] = <N_h(r0), N_h'(r0)> Phi(E)/Phi(E) has order at most 3, then E is not essential.
This always holds when |Phi(E)| = 9, because then [E, r0] <= Z and |Z : Phi(E)| = 3.

*Proof.*  Suppose E is essential in a saturated F.  As usual E may be taken fully normalized: otherwise an F-conjugate
of E is normal in S, and those are the subgroups of part II.
* *The module.*  Out_F(E) acts faithfully on W and has a strongly 3-embedded subgroup, and <t> is a Sylow
  3-subgroup.  [W, t] <> 0, since otherwise t lies in the normal 3-subgroup C_{Out_F(E)}(W).  So t is a transvection:
  |W/C_W(t)| = 3 = |Out_S(E)| and [W, t, t] = 0.
* *Henke.*  By Henke's theorem (Recognizing SL_2(q) in fusion systems, J. Group Theory 13 (2010)):
  * L = O^{3'}(Out_F(E)) is isomorphic to SL_2(3), and V = [W, L] is a natural module;
  * W = V + C_W(L), the sum being direct because the central involution of L acts as -1 on V;
  * let phi be that central involution, lifted to an involution in Aut_F(E): it is -1 on V, trivial on C_W(L), and
    commutes with t modulo Inn(E).
* *Position of Z and T.*  Z is central, so Z/Phi(E) <= C_W(t) = C_W(L) + C_V(t).  Moreover C_V(t) = [V, t] = [W, t] <=
  Z/Phi(E), because [x_h, r0], [x_h', r0] lie in Z and [T, r0] = 1.  Hence:
  * Z/Phi(E) = [W, t] + (Z/Phi(E) cap C_W(L)), so phi(Z) = Z;
  * V is not contained in Z/Phi(E), since t acts non-trivially on V;
  * so the (-1)-eigenspace of phi on E/Z is V/[W, t], a line <n>;
  * T Phi(E)/Phi(E) <= C_W(t), so T lies in the (+1)-eigenspace, and therefore n is not in T = (E/Z) cap (R/Z).
* *Extension.*  phi centralizes Out_S(E), so N_phi = N_S(E) = Ahat, and phi extends to phihat in Hom_F(Ahat, S).
  * Its image lies in N_S(E) = Ahat, so phihat is in Aut_F(Ahat); replace it by a power of 2-power order.
  * phihat c_{r0} phihat^-1 = c_{r0} modulo Inn(E) and C_Ahat(E) <= E, so phihat(r0) lies in r0 E; thus phihat is
    trivial on Ahat/E.
  * Therefore phihat acts on A = Ahat/Z as a reflection alpha(v) = v + f(v) n with f(n) = 1, f(T) = 0 and n outside R/Z.
* *Notation.*  Let x be the action of a on A (b -> b + z1, c -> c + z2, R/Z fixed), and N = x - 1, with image Phi/Z
  and kernel R/Z.
* *Case A: phihat normalizes Aut_S(Ahat).*
  * Ahat is normal in S, hence fully normalized, so phihat extends to phitilde in Aut_F(S).
  * phitilde(a) lies in a^eps Ahat, so modulo Z we get alpha N = eps N alpha.
  * This is impossible.  Applied to v in R/Z it gives f(R/Z) = 0; then v in ker f outside R/Z gives eps = 1; and v = n
    gives N(n) = -N(n), against N(n) <> 0.
* *Case B: phihat does not normalize Aut_S(Ahat).*
  * Out_S(Ahat) = <abar> is a Sylow 3-subgroup of Out_F(Ahat), of order 3.  So D = <abar, abar^phihat> has
    |D|_3 = 3 and D <> <abar>.
  * D centralizes Z, and the kernel of Out(Ahat) -> GL(A) x GL(Z) is a 3-group.  So the image <x, alpha x alpha> of D
    in GL(A) has the same two properties.
  * This is impossible.  M = Phi/Z + <n> is invariant, and x, alpha x alpha act on it as transvections with centres
    N(n) and alpha(N(n)).
  * The two pairings both equal f(N(n)).  If f(N(n)) = 0, the transvections commute, so the group is a 3-group (it is
    trivial on A/M).
  * Otherwise the group induces SL_2(3) on <N(n), n> with kernel K_0, a 3-group.  If K_0 = 1, the generators x and
    alpha x alpha would be conjugate to each other's inverses, as in SL_2(3).  But they induce the same transvection
    v -> v + N(v) on A/<N(n), n>, and it is not trivial because Phi/Z is not contained in <N(n), n>.  The image of
    the group there is abelian, so this transvection would equal its inverse.  So K_0 <> 1 and |D|_3 >= 9.
* So E is not essential.
* *Check of the two facts.*  `i24/refl.g` checks both facts over all 8748 reflections of A with (-1)-vector outside
  R/Z: alpha N = +-N alpha never holds, and <x, alpha x alpha> always has order 9 or 72.

*Version 4 of the filter.*
* `t_I24` skips E when <Phi(E), N_h(r0), N_h'(r0)> has dimension at most dim Phi(E) + 1 (`i24/filt425_v4.h`, switch
  I24_TRANSV, driver `i24/cmp4.c`).
* On the 333 157 groups bit 64 disappears:
  * 45 494 groups go from mask 64 to mask 0 (list `i24/new0b_idx.txt`), and these are excluded;
  * 186 groups go from 65 to 1, 1396 from 72 to 8, 883 from 80 to 16, 137 from 81 to 17, 56 from 88 to 24, and 14
    from 89 to 25;
  * every other group keeps its mask.
* With the 28 743 groups of the first step, 74 237 groups now have mask 0.

*Checks.*
* Stage 1a and the prefilter of Stage 1b on 60 random groups of the 45 494 (`i24/sample3_lines.txt`, function
  `I24RunC` of `i24/check.g`, output `i24/checkC3.run`): 20 are rejected by Stage 1a, 40 by the prefilter, and none
  is kept.
* 11 561 groups of the list had been computed before the lemma (units 106-112 and the first 1050 lines of unit 105).
  Stage 1a rejected 4413 of them, the prefilter of Stage 1b 2389, and Stage 2 found no systems on the 1511 that Stage
  1b kept; the other 3248 were still waiting for Stage 1b on 9 December, 02:15 UTC.  None of this contradicts the
  lemma.
* The proof itself, on actual groups, with the automorphism groups computed by GAP (`i24/lemmaT.g`; outputs
  `i24/lemmaT.run` for the 16 groups of `i24/sample4_lines.txt` and `i24/lemmaT_142561.run` for group 142561).  For
  each subgroup E of version 3 of the filter on which r0 acts as a transvection (at most two per group):
  * it takes every involution of Out(E) that centralizes tbar = c_{r0} and whose commutator space on W has dimension
    2 and contains [W, t] (the central involution of L has this shape), and lifts it to an involution of Aut(E);
  * it computes all extensions phihat of the lift to Ahat = <E, r0> that have 2-power order;
  * for every phihat it checks that phihat(Z) = Z and that phihat acts on A as a reflection whose (-1)-vector is
    outside R/Z;
  * for every phihat (for 142561: those of 6 random involutions) it decides which case holds.  In Case A it looks for
    an extension to S, and in Case B it computes |D| for D = <c_a, c_a^phihat> Inn(Ahat)/Inn(Ahat).
* Results (the run on the 16 groups finished on 9 December, 03:49 UTC): group 142561 and the 16 groups of
  `i24/sample4_lines.txt`.  The 16 groups have 32 subgroups E (two each), all with |Phi(E)| = 9; group 142561 has
  one more.
  * |Out(E)| takes six values: 8 264 970 432 (18 subgroups E of the 32), 644 667 693 696 (4), 918 330 048 (4),
    1 377 495 072 (2), 2 754 990 144 (2), 459 165 024 (2).  C(tbar) has 243 involutions of the shape above for 28
    of the subgroups E, and 729 for the other 4.  Each such involution has exactly 9 extensions phihat of 2-power
    order.
  * No phihat violates the structure (phihat(Z) = Z, and a reflection on A with (-1)-vector outside R/Z).
  * Case A never occurs.  In Case B, |D| is 9 or 72 (2 subgroups E), 27 or 1944 (18), or 27 or 648 (12), so
    |D|_3 >= 9 every time.

*Use.*  From 9 December 2026 (02:09 UTC) the runner of the units (`unit425b.g`) writes the Stage 1a line
`idx;reject;I.2-4 transvection lemma ...` for the groups of `i24/new0b_idx.txt` without computing them.  Of the
45 494, 33 933 had not been computed yet (in units 17-104 and the rest of unit 105).

**Stage 1a in two passes (9 December 2026, 10:40 UTC).**  From then on the runner of the units (`unit425b.g`) reads
`scripts/stage1a_cache.g` (candidate cache only) and `scripts/stage1a_lazy.g`.  Rule (R3) is tried before the
automorphism step, and |Aut(E)| is kept under the presentation of E.  The decisions are those of FS38_Cheap, and the
survivors have the same lines.  A rejection by (R3) found before the automorphism step carries the note
"[(R3) before the automorphism step; k of n candidates decided]", often where the old line said "no candidate
essential subgroup".  On 180 groups of units 95, 40 and 101 the time went from 517 s to 370 s
(`validation/stage1a_lazy/README.md`).  Units started before 10:40 UTC finish with the old code.

**Aut(E) carried over (9 December 2026, 10:57 UTC).**  From then on `scripts/stage1a_lazy.g` also carries Aut(E)
over from the first candidate with the same presentation in the GAP process (FS39_LZ_TRANSPORT): the isomorphism
between the canonical pcgs maps the generators of Aut(E) to generators of Aut(E').  The decisions and lines are the
same; on unit 40 (60 survivors) all 122 automorphism groups carried over agreed with autpgrp.  Unit 102 (308 of 3000
groups done) was stopped at 10:49 UTC and resumes with the new code after unit 104
(`validation/stage1a_lazy/README.md`, "Aut(E) carried over").

## The parent
Q = SmallGroup(729, 425) (checked in GAP, `q425.g`): exponent 3, class 2, rank 4, |Q'| = |Phi(Q)| = 9,
|Z(Q)| = 27, |Aut(Q)| = 2^6 3^14. Of the 40 maximal subgroups exactly one is abelian, and it is elementary abelian; of
the 130 subgroups of order 81 above Phi(Q), 22 are abelian. Elements outside Phi(Q): 18 central, 216 with |[Q, y]| = 3,
486 with |[Q, y]| = 9.
So Q = A : <a> with A = <b, c, z1, z2, y> = 3^5 and [b, a] = z1, [c, a] = z2, y central: a acts on A with Jordan type
(2, 2, 1), and Q = M x <y> with M = 3^4 : C3 of order 243.

## The descendants
S of order 3^9 with S/Z = Q, Z = P_2(S) of order 27, central and elementary abelian. As in Lemma 1 of the 3^6#122
notes: Phi = Phi(S) is elementary abelian of order 3^5 (commutators have order 3, cubes lie in Z), and for x in
S \ Phi the map ad_x : Phi -> Z, u -> [u, x], is a homomorphism vanishing on Z. As Phi/Z = Phi(Q) has order 9,
|[Phi, x]| <= 9 for every x.

## Lemmas that carry over (E an essential subgroup of a saturated F on S, fully normalized)
* E contains Z(S), hence Z, and Phi normalizes E ([E, Phi] <= Z).
* (Lemma 3 of the 3^6#122 notes, first part) C_Phi(Z(E)) <= E. So either Phi <= E (when Z(E) <= Phi), or there is
  y in Z(E) \ Phi, and then E <= C_S(y). Unlike 3^6#122, C_S(y) need not be abelian here.
* (Lemma A of ../validation/c3plan) If Phi <= E, then Phi and Z are not both Aut_F(E)-invariant: otherwise N_S(E)
  acts trivially on the factors of E >= Phi >= Z >= 1 ([E, S] <= Phi, [Phi, S] <= Z), so it lies in O_3(Aut_F(E)).
* If every essential subgroup contains Phi and leaves it invariant, Phi is normal in F (Alperin), so O_3(F) <> 1.
  So some essential E does not contain Phi, or contains Phi and moves it. In the second case, with alpha in Aut_F(E)
  and Phi alpha <> Phi (both normal in E and elementary abelian of order 3^5):
  * |Phi Phi alpha| = 3^6: x in Phi alpha \ Phi has x^3 = 1 and |[Phi, x]| <= 3 (a "good" element, as for 3^6#122);
  * |Phi Phi alpha| = 3^7: the plane (Phi Phi alpha)/Phi of V = S/Phi is abelian in Q (one of the 22), and its
    elements x in Phi alpha have x^3 = 1;
  * |Phi Phi alpha| = 3^8: E is the preimage of the abelian maximal subgroup A of Q.
  Unlike 3^6#122, the second and third cases are not excluded by the commutator map, as Q has abelian planes and an
  abelian maximal subgroup.

## Random descendants (../validation/c3plan, 2 December 2026)
40 random descendants (weighted by orbit length): all rejected by Stage 1a, 34 with no candidate, 4 by a
characteristic subgroup of order 729 and 2 by one of order 3 (rule (R3)). The candidates that reach the tests through
characteristic series (18-28 S-classes per group) are all rejected there (stability kernel or the order of Aut(E)).
Caution: groups with large automorphism groups (small orbits), which are the likely ones to carry systems, are rarely
sampled in this way.

## Random descendants with the candidates kept by Stage 1a (7 December 2026, 19:20 UTC; `sample_cands.g`, `sample_cands_1.out`)
300 random descendants (seed 1, weighted by orbit length), all rejected by Stage 1a: 289 with no candidate, 7 by (R3) with the
single candidate R = <Phi, y> (elementary abelian of order 3^6, normal, Out_S = 3^3; this needs y^3 = 1, see below),
3 by (R3) with a single abelian candidate C9 x 3^4 not in Ahat (|E meet Phi| = 81, Out_S = 3^2), and 1 (sample 125) with two
candidates: Ahat (Out_S = C3) and an abelian C9 x 3^4 inside Ahat (|E meet Phi| = 81, Out_S = 3^2, N_S(E) = Ahat).
Every group with a candidate has a good element (y^3 = 1 gives the 486 good elements of the cosets y^{+-1} Phi).

## Structure of the descendants (7 December 2026, 19:20 UTC)
Generators a, b, c, y of S lift those of Q (z1 = [a, b], z2 = [a, c] mod Z, all other commutators of generators in Z).
* Phi is elementary abelian (Phi = S'S^3, [P_1, P_1] <= P_3 = 1, x^3 in Z as Q has exponent 3, and [x, s]^3 = [x^3, s] = 1),
  Z = P_2(S) = [Phi, S] (Phi^3 = 1), and the cube map x -> x^3 depends only on x Phi.
* beta : Phi/Z x V -> Z, (u, s) -> [u, s], is bilinear. Hall-Witt (gamma_4(S) = 1) gives the Jacobi identity on the weight-3
  commutators: (a, b, y) gives [z1, y] = 1, (a, c, y) gives [z2, y] = 1, and (a, b, c) gives [z1, c] = [z2, b]. So **y centralizes Phi**
  and beta is given by sigma : Sym^2<b, c> -> Z, sigma(u, v) = [[a, u], v], and tau : <b, c> -> Z, tau(u) = [[a, u], a]: 3 + 2 = 5
  vectors spanning Z, matching the nucleus of rank 5. The other 8 coordinates of the multiplicator: [b, c], [a, y], [b, y], [c, y]
  and the cubes of a, b, c, y. Write gamma(s) = [y, s] (linear on V, gamma(y) = 0).
* R = <Phi, y> (the preimage of Z(Q)) is abelian of order 3^6 and characteristic; it is elementary abelian iff y^3 = 1.
* Every subgroup E with Z <= E <= Ahat is normalized by Ahat (Ahat' <= Z, as Ahat/Z = A is abelian).
* Aut(Q) = 3^8 . P with P the parabolic of GL_4(3) fixing <y> < H = <b, c, y> (order 2^6 3^6); the kernel 3^8 (x -> x d(x),
  d : V -> Phi(Q)) acts on the multiplicator by unipotent maps C -> N, and only its subgroup Inn(Q) acts trivially.

## Lemmas on essential subgroups (7 December 2026, 19:20 UTC; E essential in a saturated F on S, fully normalized)
Henke's theorem (as quoted in r3c3_122/notes.md) is used in the form: if Out_F(E) has a strongly 3-embedded subgroup and some
non-trivial elementary abelian A <= Out_F(E) is an offender on E/Phi(E) (|E/Phi(E) : C(A)| <= |A|), then
O^{3'}(Out_F(E)) = SL_2(3^n) modulo a 3'-group with 3^n = |Out_S(E)|, a natural module as a quotient, and every non-trivial
3-element t has |[E/Phi(E), t]| >= 3^n; in particular A = Out_S(E).
1. **If Phi <= E and |S : E| = 27, then E = R, R is elementary abelian (y^3 = 1), and
   O^{3'}(Out_F(R)) is SL_2(27) on the natural module F_27^2.** Out_S(E) = S/E = 3^3 is elementary abelian; the only groups
   with a strongly 3-embedded subgroup and elementary abelian Sylow subgroups of order 27 involve L_2(27), whose faithful
   modules over GF(3) of dimension <= 6 are natural SL_2(27)-modules; so E is elementary abelian of order 3^6 and
   [E, S] = C_E(S) has order 27, hence [E, S] = Z = [Phi, S] and E = <Phi, v> with [v, S] <= Z, i.e. v in yPhi.
   Further necessary condition: the maps R/Z -> Z, e -> [e, t] (t in V/<y>), i.e. the matrices [beta(z1, t) | beta(z2, t) |
   gamma(t)], form a 3-dimensional space of invertible matrices isotopic to GF(27). Heuristically rare (about 1e-3 for
   random data, times 1/27 for y^3 = 1).
2. **If E is not contained in Ahat and contains no Phi but meets it in |Phi : Phi meet E| = 3 with EPhi/Phi = <x, y>
   (x outside H) and E abelian (the kind C9 x 3^4 of samples 41, 91, 237): E is not essential.** The elements of Phi act on
   E/Phi(E) as transvections ([E, u] = <beta(u, x)>, as beta(u, y) = 1), an offender of order 3, against Henke with
   |Out_S(E)| = 9.
3. **Case (alpha): if Phi is not contained in E and Z(E) has an element y' with y'Phi outside H, E is not essential.** Then
   EPhi/Phi <= <y'Phi, y>, the group Phi E/E is an offender (|E/Phi(E) : C| <= 3), so |Out_S(E)| = 3; but if EPhi/Phi =
   <y'Phi> then y normalizes E, and if EPhi/Phi = <y'Phi, y> some s outside <y', y>Phi with [y', s] in E meet Phi
   normalizes E (omega(y', .) maps onto Phi/Z), so |N_S(E) : E| >= 9 in both cases.
4. **If Phi is not contained in E, E <= Ahat, and |EPhi/Phi| = 3, or |EPhi/Phi| = 9 with y in EPhi, then E is not essential**
   (Phi E/E is then an offender, so |Out_S(E)| = |Phi : Phi meet E| = 3^b and b = 1, while Ahat <= N_S(E) gives
   |Out_S(E)| >= |Ahat : E| = 3^{b+1} or 3^{b+2}).
5. **(P3) If E = <x, y, Phi> with x outside H and the map <y, z1, z2> -> Z, e -> [e, x], is onto, E is not essential**: then
   Z(E) = E' = Z and R is the subgroup generated by the elements e with |[e, E]| <= 3, so E > R > Z > 1 is a characteristic
   series on whose factors S acts trivially.
Open: E <= Ahat with |EPhi/Phi| = 9 and y not in EPhi (sample 125) or EPhi = Ahat; E not containing Phi with y' in yPhi
(case gamma); E containing Phi with |S : E| = 3 or 9 (the stability test kills all of them in the samples).

## Next steps
1. Decide whether the second and third cases above can be excluded (structure of E = Phi Phi alpha and Out_F(E)), and
   what the non-normal case (E <= C_S(y)) forces.
2. Find the condition on U (S = Qs/U) that the remaining cases need, and its frequency.
3. If it is rare: enumerate those U up to Aut(Q) (orbit ladder as for 3^6#122) and run the pipeline on them.

## Unit 51 (13 December 2026)

The 126 groups q425.152362-152487 of unit 51 (helper C) survived Stage 1b and had a very slow Stage 2.  They are
decided in `../q425_u51/notes.md`: Lemma U51 shows that their non-normal abelian candidates of order 3^6 are not
essential, and the prefilter of Stage 1b then rejects every group (0 systems; result logs written by the main session).
