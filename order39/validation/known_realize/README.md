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
larger), so its system is not computed; see `../../writeup/r3c5_draft.tex` for the argument.

## Results (`realize.out`; running)

* O7(3): 7 S-classes of proto-essential subgroups, 3 essential in F_S(G); O_3(F) = 1, O^3(F) = F; |Out_F(S)| = 4;
  isomorphic to the stored system **3** of r3c5.39817 (374 s).
* O7(3):2: 7 S-classes of proto-essential subgroups, 3 essential; O_3(F) = 1, O^3(F) = F; |Out_F(S)| = 8;
  isomorphic to the stored system **5** of r3c5.39817 (353 s).
