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
constructions. RESULT: see below.
