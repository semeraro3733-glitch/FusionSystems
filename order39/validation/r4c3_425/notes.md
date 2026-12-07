# The descendants of 729#425 in r4c3 (117 484 863 groups): towards a reduction (started 7 December 2026, 18:55 UTC)

Goal: a reduction like the one for 3^6#122 (`../r3c3_122/notes.md`, 87 994 384 groups -> 724 379), for the largest
parent of r4c3. If it works, the same method may apply to the other large parents of 3-class 3 (r4c3: 729#453
30 380 660, 729#440 18 055 761, 729#469 12 120 699; r5c3: 2187#9131 328 132 998, 2187#9135 98 929 998, ...).
Status: exploratory. Nothing here is used by the computation yet.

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
