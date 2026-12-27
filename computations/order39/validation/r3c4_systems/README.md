# The groups of r3c4 with systems: r3c4.116444 and r3c4.124374 (1 December 2026)

Found by helper A (report 22, `data/helpers/reports/r3c4_seq22.txt`); r3c4 is complete (928 units, 12989 Stage 1a
survivors, 2463 Stage 1b survivors, 2463 Stage 2 results), and these are its only groups with systems.

* r3c4.116444 and r3c4.124374 are the descendants 10 and 7940 of SmallGroup(2187,1286) (units u39 and u42).
* Recomputed here from Stage 1a (`scripts/recompute_group.g`): the same results as A
  (`logs/stage2_r3c4.116444_result.log`, `logs/stage2_r3c4.124374_result.log`, `data/systems/r3c4.116444.g`, `.124374.g`).
  Again with the random seed 2 (`seed2.g`, `seed2_result.txt`): the same numbers of systems and the same descriptions.

## Presentations (`presentation.g`, `presentation.out`)

Power-commutator presentations of both groups in GAP and Magma syntax (generators a1, a2, a3; a4 = [a2,a1],
a5 = [a3,a1], a6 = [a4,a1], a7 = [a4,a2], a8 = [a6,a1], a9 = [a7,a2]). The codes agree with a fresh anupq
generation of the descendants 10 and 7940 of SmallGroup(2187,1286), and the printed relations define the same groups
(checked by rebuilding them).

## The systems

All essential subgroups are isomorphic to E = SmallGroup(729,481) = C3 x C3 x Y, where Y = SmallGroup(81,9) is a Sylow
3-subgroup of PSL_3(19); they have index 27 in S and N_S(E)/E of order 3.

| group | system | \|Out_F(S)\| | essential subgroups | realization |
|---|---|---:|---|---|
| r3c4.116444 | 1 | 8 (D8) | one F-class of two S-classes, Out_F(E) = 2 x SL(2,3) | (L x L).<(d,d)>.<(g,g)t> |
| r3c4.116444 | 2 | 8 (2^3) | two classes, Out_F(E) = 2 x GL(2,3) | (L x L).<(d,d)>.<(g,g)> |
| r3c4.116444 | 3 | 16 (2 x D8) | one F-class of two S-classes, 2 x GL(2,3) | (L x L).<(d,d)>.<(g,g), t> |
| r3c4.124374 | 1 | 8 (D8) | one F-class of two S-classes, 2 x SL(2,3) | (L' x L').<(phi d', phi^-1 d'^-1)>.<t> |

Here L = PSL_3(19), d is a diagonal automorphism of order 3 (an element of PGL_3(19) outside PSL_3(19)), g the graph
automorphism and t the interchange of the two factors; L' = PSU_3(8) or PSL_3(64), phi the field automorphism of order 3
induced by x -> x^4 on GF(64), and d' a diagonal automorphism of order 3 of L' (see the correction below: the system on
r3c4.124374 was first thought to be exotic).

## Structure (`structure.g`, `structure.out`, `closed_T.g`, `closed_T.out`, `strongly_closed.g`, `strongly_closed.out`)

Both groups are indecomposable, of rank 3, 3-class 4, nilpotency class 4 and exponent 9, with |Z(S)| = 9 and S' abelian of
order 3^6; they are not isomorphic. Each of the four systems has a proper non-trivial strongly closed subgroup T of
order 3^8 (index 3), and T is isomorphic to Y x Y in both groups; system 2 on r3c4.116444 has two further strongly closed
subgroups of order 81. O_3(F) = 1 and O^3(F) = F for all four.

## Realizability

`realize.g`, `realize.out`: the fusion systems of the three groups (L x L).<(d,d)>.H, H = <(g,g)>, <(g,g)t>, <(g,g),t>,
computed on 2 x 762 points (PGL_3(19):<g> on the points and lines of PG(2,19)) with all proto-essential subgroups as
candidates, have Sylow subgroup r3c4.116444 and are isomorphic to its stored systems 2, 1 and 3. So the three systems
on r3c4.116444 are realizable.

`sylow_variants.g`, `.out`: the Sylow 3-subgroups of <PSL_3(19)^2, (d,d)>, <PSL_3(19)^2, (d,d^-1)>,
<PSL_3(19) x PSU_3(17), (d,d')> and <PSL_3(19) x PSU_3(17), (d,d'^-1)> (d' a diagonal automorphism of order 3 of PSU_3(17))
are all isomorphic to r3c4.116444, none to r3c4.124374.

## Correction (1 December 2026, 13:20 UTC): the system on r3c4.124374 is realizable

The exoticity argument below (06:45 UTC) overlooked field automorphisms. If G interchanges L1 and L2, O^3(G) = G does
not give O^3(N_G(L_i)) = N_G(L_i): the product map (Out(L)/Outdiag) wr 2 -> Out(L)/Outdiag is a homomorphism onto an
abelian group, so O^3(G) = G only forces the field parts of o_1 and o_2 to be inverse to each other. For
L = PSL_3^{+-}(q) with q = q_0^3 there is a field automorphism phi of order 3, central in Out(L), and
sigma = (phi d, phi^-1 d^-1) is inverted by the interchange t.

* `sylow_field_psl64.g`, `.out` (L' = PSL_3(64), 3^2 || 64 - 1) and `sylow_field_psu8.g`, `.out` (L' = PSU_3(8),
  3^2 || 8 + 1): for all sigma = (phi^a d'^i, phi^b d'^j) the Sylow 3-subgroup of <L' x L', sigma> is r3c4.124374
  exactly for sigma = (phi d'^{+-1}, phi^-1 d'^{+-1}) (all four signs) and r3c4.116444 exactly for
  sigma = (d'^{+-1}, d'^{+-1}); the other choices give other groups (decomposable ones when one coordinate is trivial).
* `realize_field_psu8.g`, `.out`: G = (L' x L')<sigma, t> with L' = PSU_3(8) and sigma = (phi d', phi^-1 d'^-1), on
  2 x 513 isotropic points: |G| = 182542709293056 = |L'|^2 * 6, G/(L' x L') = S3, so O^3(G) = G. Its Sylow 3-subgroup
  is r3c4.124374; of the 7 S-classes of proto-essential subgroups 2 are essential; F_S(G) is saturated, O_3(F) = 1,
  O^3(F) = F, |Out_F(S)| = 8 (D8), one F-class of two S-classes of essential subgroups 3^6 #481 with
  Out_F(E) = C2 x SL(2,3), and F_S(G) is isomorphic to the stored system 1. `realize_field_psl64.g`, `.out`: the same
  with L' = PSL_3(64), on 2 x 4161 points of PG(2,64).
* The 3-fusion systems of PSL_3(19), PSU_3(17), PSL_3(64) and PSU_3(8) are isomorphic (Broto, Moller and Oliver,
  J. Amer. Math. Soc. 25 (2012)), but only the last two have a field automorphism of order 3, and the automorphism of
  the fusion system induced by it is not induced by Aut(PSL_3(19)) or Aut(PSU_3(17)); so `sylow_variants.g`, which
  used q = 19 and 17, could not find r3c4.124374.
* As phi is central in Out(L'), only the interchange of the factors inverts sigma, while on r3c4.116444 the graph
  automorphisms (g,g) also invert (d,d), which gives its systems 2 and 3. This is why r3c4.124374 has one system and
  r3c4.116444 three.
* `realize_field_only_psu8.g`, `.out`: for sigma = (phi, phi^-1) (no diagonal part) the Sylow 3-subgroup has rank 5
  and 3-class 3 (family r5c3, not treated yet), and (L' x L')<sigma, t> gives a realizable system on it with
  |Out_F(S)| = 8 (D8) and three F-classes, each of two S-classes, of essential subgroups of order 3^7 with
  Out_F(E) = C2 x SL(2,3). The campaign should find it when r5c3 is treated.
* `user_presentation.g`, `.out`, `user_presentation_def.g`, `user_presentation_describe.g`, `.out`,
  `user_presentation_factors.g`, `.out`: a presentation in Magma syntax with generators a, ..., i (= a1, ..., a9
  above), sent on 1 December, defines r3c4.124374; the system in its generators: Z(S) = <h, i>,
  S' = Phi(S) = <d, e, f, g>, T = <b, c, d, e> (the only maximal subgroup isomorphic to Y x Y), essential subgroups
  E1 = <b, c, i, de^2> and E2 = <b, c, i, ef^2> (F-conjugate, not S-conjugate). With Q_i a Sylow 2-subgroup (Q8) of
  O^{3'}(Aut_F(E_i)): E1 = V1 x Y2 and E2 = V2 x Y1, where V1 = [E1, Q1] = <c, h>, V2 = [E2, Q2] = <b^2c, h^2i> are
  elementary abelian of order 9, Y2 = C_{E1}(Q1) = <b^2c, d^2eh>, Y1 = C_{E2}(Q2) = <c, e>, T = Y1 x Y2 with
  Y1 = Y2 = SmallGroup(81,9), V_i <= Y_i, and a normalizes Y1 and Y2. S \ T has no elements of order 3 (a has order
  9, a^3 = f^2ghi), so S does not split over T.

### Superseded: the exoticity argument of 06:45 UTC

(Wrong: the step "so o_i is diagonal" fails when G interchanges L1 and L2; see the correction above.)

The system on r3c4.124374 is exotic. Let G realize it with O_{3'}(G) = 1. Then O_3(G) <= O_3(F) = 1, so F*(G) = E(G)
is a direct product of simple groups, and S cap E(G) is a non-trivial strongly closed subgroup, so S or T.
* S cap E(G) = S: as S is indecomposable, S is a Sylow 3-subgroup of a simple group. The simple groups with Sylow
  3-subgroups of order 3^9 have Sylow subgroups in other families: Fi22, 2E6(2), Omega_7(3) and PSp_6(3), Co1 (r3c5),
  SL_5(q)-type groups (r3c5), G_2(q) and 2F4(2^m) (r2c8), PSL_3(27), PSU_3(27) and 2G2(27) (3-class 2 or 3), the alternating
  groups of degrees 21-23 (rank 7), and groups with abelian Sylow subgroups.
* S cap E(G) = T = Y x Y: no simple group has a Sylow 3-subgroup isomorphic to Y x Y, so E(G) = L1 x L2 with Sylow
  subgroups Y (Krull-Schmidt), i.e. L_i = PSL_3(q_i) with 3^2 || q_i - 1 or PSU_3(q_i) with 3^2 || q_i + 1. As O^3(F) = F,
  we may assume O^3(G) = G. An element of S outside T induces an outer automorphism o_i of order 3 on each L_i (otherwise
  S would be decomposable), and o_i lies in O^3 of a subgroup of Out(L_i) = (Outdiag x field) : graph. The quotient of
  Out(L_i) by Outdiag is abelian, and the image of a group generated by 3'-elements in it is a 3'-group, so o_i is
  diagonal. Then S is the Sylow subgroup of <L1 x L2, (d1^{+-1}, d2^{+-1})>, which is r3c4.116444 in all cases (the Sylow
  subgroup of L_i.<d_i> depends only on the 3-part of q_i -+ 1), a contradiction.

So r3c4 contributes 4 systems on two groups, all realizable (the line "3 realizable and 1 exotic" of the first
version was wrong).
