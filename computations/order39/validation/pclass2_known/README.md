# The groups of 3-class 2 with systems (30 November 2026)

By Theorem t:pc2 of the addendum draft (`order38/addendum_v2/order39.tex`, Section s:3^9pc2; `pclass2/notes.md`) and
the fibre enumeration, the groups of order 3^9 and 3-class 2 which carry saturated fusion systems with O_3(F) = 1 and
O^3(F) = F are exactly

| group | systems | first campaign |
|---|---:|---|
| known.3 = UT_3(27) = Syl_3(PSL_3(27)) | 2 | PSL_3(27), PSL_3(27).2 (graph) |
| known.5 = 3^{1+2}_+ x UT_3(9) (= pc2fibre.32) | 32 | Stage 2, 18 November |
| known.6 = (3^{1+2}_+)^3 | 100 | Stage 2, 18 November |

The first version of the results draft (`writeup/results39_draft.tex`) left them out; they are added there now
(16 groups, 356 systems). Their systems were found in the first campaign but not identified. This directory
identifies them as products and diagonal systems of systems on the direct factors (as for the r4c4 products,
`../r4c4_products/`, and r6c3.52310, `../r6c3_52310/`).

## The systems on UT_3(9) (`ut39_realize.g`, `.out`)

UT_3(9) = SmallGroup(729,469) carries 5 systems (FS38_Stage2, complete). They are the fusion systems of PSL_3(9).X for
the five subgroups X of Out(PSL_3(9)) = <phi> x <gamma> (field and graph automorphisms; no diagonal automorphisms as
gcd(3, 8) = 1), computed with GroupFusionSystem from PSL_3(9) on the 182 points and lines of PG(2,9) and matched with
IsomorphismFusionSystems:

| system | |Out_F(S)| | essential subgroups | group |
|---|---:|---|---|
| 1 | 64 | two classes of 3^4, Out_F(E) = GL_2(9) | PSL_3(9) |
| 2 | 128 | one F-class of two S-classes of 3^4, GL_2(9) | PSL_3(9).2 (graph) |
| 3 | 128 | the same shape | PSL_3(9).2 (field x graph) |
| 4 | 128 | two classes of 3^4, Out_F(E) of order 11520 | PSL_3(9).2 (field) |
| 5 | 256 | one F-class of two S-classes of 3^4, order 11520 | PSL_3(9).2^2 |

So all five are realizable, and Gamma_3' has order 1, 2, 2, 2, 4 (C2 x C2 for the last).

## known.5 = 3^{1+2}_+ x UT_3(9) (`run_known5.g`, `.out`)

`ident_general.g` (FSP_IdentifyGeneral): the products of the 4 systems on 3^{1+2}_+ (E_1, ..., E_4 of the addendum,
Gamma_3' of order 1, 1, 2, 2) with the 5 on UT_3(9), and the diagonal systems for E_3, E_4 with every subgroup of
index 2 of Gamma_3' of the second constituent (one for the systems 2, 3, 4, three for system 5): 20 + 12 = 32
constructions.

**Result** (`run_known5.out`, 30 November 11:48-17:04 UTC, 16168 s of CPU): every one of the 32 constructions is isomorphic
to a stored system, each stored system to exactly one construction, and none is left over (20 products, 12 diagonal
systems). Numbering: E_1, ..., E_4 on 3^{1+2}_+ as in the addendum (#1 PSL_3(3), #2 2F4(2)', #3 Aut(PSL_3(3)), #4 2F4(2));
the systems 1-5 on UT_3(9) as in the table above.

| | UT_3(9) #1 | #2 | #3 | #4 | #5 |
|---|---:|---:|---:|---:|---:|
| E_1 x | 1 | 5 | 7 | 2 | 11 |
| E_2 x | 8 | 22 | 20 | 18 | 30 |
| E_3 x | 9 | 23 | 21 | 19 | 31 |
| E_4 x | 10 | 27 | 28 | 29 | 32 |

Diagonal systems (stored numbers): (E_3 x #2), (E_3 x #3), (E_3 x #4): 4, 6, 3; (E_3 x #5) for the three subgroups of
index 2 of Gamma_3'(#5) = C2 x C2: 13, 14, 12; (E_4 x #2), (E_4 x #3), (E_4 x #4): 17, 16, 15; (E_4 x #5): 25, 24, 26.

Realizability: all constituents are realizable (E_1, ..., E_4 by PSL_3(3), 2F4(2)', Aut(PSL_3(3)), 2F4(2); the five
systems on UT_3(9) by PSL_3(9).X). By Proposition p:products of the addendum, **all 32 systems on 3^{1+2}_+ x UT_3(9) are
realizable** (by subgroups of (PSL_3(3) or 2F4(2)) x PSL_3(9) extended by outer automorphisms).

## known.6 = (3^{1+2}_+)^3 (`run_known6.g`)

S1 = one factor 3^{1+2}_+, S2 = the product of the other two, whose 21 systems (products, diagonal and wreath-type
systems of E_1, ..., E_4) come from the Stage 2 machinery. Planned: after the seed-2 recheck of r6c3.52310 ends (about
21:00 UTC on 30 November), so that the r4c4 units are not slowed further.

## UT_3(27) = known.3 (`ut327_realize.g`, `.out`; 1 December 2026)

The fusion systems of PSL_3(27) and PSL_3(27):2 (graph automorphism), computed on the 757 points and 757 lines of
PG(2,27) with all proto-essential subgroups as candidates (28 S-classes, 2 essential): both saturated with O_3(F) = 1
and O^3(F) = F, with |Out_F(S)| = 676 and 1352 and the descriptions of the stored systems 1 and 2. As the
classification gives exactly two systems on UT_3(27), F_S(PSL_3(27)) is system 1 and F_S(PSL_3(27):2) system 2. (A
direct isomorphism test needs IsomorphismGroups between the two pc presentations of UT_3(27), which took more than 20
minutes and 4 GB and was stopped, `ut327_realize_try1.out`; the field automorphism of order 3 is not used, as it would
enlarge the Sylow subgroup.) So both systems on UT_3(27) are realizable.

## The 21 systems on (3^{1+2}_+)^2 = SmallGroup(729,453) as group fusion systems (`s2_realize.g`, `.out`; 1 December 2026)

The second factor S2 of known.6 = S1 x S2 carries 21 systems (FS38_Stage2, complete). With L1 = PSL_3(3) < A1 =
Aut(PSL_3(3)) (points and lines of PG(2,3)) and L2 = 2F4(2)' < A2 = 2F4(2) (ATLAS, 1755 points), the 21 groups are the
subgroups between L_i x L_i and A_i wr 2 up to conjugacy (8 each, the classes of subgroups of D8) and between L1 x L2
and A1 x A2 (5, the subgroups of 2^2). Their fusion systems (all proto-essential subgroups as candidates) all have
O_3(F) = 1 and O^3(F) = F, and each is isomorphic to exactly one of the 21 systems, with every system reached once:

| type | H = G/(L x L') | systems (numbering of this run) |
|---|---|---|
| {1,1}: PSL_3(3)^2 | 1, C2 (3 classes), C2^2 (2), C4, D8 | 1; 4, 2, 5; 11, 7; 6; 15 |
| {2,2}: 2F4(2)'^2 | 1, C2 (3 classes), C2^2 (2), C4, D8 | 9; 16, 13, 14; 18, 19; 20; 21 |
| {1,2}: PSL_3(3) x 2F4(2)' | 1, C2 (3), C2^2 | 3; 12, 10, 8; 17 |

So all 21 systems on (3^{1+2}_+)^2 are realizable, and the systems on known.6, once identified as products and diagonal
systems of E_1, ..., E_4 with these (`run_known6.g`), are realizable by Proposition p:products.

## known.6 = (3^{1+2}_+)^3: the 100 systems identified (`run_known6.g`, `run_known6.out`; 1 December 2026, 19:40 UTC)

All 100 stored systems on known.6 are matched in the first pass (S = S1 x S2 with S1 = 3^{1+2}_+ the factor of the odd
type or the factor fixed by the transposition, and S2 = (3^{1+2}_+)^2 of the types {1,1} and {2,2}): 60 of them by
products E_i x F_2 (64 product constructions) and 44 by diagonal systems (E_i x F_2)_diag, i in {3, 4}, for the
subgroups of index 2 of Gamma_3'(F_2) (52 constructions); the stored systems 4, 21, 72 and 88 are reached both as a
product and as a diagonal system (isomorphic constructions), and 14 constructions were duplicates of systems matched
before. 100 distinct stored systems are reached, so every system on known.6 is a product or a diagonal system of the
4 systems E_i on 3^{1+2}_+ and the 21 systems on (3^{1+2}_+)^2, all of which are realizable (see above); by
Proposition p:products of the addendum all 100 are realizable. The second pass (S2 of type {1,2}), which by the
argument in the header of `run_known6.g` can only give duplicates, was stopped at 19:40 UTC after 14 hours of the run.
So all 134 systems on the three groups of 3-class 2 (2 on UT_3(27), 32 on 3^{1+2}_+ x UT_3(9), 100 on (3^{1+2}_+)^3)
are realizable.
