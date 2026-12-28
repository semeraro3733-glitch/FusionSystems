# Order 7^7: the computation

Started on 27 December 2026, alongside the order 5^8 (`../order58`).  The results, with the theory, are described in the note [`order_7_7.pdf`](../../writing/in_progress/order_7_7.pdf).  The aim is the classification of the saturated fusion systems F
with O_7(F) = 1 and O^7(F) = F on the 113147 groups of order 7^7 = 823543, by the methods of `../order76` (order 7^6) and
`../order57` (order 5^7).

* Nilpotency class at most 2: there is no such system, because the order of the group would be a power of 7^3 (M. van Beek,
  arXiv:2409.18870, Main Theorem).  These groups are rejected at once.
* Class at least 3: the usual three stages.  Stage 1a is new here (`scripts/tests77.g`): most groups are rejected by the action of
  T = N_S(E)/E on characteristic sections of the candidates E, before any automorphism group is computed.  The lemma behind it, with
  its proof, is in the header of the file.  Since 27 December 2026, 15:45 UTC, a first test comes before everything else: 3 must divide
  |Aut(S)| (rule (R8), with its proof in the same header).  It takes less than 0.2 seconds and rejects most groups of the numbers
  1-80000, among them the four groups whose computation had failed for lack of memory (56194, 57419, 59820, 62221).

## State on 28 December 2026

**All 113 147 groups have been treated.  There are 219 fusion systems on 2 groups, of which 191 are exotic.**

| S | systems | exotic | how |
|---|--:|--:|---|
| SmallGroup(7^7,2393) = B(7,7;0,0,0,0), a Sylow 7-subgroup of PGL_7(q), v_7(q-1) = 1 | 89 | 86 | of maximal class, with an elementary abelian subgroup of order 7^6; counted with the theorems of Craven, Oliver and Semeraro (arXiv:1606.05133): `scripts/count_index_p.g`, `validation/count_index_p.out`; second, independent count: `validation/index_p_second.g`, `validation/index_p_second.out`; generators: `scripts/construct_2393.g` |
| SmallGroup(7^7,111015) = 7^{1+2}_+ x SmallGroup(7^4,7) | 130 | 105 | Theorem 17 of `../order58/THEORY.md`; `../order58/scripts/products58.g` with `PR_JOB := "7:3x4"`, `validation/products_7_3x4.out`; the realizable ones: `../order58/scripts/realizable_products.g`; generators: `../order58/scripts/construct_products.g` |

| step | groups left |
|---|--:|
| Stage 1a (`scripts/tests77.g`): general tests and rule (R8) | 554 |
| groups of maximal class (Grazian and Parker, arXiv:2011.05011, Theorem C; Proposition 2.2 of the note) | 12 -> 1 (2393) |
| direct products with 7^{1+2}_+ | 4 -> 1 (111015) |
| the other 538 groups: rules (N1)-(N10) (`../order58/scripts/natural.g`), tests with Aut(S), enumeration (0 systems on 24 groups) | 5 |
| separate arguments for 44516, 44546, 44755, 44956 and 78084 (Section 12 of `../order58/THEORY.md`; `scripts/check_open77.g`, `validation/open77.out`) | 0 |

*Still to be done:* the third and fourth step were carried out while the rules were being developed.  They are being repeated for all 554 groups with the final version of the programs, and one file will contain the outcome for every group.

All 219 fusion systems are in [`../../results/7_7`](../../results/7_7/README.md), with generators.  The number 89 was confirmed by a second program, which was written by a helper session without knowledge of the first one: the numbers agree for every group
O^{7'}(Aut_F(A)) and every group Out_F(S), and also the three realizable systems are the same.

* **Groups of maximal class.**  Three groups of maximal class among the survivors have an abelian subgroup gamma_1(S) of order 7^6.  For the others Theorem C of Grazian and Parker gives a criterion for the existence of a system, in terms of
  Aut(S) (`scripts/check_maxclass77.g`, with the proof in its header): none of the 198 groups of maximal class of order 7^7 satisfies it.  Of the groups with gamma_1(S) abelian only 2393 has the necessary automorphisms.
* **Direct products.**  The groups 7^{1+2}_+ x 7^4#i, i = 7, 8, 9, 10, are the numbers 111015, 111016, 111018 and 111017.  They satisfy the assumptions of Theorem 17 of `../order58/THEORY.md` (`validation/products_cands.out`), so that all their systems are products
  of systems on the factors (up to extensions of index prime to 7).  There are 13 systems on 7^{1+2}_+ and 8 on 7^4#7, and none on 7^4#8, 7^4#9 and 7^4#10, where the only candidate for an essential subgroup is normal.

## Files

| file | content |
|---|---|
| `scripts/common.g` | settings (p = 7, exponent 7); the tables for GL_n(7) are those of `../order76/data` |
| `scripts/tests77.g` | the tests of Stage 1a, with the theory |
| `scripts/h77.g`, `logs/h77.out` | the cohomology groups used in the lemma: H^1(L_2(49), O) = 0 and Ext^1 between the simple modules of SL_2(7) |
| `scripts/stage1a.g`, `scripts/run_stage1a.py` | Stage 1a for a range of groups, on several cores |
| `scripts/stage1n.g` | the rules (N1)-(N10) of `../order58/scripts/natural.g` for the survivors of Stage 1a (theory: Section 9 of `../order58/THEORY.md`) |
| `scripts/stage1b.g` | Stage 1b: the tests with Aut(S) |
| `scripts/run_stage2_77.g` | Stage 2: the enumeration of all systems on one group |
| `scripts/check_maxclass77.g` | the criterion for groups of maximal class |
| `scripts/products77.g` | the assumptions of the theorem on direct products |
| `scripts/check_open77.g` | the properties of the last groups that are used in Section 12 of `../order58/THEORY.md` |
| `scripts/index_p.g`, `scripts/count_index_p.g` | the number of systems on groups S = A<x> with A elementary abelian of order p^m, m < p, and x with one Jordan block on A; tests: 30, 8, 58 and 79 systems on 5^4#7, 7^4#7, 5^5#30 and 7^6#794 |
| `validation/index_p_second.g` | the second count, with matrices for all groups Aut_F(A) and the realizability of every system; tests: 30, 8 and 58 systems on 5^4#7, 7^4#7 and 5^5#30 |
| `validation/second_count77.g` | a separate count for both groups (89 and 130 systems), written by another helper session before it opened the other programs; tests: 30, 58, 8, 10 and 79 systems on 5^4#7, 5^5#30, 7^4#7, 7^5#32 and 7^6#794 |
| `validation/second_count77_check.g` | the list of the groups O^{7'}(Aut_F(A)) for this count, derived from the 7-modular character tables and not taken from the literature |
| `scripts/construct_2393.g` | the 89 systems on SmallGroup(7^7,2393) with generators |
| `scripts/check_torus77.g` | prints the candidates of a group that are left by all rules |
| `scripts/ut349.g` | the automorphism group of UT_3(49) for the groups 44516, 44546, 44755 and 44956 |
| `data/after_stage1a.txt` | the 554 groups that are left by Stage 1a |
| `data/stage1a/<first>_<last>.txt.xz` | one line per group: number; status; pass; reason, or invariants and candidates; time in ms (the ranges that are not here will be added after the repetition) |
| `HELPERS.md` | instructions for the helper sessions |

## Validation of Stage 1a

`tests77.g` was compared with the classification in `../order76` on all 860 groups of order 7^6 (finished on 27 December, about 20 minutes).  No group that
the old test rejected survives the new test, and the new test rejects six groups that survived the old one: five of class 2 (see above) and number 335,
which has no system.  122 groups survive both tests.  The groups with systems are 262 and 302, of class 2, and 773, 780, 794 and 807.  These four survive, and
all 361 essential subgroups of their 121 systems are among the candidates.

Rule (R8) was added after this comparison.  It keeps these four groups; of the 666 groups of order 7^6 of class at least 3 and rank at most 3 it keeps 324.
On the numbers 4001-4060 of order 7^7 the versions with and without (R8) leave the same four groups.

## Log

* 27 December 2026: scripts written; validation on the groups of order 7^6 started.
* 27 December 2026, 15:20 UTC: validation finished.  Two helper sessions compute Stage 1a in ranges of 5000 groups: numbers 1-5000: 761 survive;
  55001-60000: none survives, and three groups (56194, 57419, 59820) are open, because the computation of their automorphism groups needs too much memory.
* 27 December 2026, 15:45 UTC: rule (R8) added.  Numbers 60001-65000: 4 survive (64622-64625), 65001-70000: 3 survive (69833, 69838, 69867).  With (R8) applied to the
  old lists, 104 of the 761 survivors among the numbers 1-5000 are left, and no group is open any more.
* 27 December 2026, 17:02 UTC: Stage 1a is finished for the numbers 1-80000: 449 groups survive (104 of 1-5000, 63 of 5001-25000, 14 of 25001-40000, one of 40001-55000, 7 of 55001-70000
  and 260 of 70001-80000), and four are open (44516, 44546, 44755, 44956: memory).  New rules (N1)-(N4) for these survivors: `scripts/stage1n.g`.
* 27 December 2026, 17:29 UTC: Stage 1a: 80001-100000: all groups are rejected (class at most 2); 100001-105000: 18 survive.  With the rules (N1)-(N4) about 25 of the first 350 survivors are left; the rules (N2b) and (N5)
  are new and will reduce this number.
* 27 December 2026, 20:34 UTC: Stage 1a is finished except for the four groups that need too much memory: 550 survivors.  The rules, the tests with Aut(S), Stage 2 (0 systems on 23 groups), the criterion for groups of maximal class and the theorem on
  products finish all of them except 78084 and 78160, and the number of systems on 2393 is still to be counted.
* 27 December 2026, 21:40 UTC: 78160 is rejected by the final rules.  The four groups that needed too much memory have a subgroup UT_3(49) of index 7, whose automorphism group is known; they survive Stage 1a, and a short argument shows that they have no
  systems.  The same holds for 78084, the product of a group of order 7^6 and a group of order 7.  The systems on 2393 are counted: 89.
* 27 December 2026, 22:35 UTC: second count for 2393: 89 systems, 3 of them realizable.  The systems on 111015 are in `../../results/7_7`.
* 28 December 2026, 07:15 UTC: all 219 fusion systems are in `../../results/7_7` with generators.  A helper session has read Section 12 of `../order58/THEORY.md` (the last groups of order 7^7) again; some passages
  are written in more detail now, and five checks were added to `scripts/check_open77.g`; no result changed.  The repetition with the final programs is running: Stage 1a for all groups on the helper sessions, the rules for
  the 554 survivors in the main session.
* 28 December 2026, 07:45 UTC: a second, separate count of all systems of this order by a helper session (`validation/second_count77.g`): 89 on 2393, 86 of them exotic, and 130 on 111015, 105 of them exotic.  `results/check.g` accepts the two files in `../../results/7_7`:
  219 systems on 2 groups, no failure; five of them were also tested for saturation.
