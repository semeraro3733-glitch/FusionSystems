# p3.20218 = SmallGroup(729,307) x 3^{1+2}_+ (parent 3^8#1379028): systems found by the p3 Stage 2 queue (14 December 2026)

Stage 2 of p3.20218 had stopped inside a batch of the local p3 loop at Borel subgroup 706 of 1400.  It is continued
by worker w1 of `validation/p3_stage2/queue.sh` from 20:21:18 UTC.  The first Borel subgroup of that run, 706, gave a
system (about 20:34 UTC; |Out_F(S)| = 16, three essential classes of order 3^8).  So p3.20218 is the second p3 group
with systems, after p3.20223 = 3^{1+2}_+ x SmallGroup(729,321) (`../p3_20223/`).  Both have the parent 3^8#1379028
(code line `20218;6561;1379028;...` in `data/stage1a/p3/u2111_codes.txt`).

The Stage 2 result (number of systems, result log `logs/stage2_p3.20218_result.log`) is still open; this note is
completed when the run ends.

## The group

- `explore.out`: |Z(S)| = 9, class 3, exponent 9, d(S) = 5, |S'| = 81, |Phi(S)| = 81, abelian invariants [3,3,3,3,3].
  The direct factors (`DirectFactorsOfGroup`) are SmallGroup(729,307) and SmallGroup(27,3) = 3^{1+2}_+.
- `invariants_fast.out`: no abelian maximal subgroup, 3-rank 6, sectional rank 6.
- SmallGroup(729,307) is a Sylow 3-subgroup of PSL_4(3): the Sylow 3-subgroup of `PSL(4,3)` of GAP has IdGroup
  [729,307] (`realize_l43.out`).  It is the group UT_4(3) of unitriangular matrices.  By
  [PS, Section A.5.7] (arXiv:2003.01600) Q1, Q2, Q3 are the unipotent radicals of the maximal parabolic subgroups:
  Q1, Q3 = SmallGroup(243,37) and Q2 = 3^{1+4}_+ = SmallGroup(243,65).

## The systems on the factors

`factors_729_307.out` (AllFusionSystems, the systems F with O_3(F) = 1 and O^3(F) = F; Gamma = Gamma_{3'}(F) as in
`../r4c4_products/ident_products.g`): ten systems on SmallGroup(729,307).  The four systems on 3^{1+2}_+ are those
of PSL_3(3), 2F4(2)', Aut(PSL_3(3)) and 2F4(2), with |Gamma| = 1, 1, 2, 2 (`../p3_20223/factors_729_321.out`).

All ten systems on SmallGroup(729,307) are realizable, by [PS, Table 17].  The table lists Out_F(Q1), Out_F(Q2),
Out_F(Q3), Out_F(S) and an example group for each system; the automizers below are named as there, with the orders
of `factors_729_307.out`.  The matching of the numbering of `factors_729_307.out` (#) with the rows of Table 17:
- #1, #2, #4, #5, #8 are the fusion systems of PSL_4(3), PSL_4(3).2_3, .2_1, .2_2 and .2^2, computed in
  `realize_l43.out`.  The ATLAS names 2_1, 2_2, 2_3 are attached by the numbers of conjugacy classes (43, 49, 34) and
  the centralizer orders of the outer involutions, compared with the CTblLib tables.
- #3, #7, #9, #10 are the only systems with an Out_F(Q2) of order 240, 384, 480 and 768, in both lists.
- Rows 2 and 3 of Table 17 have the same columns (PSL_4(3).2 and Omega_8^+(2):Sym(3)), as #5 and #6 have.  #5 is the
  system of PSL_4(3).2_2, and rows 5 and 7 are taken by .2_3 and .2_1, so row 2 is #5 and row 3 is #6.

| # | Out_F(S) | Out_F(Q1), Out_F(Q3) | Out_F(Q2) (order) | Gamma | Table 17 | example |
|---|---|---|---|---|---|---|
| 1 | C2 x C2 | GL(2,3), GL(2,3) | GL(2,3) (48) | 1 | 1 | PSL_4(3) (computed) |
| 2 | C4 x C2 | GL(2,3), Q1 ~ Q3 | 4 o GL(2,3) (96) | C2 | 5 | PSL_4(3).2_3 (computed) |
| 3 | C4 x C2 | GL(2,3), Q1 ~ Q3 | 4 o SL(2,5) (240) | 1 | 6 | HN |
| 4 | C2^3 | C2 x GL(2,3), C2 x GL(2,3) | C2 x GL(2,3) (96) | C2 | 7 | PSL_4(3).2_1 (computed) |
| 5 | C2^3 | GL(2,3), Q1 ~ Q3 | C2 x GL(2,3) (96) | C2 | 2 | PSL_4(3).2_2 (computed) |
| 6 | C2^3 | GL(2,3), Q1 ~ Q3 | C2 x GL(2,3) (96) | C2 | 3 | Omega_8^+(2):Sym(3) |
| 7 | C2^3 | GL(2,3), Q1 ~ Q3 | (Q8 x Q8).Sym(3) (384) | 1 | 4 | F_4(2) |
| 8 | C2 x D8 | C2 x GL(2,3), Q1 ~ Q3 | GL(2,3).2^2 (192) | C2 x C2 | 10 | PSL_4(3).2^2 (computed) |
| 9 | C2 x D8 | C2 x GL(2,3), Q1 ~ Q3 | (4 o SL(2,5)).2 (480) | C2 | 8 | Aut(HN) |
| 10 | C2 x D8 | C2 x GL(2,3), Q1 ~ Q3 | (Q8 x Q8).Dih(12) (768) | C2 | 9 | Aut(F_4(2)) |

("Q1 ~ Q3": Q1 and Q3 are F-conjugate, so the system has two S-classes of essential subgroups of type
SmallGroup(243,37), as in `factors_729_307.out`.)

## What to expect

The products F_i x E_j (10 x 4 = 40) and the diagonal systems (F_i x E_j)_diag for the subgroups of index 2 of
Gamma(F_i) and Gamma(E_j): j in {3, 4}, and i in {2, 4, 5, 6, 9, 10} (one subgroup of index 2 each) or i = 8 (three).
That gives at most (6 + 3) x 2 = 18 diagonal constructions; isomorphic ones are counted once by
`ident_20218.g`.  By Proposition p:products of the addendum all of them are realizable, since all systems on both
factors are.

## Identification (25 December 2026)

Stage 2 (seed 1) ended at 03:02:21 UTC on 15 December with 58 systems (`logs/stage2_p3.20218_result.log`,
`data/systems/p3.20218.g`; `validation/p3_stage2/notes.md`).  `ident_20218.g` ran here on 25 December from 07:47 to
08:01:59 UTC (`gap -q -b -o 2g`, rc 0; output `ident_20218.out`).  Its last line:

    p3.20218: 40 products and 18 diagonal systems among the stored ones; each stored system matched at most once: true; not matched (further): [  ]

- The 40 products are F_j x E_i for the ten systems F_1, ..., F_10 on SmallGroup(729,307) (table above) and the four
  systems E_1, ..., E_4 on 3^{1+2}_+ (in `ident_20218.out` the product of E_i and F_j is "product #i x #j").
- The 18 diagonal systems are the 18 constructions of "What to expect": E_i with i in {3, 4} and F_j with j in
  {2, 4, 5, 6, 9, 10} (one subgroup of index 2 of Gamma(F_j) each) or j = 8 (three).  Each lies in the product, as it
  should, and no two constructions are isomorphic.
- The matched stored numbers are 1, ..., 58, each once (checked from `ident_20218.out`), so every stored system is a
  product or a diagonal system, and the constructions give pairwise non-isomorphic systems.  In 19 matches the
  constructed and stored descriptions differ only in the names of isomorphic groups (lines "matched only with a
  different description"); the test is IsomorphismFusionSystems.
- |Out_F(S)| is 16 (1 system), 32 (12), 64 (25), 128 (17) or 256 (3).

Realizability: all ten systems on SmallGroup(729,307) are realizable (the table above: PSL_4(3) and its extensions
.2_1, .2_2, .2_3, .2^2, HN, Aut(HN), Omega_8^+(2):Sym(3), F_4(2), Aut(F_4(2))), and so are E_1, ..., E_4 (PSL_3(3),
2F4(2)', Aut(PSL_3(3)), 2F4(2)).  By Proposition p:products of the 3^8 addendum, all 58 systems on S are realizable.
In Theorem Thmp^9: S_34 = p3.20218, of type PSL_3(3) x PSL_4(3).

Seed 2: `rerun_seed2.g` (Stage 2 from scratch with the random seed 2, the check made for S_33 = p3.20223) runs here
from 08:03:30 UTC on 25 December (`gap -q -b -o 2500m`, beside the two parts of p9.34830; output `rerun_seed2.out`).
It was restarted from its checkpoint at 08:35:16 after the machine restart of 08:33 UTC.  At 10:02:08 UTC it stopped at
its memory limit of 2500 MB ("reached the pre-set memory limit"), with 1241 of the 1400 Borel subgroups done (all
lines of the checkpoint `stage2_20218_seed2_ckpt.txt` kept; 13 of them with systems).  The last Borel subgroups
before the stop have three classes of essential candidates of order 6561 each.  The run is continued from the
checkpoint with a larger limit when memory here allows (after the two parts of p9.34830).
It was restarted from the checkpoint at 11:09:14 UTC with -o 2900m (and oom_score_adj 1000, so that the kernel stops it
first if memory runs short) and was in Borel subgroup 1242 (|Out_F(S)| = 64, four essential candidates of order 6561,
three automizer assignments of 12) when this session stopped it at 11:32:11 UTC, so that its core and memory go to
part y1 of p9.42162 (`validation/borel_split/notes.md`), whose result is not known.  The check resumes from the
checkpoint (1241 Borel subgroups) with a larger limit, about 6g, when memory here allows.
It was restarted from the checkpoint (1241 Borel subgroups) at 00:29:59 UTC on 26 December with -o 6g and
oom_score_adj 1000, beside three runs of p9 groups (`validation/wquot6/run_whole.sh`), with the same code as before
(`rerun_seed2.g`; output appended to `rerun_seed2.out`).  In the seed-1 run the remaining 159 Borel subgroups
(|Out_F(S)| = 64, 128, 256) took about 3.5 hours.

**Seed 2 agrees with seed 1** (26 December 2026, 03:51 UTC).
* The run resumed at 00:29:59 UTC from 1241 Borel subgroups and ended at about 03:43 UTC with DONE.
* Its log (`stage2_20218_seed2.log`) has "# 1400 Borel subgroups, 1241 of them in the checkpoint" and "# 58 fusion
  systems (13387887 ms); systems rejected only by the complete saturation test in this run: 0".
* The systems are in `systems_20218_seed2.g` (578353 bytes, sha256-16 91b01801fcae70d7).
* `compare_seed2.g` compared them with the stored systems of seed 1 (`data/systems/p3.20218.g`), run here from 03:49:49
  UTC (output `compare_seed2.out`, sha256-16 02a9a89b8037a983).  Its result line:
  "#C RESULT: 58 and 58 systems; keys agree: true; every key with differing descriptions has a bijection by
  isomorphism: true (12 keys, 12 isomorphism tests, 31264 ms)".
* The descriptions differ only in the names that StructureDescription gives to the groups, for example
  "C2 x D8 x GL(2,3)" and "C2 x GL(2,3) x D8" for the same Out_F(E).

## Files

- `explore.g`, `explore.out`: the group, its direct factors.
- `invariants_fast.g`, `invariants_fast.out`: invariants for the tables of Theorem Thmp^9.
- `factors_729_307.g`, `factors_729_307.out`: the ten systems on SmallGroup(729,307) and their groups Gamma.
- `realize_l43.g`, `realize_l43.out`: the fusion systems of PSL_4(3), PSL_4(3).2_1, .2_2, .2_3 and .2^2 (inside
  Aut(PSL(4,3)) of GAP on 80 points), matched with the systems #1, #4, #5, #2 and #8.
- `ident_20218.g`, `ident_20218.out`: identification of the stored systems as products and diagonal systems (copy of
  `../p3_20223/ident_20223.g` for this group); run on 25 December (section "Identification").
- `rerun_seed2.g`, `rerun_seed2.out`: Stage 2 with the random seed 2 (from 25 December, 08:03 UTC).
- `stage2_20218_seed2.log`, `stage2_20218_seed2_ckpt.txt`, `systems_20218_seed2.g`: its log, checkpoint and systems.
- `compare_seed2.g`, `compare_seed2.out`: the comparison of the two runs (26 December, 03:49 UTC; result above).
