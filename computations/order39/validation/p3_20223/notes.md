# p3.20223 = 3^{1+2}_+ x SmallGroup(729,321) (parent 3^8#1379028): 78 systems, all realizable (14 December 2026)

p3.20223 is the first group of family p3 (the residual of the U-level filter `validation/c3p3`, |P_2(S)| = 3) with
saturated fusion systems F with O_3(F) = 1 and O^3(F) = F.  S is a Sylow 3-subgroup of PSL_3(3) x PSU_4(3).  Stage 2
finds 78 systems, complete.  They are the 52 products and the 26 diagonal systems of the systems on the two
factors, and all 78 are realizable.  In Theorem Thmp^9 the group is S_33.

## Stage 2

- Code line `20223;6561;1379028;...` in `data/stage1a/p3/u2111_codes.txt` (unit 2111, parent 3^8#1379028, so r5c3
  with d(S) = 5).  Stage 1b: `20223;survive;|Aut(S)|=22039921152;...` in `data/stage1b/p3.txt`.
- `logs/stage2_p3.20223.log`: 14 candidate essential subgroups from Stage 1a; `pattern32.g` excludes the four of
  order 2187 and `e34.g` the four elementary abelian ones of order 729; 3 Aut(S)-classes (6 S-classes) of
  proto-essential subgroups, of orders 6561, 6561 and 2187; 1816 Borel subgroups; setup 141 s.
- History.  Stage 2 started in a Stage 1b+2 batch of the local p3 loop, which stopped after 3600 s with 1342 of the
  1816 Borel subgroups in the checkpoint (`logs/stage2_unfinished.txt`).  `resume.sh` continued it from the
  checkpoint (`resume.g`, `-o 6g`); it ended at 21:10:07 UTC with rc 0 (`logs/stage2_resumed.txt`).  Borel subgroup
  1343 (|Out_F(S)| = 64) alone took 850 s.
- Result: "p3.20223: 78 systems, incomplete false, 10889396 ms (this run 9054879 ms)" (`resume.out`);
  `logs/stage2_p3.20223_result.log` and `data/systems/p3.20223.g`.  |Out_F(S)| is 16 (1 system), 32 (10), 64 (26),
  128 (27), 256 (12) or 512 (2).
- A second run with the random seed 2 from scratch (`rerun_seed2.g`) ran at helper B: run 1 from 19:08:47 UTC
  reached Borel subgroup 1342 of 1816 (checkpoint 20:05 UTC); after B's container restart it was resumed from its
  checkpoint at 20:42:32 UTC, and B reported its result at 23:53 UTC: 78 systems (B's seed-2 file, 687202 bytes,
  sha256-16 e2b6ad4302a034ae).
- The two runs agree.  `compare_seed2.g` reads both files, compares the descriptions with the names of the groups
  Out_F(S) and Out_F(E) left out (the keys), and, in each key where the full descriptions differ, tests the systems of
  the two runs for isomorphism (IsomorphismFusionSystems) and looks for a bijection.  Helper B ran it on 15 December
  at 00:24 UTC in a clean worktree at the published commit d08e1286 (and again with
  `validation/borel_split/redirect.g` read first, so that every order38 file came from that worktree; the same #C
  lines):
  "#C RESULT: 78 and 78 systems; keys agree: true; every key with differing descriptions has a bijection by
  isomorphism: true (3 keys, 164 isomorphism tests, 99396 ms)".
  The descriptions differ only in the names (StructureDescription) of Out_F(E) for the essential 3^8 with |Z| = 9,
  in 8 of the 78 systems (seed-2 positions 29, 35, 37, 51, 52, 57, 59 and 60).  The 3 keys with such differences hold
  6, 8 and 8 systems; in each, system i of seed 1 is isomorphic to system i of seed 2 and to no other system of the
  key, so the two runs give the same 78 isomorphism classes.

## The group

- `explore.out`: |S| = 3^9, |Z(S)| = 9, class 3, exponent 9, d(S) = 5, |S'| = |Phi(S)| = 81, abelian invariants
  [3,3,3,3,3].  The direct factors (`DirectFactorsOfGroup`) are SmallGroup(729,321) and SmallGroup(27,3) = 3^{1+2}_+.
- `invariants_fast.out`: no abelian maximal subgroup, 3-rank 6, sectional rank 6.
- SmallGroup(729,321) is a Sylow 3-subgroup of PSU_4(3), and SmallGroup(729,307) one of PSL_4(3) (`syl_u43.out`).
  [PS] (Parker and Semeraro, arXiv:2003.01600), Section A.5.8: the essential subgroups are Q = 3^4 and
  R = 3^{1+4}_+ = SmallGroup(243,65), the unipotent radicals of the maximal parabolic subgroups of PSU_4(3).

## The systems on the factors

`factors_729_321.out` (AllFusionSystems: the systems F with O_3(F) = 1 and O^3(F) = F; Gamma = Gamma_{3'}(F) as in
`../r4c4_products/ident_products.g`): 13 systems on SmallGroup(729,321).  The four systems E_1, ..., E_4 on
3^{1+2}_+ are those of PSL_3(3), 2F4(2)', Aut(PSL_3(3)) and 2F4(2), with Gamma = 1, 1, C2, C2.

All 13 systems on SmallGroup(729,321) are realizable: they were determined by Baccanelli, Franchi and Mainardis
[BFM19] (J. Group Theory 22 (2019), 689-711), and [PS, Table 18] lists Out_F(Q), Out_F(R), Out_F(S) and an example
group for each.  The matching with the numbering of `factors_729_321.out` (#) is by these columns; the orders of
Out_F(R) separate the rows with equal Out_F(S) and Out_F(Q):

| # | Out_F(S) | Out_F(Q) | Out_F(R) (order) | Gamma | Table 18 | example |
|---|---|---|---|---|---|---|
| 1 | C4 | A6 | 2.Sym(4) (48) | 1 | 1 | PSU_4(3) |
| 2 | C4 x C2 | 2 x A6 | 2.Sym(4):2 (96) | C2 | 4 | PSU_4(3).2_1 |
| 3 | Q8 | M10 | SL_2(3).2^2 (96) | C2 | 5 | PSU_4(3).2_3 |
| 4 | Q8 | M10 | 2.Sym(5) (240) | 1 | 6 | McL |
| 5 | D8 | Sym(6) | GL_2(3).2 (96) | C2 | 2 | PSU_4(3).2_2 |
| 6 | D8 | Sym(6) | (Q8 x Q8).Sym(3) (384) | 1 | 3 | PSU_6(2) |
| 7 | C2 x Q8 | 2 x M10 | 2.Sym(4):2^2 (192) | C2 x C2 | 10 | PSU_4(3).(2^2)_133 |
| 8 | C2 x Q8 | 2 x M10 | SL_2(5).2^2 (480) | C2 | 9 | McL.2 |
| 9 | C2 x D8 | 2 x Sym(6) | GL_2(3).2^2 (192) | C2 x C2 | 8 | PSU_4(3).(2^2)_122 |
| 10 | C2 x D8 | 2 x Sym(6) | (Q8 x Q8).D12 (768) | C2 | 7 | PSU_6(2).2 |
| 11 | C8 x C2 | A6:4 | GL_2(3):4 (192) | C4 | 11 | PSU_4(3).4 |
| 12 | C2 x SD16 | A6.D8 | order 384 | D8 | 13 | PSU_4(3).D8 |
| 13 | C2 x SD16 | A6.D8 | 2^{1+4}_-.Sym(5) (3840) | 1 | 12 | Co_2 |

The groups Gamma agree with the examples: Gamma = 1 exactly for the systems of the groups PSU_4(3), McL, PSU_6(2)
and Co_2, and Gamma = D8 for Aut(PSU_4(3)) = PSU_4(3).D8.

## The identification

`ident_20223.g` (a copy of `../r4c4_products/ident_products.g` for this group) constructs the products E_i x F_j and
the diagonal systems (E_i x F_j)_diag for the pairs of subgroups of index 2 of Gamma(E_i) and Gamma(F_j), and finds
each among the stored systems with IsomorphismFusionSystems (`ident_20223.out`):

- 4 x 13 = 52 products, each matching exactly one stored system.
- 30 diagonal constructions: i in {3, 4}, and j in {2, 3, 5, 8, 10, 11} (one subgroup of index 2 each) or
  j in {7, 9, 12} (three each).  All 30 match a stored system: "diagonal constructions: 30, with a stored match: 30,
  distinct stored systems matched: 26".  The stored systems 29, 35, 48 and 57 are matched by two constructions each:
  for j = 7 and j = 9 (Gamma = C2 x C2) two of the three subgroups of index 2 give isomorphic diagonal systems.  This
  is as expected from the examples: Out(PSU_4(3)) = D8 normalizes (2^2)_133 and (2^2)_122, and conjugates 2_3 to 2_3'
  (respectively 2_2 to 2_2'), so it induces an automorphism of F_7 (F_9) that swaps two of its subsystems of index 2.
- "p3.20223: 52 products and 26 diagonal systems among the stored ones; each stored system matched at most once:
  true; not matched (further): [  ]".

## Realizability

All systems on both factors are realizable.  By Proposition p:products of the 3^8 addendum, a product or diagonal
system is realizable if and only if its constituents are.  So all 78 systems are realizable: E_i x F_j by
H_i x G_j, and (E_i x F_j)_diag (i = 3, 4) by the subgroup of index 2 of H_i x G_j that maps onto the diagonal of
C2 x C2, with H_3 = Aut(PSL_3(3)), H_4 = 2F4(2) and G_j the example group of the table.

## Files

- `explore.g`, `explore.out`: the group, its direct factors, the series.
- `invariants_fast.g`, `invariants_fast.out`: invariants for the tables of Theorem Thmp^9.
- `factors_729_321.g`, `factors_729_321.out`: the systems on the two factors and their groups Gamma.
- `syl_u43.g`, `syl_u43.out`: the Sylow 3-subgroups of PSU(4,3) and PSL(4,3) of GAP are SmallGroup(729,321) and
  SmallGroup(729,307).
- `resume.sh`, `resume.g`, `resume.out`: the continuation of Stage 2 from the checkpoint of the local p3 loop.
- `ident_20223.g`, `ident_20223.out`: the identification above.
- `rerun_seed2.g`: Stage 2 with the random seed 2 (run at helper B).
- `compare_seed2.g`: the comparison of the seed-2 run with the stored systems (run at helper B; result above).
