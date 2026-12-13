# q425, unit 51: the block 152362-152487 (13 December 2026)

The 126 consecutive groups q425.152362 - q425.152487 of unit 51 (helper C) all survive Stage 1a and Stage 1b.  Their
Stage 2 is very slow: two Aut(S)-classes of candidates [6561, 729] are left after `e34.g`, the setup takes 420 s
(311 automizer candidate classes for the candidate of order 729), and there are 67 Borel subgroups. The second Borel
subgroup of 152362 had not finished after 52 minutes at 1.8 GB.  The lemma below shows that the candidates of order 729
are never essential.  The groups are then decided by the prefilter of Stage 1b on the candidates that are left.

## The groups

In the parametrisation of `../r4c3_425/param425.g` (generators a, b, c, y, z1, z2, e1, e2, e3, Z = <e1, e2, e3>), the
block has the fixed part tau_b = 0, tau_c = e1, s_bb = e2, s_bc = e3, s_cc = e2 e3, w = 1 and kap_b = kap_c = kap_y = 1.
Across the block:
- gam_b = gam_c = 1 in 54 groups (mask 32), and gam_b = e3, gam_c = e2 e3 in 72 groups (mask 48);
- gam_a and kap_a vary.

In the second case y' = y z2^{-1} commutes with b and c. So in both cases
Ahat = <b, c, R> = <b, c, z1, z2, e2, e3> x <e1> x <y> (or y'), and <b, c, z1, z2, e2, e3> is UT_3(9): the commutators
[z1^s z2^t, b^u c^v] = e2^{su+tv} e3^{sv+tu+tv} are the products (s + t th)(u + v th) in F_9 = F_3[th],
with th^2 = th + 1.

The candidates of Stage 1a (`probe` of 152362):
- Ahat (order 3^8, normal);
- one candidate of order 3^7 (normal, |N:E| = 9);
- R = <z1, z2, y, Z> (elementary abelian of order 3^6, normal, S/R = 3^3);
- three S-classes of elementary abelian subgroups E of order 3^6 with N_S(E) = Ahat.

The last are E(u, v) = <b z1^{v-u} z2^u, c z1^u z2^v, y, Z>, and a maps E(u, v) to E(u, v+1).  The filters of the
prefilter drop the candidates of orders 3^7 and R.  Stage 2 then works on Ahat and the E(u, v).

## Lemma U51

Let F be a saturated fusion system on a finite 3-group S. Let E <= S be abelian of order 3^6, and suppose:
- A = N_S(E) is normal of index 3 in S, with C_S(A) <= A;
- C_S(E) = E, and A/E is elementary abelian of order 9;
- Z(A) <= E, C_E(A) = Z(A) and |E : Z(A)| = 9;
- |A : Z(A)| = 3^4 and A' <= Z(A).

Notation:
- M = A/Z(A), a 4-dimensional F_3-space, and l = E/Z(A) <= M;
- X <= GL(M) is the group of similitudes of the commutator map M x M -> A', that is, the g for which some
  h in GL(A') satisfies [xg, yg] = [x, y]h. X contains the image of Aut(A);
- P is the image of Aut_S(A) in X.

Suppose that every phi in X with l phi = l, of order 8 on l and of order 4 on M/l, has |<phi, P>|_3 >= 9. Then E is not
a fully normalized F-essential subgroup.

*Proof.* Suppose E is fully normalized and essential.

1. The automizer of E. E is abelian, so Out_F(E) = Aut_F(E) <= GL(E). Out_S(E) = Aut_A(E) is isomorphic to
   A/C_A(E) = A/E, of order 9. Also C_E(Out_S(E)) = C_E(A) = Z(A) has index 9 in E, so Out_S(E) is an offender on E.
   By Henke's theorem, in the form (H1) of `../r4c3_425/notes.md` (section "Z-movers"),
   L = O^{3'}(Aut_F(E)) is SL_2(9), acting faithfully. E/C_E(L) is the natural module and U = Aut_A(E) is a Sylow
   3-subgroup of L. So |C_E(L)| = 9. C_E(U) = Z(A) has order 81, so C_E(U)/C_E(L) is the fixed line of U on the
   natural module.
2. An element of order 8. Let d be a generator of a torus of order 8 in N_L(U). It acts on the fixed line of U by
   some mu of order 8 in F_9^x, and on the quotient by mu^{-1}. So d acts on E/Z(A) = l with order 8, and by
   conjugation on U (that is, F_9) by mu^{+-2}, with order 4.
3. Extending d to A. E is fully normalized, hence receptive, and d normalizes Aut_S(E) = U. So d extends to some
   d^ in Hom_F(A, S) with d^(A) <= N_S(E) = A, that is, d^ in Aut_F(A). It acts on A/E (isomorphic to U by
   xE -> c_x|_E) as conjugation by d, with order 4.
4. The image phi of d^ in GL(M) lies in X: inner automorphisms of A act trivially on M because A' <= Z(A). phi
   fixes l, and has order 8 on l and order 4 on M/l = A/E.
5. Sylow orders. The image of Aut_F(A) in GL(M) contains phi and P, and is a quotient of Out_F(A). A is normal in
   S, hence fully normalized, so |Out_F(A)|_3 = |Out_S(A)| = |S : A| = 3 (C_S(A) <= A). So |<phi, P>|_3 <= 3,
   against the hypothesis.

So every such E can be dropped from the candidates of Stage 1a, like the filters `pattern32.g` and `e34.g`. Every
essential subgroup of a saturated F with O_3(F) = 1 is F-conjugate to a fully normalized one that is S-conjugate to
a candidate. The hypotheses are invariant under Aut(S).

*Why the hypothesis holds here* (the computation checks it directly).  A = Ahat = UT_3(9) x 3^2 and M = F_9^2, with
b, c corresponding to 1, th and z1, z2 to 1, th (the commutator formula above).  The line l = E(u, v)/Z(A) is the graph
of b -> b z1^{v-u} z2^u, c -> c z1^u z2^v, which is multiplication by (v - u) + u th, so l is an F_9-line.
X = GammaL_2(9), of order 11520, and P = <c_a> has order 3.  Let phi in X fix l, with order 8 on l and order 4 on M/l.
- phi is F_9-linear: a semilinear phi acts on the F_9-line l as x -> lambda x^3, and its square is multiplication by
  lambda^4 = +-1, so its order on l divides 4.
- Let mu and nu be the eigenvalues of phi on l and on M/l.  The image of phi in PGL_2(9) has the order of mu/nu, which
  is 8: mu^4 = -1 and nu^4 = 1, so (mu/nu)^4 = -1.
- Suppose |<phi, P>|_3 = 3, and let O be the image of <phi, P> in PGL_2(9) (P meets the scalars trivially).  Then
  K = O^{3'}(O) is a subgroup of PSL_2(9) = A6 generated by elements of order 3, with Sylow 3-subgroups of order 3:
  C_3, A_4 or A_5.  The image of phi normalizes K.  But in PGL_2(9) the centralizer of an element of order 3 is the
  unipotent radical 3^2, so |N(C_3)| <= 18, and C(A_4) = C(A_5) = 1, so N(A_4) and N(A_5) embed in S_4 and S_5.
  None of these has elements of order 8.
So |<phi, P>|_3 >= 9 for every such phi, as the computation finds ("of them with |<phi, P>|_3 < 9: 0").

## Computation

`u51.g`:
1. builds each group from its line of `../r4c3_425/units/u51.txt.gz` and runs Stage 1a (FS38_Cheap of the unit runner);
2. checks the hypotheses of the lemma for every non-normal abelian candidate of order 3^6, and the condition on X and P
   by running through the stabilizer of l in X;
3. drops the candidates for which the lemma holds;
4. runs the prefilter of Stage 1b (FS39_PreFilter1b: pattern32, e34, sl29, characteristic-subgroup test) on the
   candidates left.

Output: `u51.log`; results below.

## Results (13 December 2026, run finished 18:57 UTC)

`u51.log`, checked by `write_results.py`:
* All 126 groups q425.152362-152487 have a summary line, and in each of them the lemma holds for all three non-normal
  abelian candidates of order 3^6 (378 checks, at most 1.5 s each, 334 s in all).
* After the lemma the prefilter of Stage 1b rejects every group:
  * 122 groups (candidates [6561, 729, 729, 729, 729]): "e34.g: the candidates of orders [ 729 ] are excluded:
    elementary abelian of order 729: no automizer candidate in the GL_n(3) tables; a single candidate is left,
    normal and characteristic in S (R3a)".
  * 4 groups (152362, 152366, 152416, 152420; candidates [6561, 2187, 729, 729, 729, 729]): e34 excludes the
    candidates of orders [2187, 729].  The one of order 2187 is excluded by the action of Out_S(P) on P/Z(P) (no
    automizer candidate in GL_2(3) x GL_4(3)), the one of order 729 as above, and R3a applies to the single one
    left.
* So none of the 126 groups has a saturated fusion system F with O_3(F) = 1 and O^3(F) = F.  The result logs
  `logs/stage2_q425.<n>_result.log` (n = 152362 .. 152487) contain
  "q425.<n>;0;0;decided by Lemma U51 + e34 + R3a (validation/q425_u51/notes.md, main session)".
* Control (`regress_u51.g`, `regress_u51.log`): on the 21 groups with stored systems the lemma would drop no
  essential subgroup ("0 essential subgroups excluded (must be 0)").  None of those groups has a non-normal abelian
  candidate of order 3^6, so this control does not exercise the lemma.  The lemma rests on its proof and on the
  check of its hypotheses, which `u51.g` makes for every candidate it drops.
