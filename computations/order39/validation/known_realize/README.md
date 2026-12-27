# Realizations of the systems on r3c5.39817 and r3c5.61011 (30 November 2026)

r3c5.39817 is a Sylow 3-subgroup of Omega_7(3), Fi_22 and 2E6(2); r3c5.61011 one of PSp_6(3) and Co_1. In the first
campaign their systems (6 and 3) were identified with those of these groups by their structure and number only.
`realize.g` computes the fusion systems of the groups from the permutation representations of the ATLAS of Group
Representations (package AtlasRep; the files are downloaded from the ATLAS server):

| group | ATLAS name, degree |
|---|---|
| O7(3) = Omega_7(3), O7(3):2 | `O7(3)`, `O7(3).2`, 351 |
| Fi22, Fi22:2 | `Fi22`, `Fi22.2`, 3510 |
| PSp_6(3), PSp_6(3):2 | `S6(3)`, `S6(3).2`, 364 |
| Co1 | `Co1`, 98280 |

and compares each with the stored systems (`data/systems/r3c5.39817.g`, `r3c5.61011.g`) by an isomorphism of
fusion systems (an isomorphism of the Sylow subgroup with the stored group by `IsomorphismGroups`, then
`FS_IsomorphismFusionSystemsSameS`).

The essential subgroups of F_S(G) are taken from the complete list of proto-essential subgroups of S
(`ProtoEssentialSubgroups`: S-class representatives, closed under Aut(S) and the automorphism groups of
proto-essential overgroups), not from the shorter default candidate list of `GroupFusionSystem`, which only meets
every essential F-class (Gautam's Theorem 3.6) and skips members that are not fully normalized. A candidate U is kept
if it is fully normalized in G, 3-centric in G and N_G(U)/U C_G(U) has a strongly 3-embedded subgroup; every F-class
of essential subgroups has a fully normalized member, which is S-conjugate to one of the representatives.

2E6(2) has no permutation representation in the ATLAS (only matrix representations, of dimension 78 over GF(2) and
larger), so its system is not computed. Its two systems are identified by the argument below, with `classes.g` and
`classes2.g` (character table library).

## Results (`realize.out`, `realize_co1.out`)

* O7(3): 7 S-classes of proto-essential subgroups, 3 essential in F_S(G); O_3(F) = 1, O^3(F) = F; |Out_F(S)| = 4;
  isomorphic to the stored system **3** of r3c5.39817 (374 s).
* O7(3):2: 7 S-classes of proto-essential subgroups, 3 essential; O_3(F) = 1, O^3(F) = F; |Out_F(S)| = 8;
  isomorphic to the stored system **5** of r3c5.39817 (353 s).
* Fi22: 7 S-classes of proto-essential subgroups, 4 essential; O_3(F) = 1, O^3(F) = F; |Out_F(S)| = 4;
  isomorphic to the stored system **2** of r3c5.39817 (416 s).
* Fi22:2: 7 S-classes of proto-essential subgroups, 4 essential; O_3(F) = 1, O^3(F) = F; |Out_F(S)| = 8;
  isomorphic to the stored system **6** of r3c5.39817 (413 s).
* PSp6(3): 6 S-classes of proto-essential subgroups, 3 essential; O_3(F) = 1, O^3(F) = F; |Out_F(S)| = 4;
  isomorphic to the stored system **1** of r3c5.61011 (33 s).
* PSp6(3):2: 6 S-classes of proto-essential subgroups, 3 essential; O_3(F) = 1, O^3(F) = F; |Out_F(S)| = 8;
  isomorphic to the stored system **3** of r3c5.61011 (35 s).
* Co1 (`realize_co1.g`, `realize_co1.out`; the first two attempts reached the memory limits of 6 and 9 GB after the
  normalizers in degree 98280, `realize_co1_try1.out`; the third works in a smaller faithful representation of each
  normalizer (degrees 27-81) and takes N_G(S) inside N_G(Z(S))): 6 S-classes of proto-essential subgroups, 5 essential
  (three of order 3^8, two of order 3^7; the class of order 3^6 has no strongly 3-embedded subgroup); |N_G(Z(S))| =
  25194240, |N_G(S)| = 157464; O_3(F) = 1, O^3(F) = F; |Out_F(S)| = 8; isomorphic to the stored system **2** of
  r3c5.61011 (633 s).

## The systems of 2E6(2) and 2E6(2).2 (`classes.g`, `classes.out`, `classes2.g`, `classes2.out`)

`classes.g` computes for each of the six stored systems on r3c5.39817 the proper non-trivial strongly closed subgroups
(the test of `../r2c8_3/strongly_closed.g`) and the numbers of F-classes of elements of orders 3 and 9 (the S-classes
merged under the stored generators of Aut_F(S) and of the automizers of the essential subgroups; by Alperin's theorem
these are the F-classes), and from the character table library the numbers of conjugacy classes of elements of orders
3 and 9 of the groups (for F = F_S(G) the F-classes of elements of S are the G-classes of 3-elements):

| stored system | \|Out_F(S)\| | F-classes of elements of orders 3, 9 | strongly closed | group |
|---|---:|---|---|---|
| 1 | 4 | 3, 2 | none | 2E6(2) (3a, 3b, 3c, 9a, 9b) |
| 2 | 4 | 4, 3 | none | Fi22 (3a-3d, 9a-9c), computed |
| 3 | 4 | 7, 4 | none | O7(3) (3a-3g, 9a-9d), computed |
| 4 | 8 | 3, 2 | none | 2E6(2).2 |
| 5 | 8 | 6, 3 | none | O7(3).2 (3a-3f, 9a-9c), computed |
| 6 | 8 | 4, 3 | none | Fi22.2 (3a-3d, 9a-9c), computed |

`classes2.g`: the library stores the class fusion Fi22 -> 2E6(2) (Fi22 is a maximal subgroup of 2E6(2)), and
|2E6(2) : Fi22| = 1185415168 is prime to 3; in O7(3).2, Fi22.2 and 2E6(2).2 the centralizer orders of the classes
outside the simple group have 3-part at most 3^6.

The argument. Let G = 2E6(2) or 2E6(2).2, and S a Sylow 3-subgroup of Fi22 <= G, so of G.
* O^3(F_S(G)) = F_S(G) by Puig's hyperfocal subgroup theorem, as O^3(G) = G.
* O_3(F_S(G)) = 1: a normal subgroup Q is strongly closed in F_S(G), hence in F_S(Fi22) (system 2), which has no
  proper non-trivial strongly closed subgroup; and Q = S is impossible, since then every morphism of F_S(Fi22) would be
  the restriction of an element of Aut_G(S), whose Sylow 3-subgroup Inn(S) is normal, and F_S(Fi22) would have no
  essential subgroup.
* So F_S(G) is one of the six stored systems, and by the numbers of classes of elements of orders 3 and 9 it is system
  1 or 4. F_S(2E6(2).2) is not F_S(2E6(2)): otherwise Aut_{G.2}(S) = Aut_G(S), and an element of N_{G.2}(S) outside
  G times a suitable element of N_G(S) would centralize S, which the centralizer orders exclude. So the two systems are
  1 and 4; as F_S(2E6(2)) has index 2 in F_S(2E6(2).2), |Out_F(S)| is 4 and 8, and F_S(2E6(2)) = 1,
  F_S(2E6(2).2) = 4.

So all six systems on r3c5.39817 are realizable: by O7(3), O7(3).2, Fi22 and Fi22.2 (computed), and by 2E6(2) and
2E6(2).2.

## r3c5.61011 = Syl_3(PSp_6(3)) = Syl_3(Co1) (`classes61011.g`, `classes61011.out`)

The same counts for the three systems on r3c5.61011:

| stored system | \|Out_F(S)\| | F-classes of elements of orders 3, 9 | strongly closed | group |
|---|---:|---|---|---|
| 1 | 4 | 7, 8 | none | PSp_6(3) = S6(3) (3a-3g, 9a-9h), computed |
| 2 | 8 | 4, 3 | none | Co1 (3a-3d, 9a-9c) |
| 3 | 8 | 5, 4 | none | PSp_6(3).2 (3a-3e, 9a-9d), computed |

So the three systems on r3c5.61011 are F_S(PSp_6(3)), F_S(Co1) and F_S(PSp_6(3).2), all computed from the ATLAS
representations, and the counts agree.

## Summary

All nine systems on r3c5.39817 and r3c5.61011 are realizable: seven are isomorphic to fusion systems computed from
ATLAS permutation representations (O7(3), O7(3):2, Fi22, Fi22:2; PSp_6(3), PSp_6(3):2, Co1), and the remaining two are
those of 2E6(2) and 2E6(2).2 by the argument above.
