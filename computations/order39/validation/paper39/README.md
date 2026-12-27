# Computations behind `order39/addendum_39/addendum_39.tex`

Scripts and outputs of 26 December 2026.  `<scratch>` stands for the working directory of the
session; the scripts read the stored fusion systems in `order39/data/systems`.

| directory | contents |
|-----------|----------|
| `tables` | `tables39.g`, `job_*.g`, `out_*.txt`: the F-classes of essential subgroups of all stored fusion systems on the groups which are not direct products, with their automizers, in one table per group; `ids39.g`, `ids39_out*.txt`: the IdGroups of Out_F(S) and of all automizers; `names39.g`: the IdGroups of the groups named in the tables; `table1_*.g`: the invariants in Table 1 |
| `alt21` | IdGroups of Out_F(S) and of the automizers for the six fusion systems on a Sylow 3-subgroup of Alt(21) which are not built from the factors (`k4_*`, Table 9); and, from an earlier run, for the groups S(a,b,c) (`nt*`) and for the groups of Sections 3.4-3.6 and 3.17 (`tt*`) |
| `fibre` | the five fibre products of Section 2.3: identification of the groups, their essential subgroups and constituents |
| `Sabc` | the groups S(a,b,c) of Section 3.18: the presentation for all 648 triples, the isomorphisms (3.1) (`isopar*`), the 25 isomorphisms onto the groups of the computation, the fusion systems F_Theta against the stored ones, and the subgroups of index 3 in the library of groups of order 3^8 |
| `simple_groups` | the orders of the simple groups in Proposition 3.1 and Lemma 3.2 |
| `subgroups` | the subgroups of the Sylow 3-subgroups of Omega_7(3) and PSp_6(3) named in Sections 3.4 and 3.5 |
| `grps39_numbers` | the numbers of the groups in the library GRPS39 (28 of the 52 groups), with isomorphism tests |
| `thompson` | the centralizer of Z_2(T) in a Sylow 3-subgroup T of the Thompson group (from the generators of Th in the ATLAS of Group Representations) is isomorphic to S(w^2,1,-1), and not to S(1,1,0) |
| `audit_r4c3` | an audit of the family of rank 4 and 3-class 3: every one of its 248 989 396 groups is covered exactly once, no result is missing or incomplete |

`python3 -I order39/addendum_39/check_addendum_39.py` reads the outputs in `tables`, `alt21` and `Sabc`.
