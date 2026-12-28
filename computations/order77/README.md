# Order 7^7: the computation

The aim is the classification of the saturated fusion systems F with O_7(F) = 1 and O^7(F) = F on the 113 147 groups of order 7^7 = 823543, by the methods of `../order76` (order 7^6), `../order57` (order 5^7) and `../order58`
(order 5^8).  The classification is finished: there are **219 fusion systems on 2 groups**, of which 191 are exotic.  All groups were treated again with the final version of the programs, and there is one line of output for every group.

| you are looking for | where it is |
|---|---|
| the results, with an outline of the theory | Sections 9, 11.9, 12.7 and 12.9 of the [paper](../../writing/addendum/addendum.pdf) |
| all fusion systems, with generators, as GAP objects | [`../../results/7_7`](../../results/7_7/README.md) |
| the theory, with proofs | the header of `scripts/tests77.g` for Stage 1a; Sections 9 and 10 of `../order58/THEORY.md` for the rules and the direct products, and Section 12 for the last five groups |
| the outcome for every group | `data/stage1a.txt.xz` (all 113 147 groups), `data/stage1n.txt.xz` (the 554 groups that are left by Stage 1a), `data/stage2.txt`, `data/survivors.txt` (the 27 groups that are left by the rules); `python3 scripts/summary77.py` checks that they belong together and prints a summary (`validation/summary77.out`) |
| commands for all stages | `HELPERS.md` |

## The stages

| stage | groups left |
|---|--:|
| all groups of order 7^7 (SmallGroups library) | 113 147 |
| Stage 1a (`scripts/tests77.g`) | 554 |
| the rules (N1)-(N10) (`../order58/scripts/natural.g`, `scripts/stage1n.g`) | 27 |
| a theorem, the enumeration (Parker and Semeraro) or separate arguments | 2 |

**Stage 1a.**  Groups of nilpotency class at most 2 have no such system, because their order would be a power of 7^3 (M. van Beek, arXiv:2409.18870, Main Theorem).  For the others the first test is rule (R8): 3 must divide |Aut(S)|.
It takes less than 0.2 seconds and rejects most of the groups.  Then the candidates for essential subgroups are tested by the action of T = N_S(E)/E on characteristic sections, and by the subgroups of GL_n(7) for n at most 6.
The reasons for the rejection:

| reason | groups |
|---|--:|
| rule (R8): 3 does not divide the order of Aut(S) | 73 723 |
| nilpotency class at most 2 | 26 724 |
| characteristic subgroup of order p^k in all candidates | 8 479 |
| no candidate essential subgroup | 3 345 |
| characteristic subgroup of order p^k in all candidates (automorphisms) | 322 |

**The rules** use the set of all candidates and Aut(S).  The reasons for the rejection of 527 groups:

| reason | groups |
|---|--:|
| no candidate is left (N1) | 385 |
| the inequality for the rank of the centre (N3) | 90 |
| one candidate is left, and it is normal in S (N1) | 28 |
| Aut(S) does not contain the torus that belongs to a candidate (N8) | 11 |
| Aut(S) has a trivial composition factor on S/Phi(S) (N6) | 5 |
| the same with a characteristic subgroup Q in the place of S (N9) | 4 |
| a subgroup of the centre is normal in every system (N5) | 2 |
| 6^2 does not divide the order of Aut(S) (N4) | 2 |

**The last 27 groups** (`data/survivors.txt`):

| groups | how they were treated | systems |
|---|---|--:|
| 2393 = B(7,7;0,0,0,0), of maximal class | theorems of Craven, Oliver and Semeraro (arXiv:1606.05133): `scripts/count_index_p.g`, `validation/count_index_p.out` | 89 |
| 111015 = 7^{1+2}_+ x SmallGroup(7^4,7) | Theorem 17 of `../order58/THEORY.md` on direct products; `../order58/scripts/products58.g` with `PR_JOB := "7:3x4"`, `validation/products_7_3x4.out` | 130 |
| 111016 = 7^{1+2}_+ x SmallGroup(7^4,8) | the same theorem; on the second factor only the elementary abelian subgroup of index 7 can be essential, so there is no system F_2 with O_7(F_2) = 1 | 0 |
| 9655, 9697, 9772, 9847, 9956, 10165, 10274, 10419, 10830, 11241, 14104, 16967, 17116, 17921, 23577, 23858, 24663, 25468, 31075 | the enumeration, Stage 2 (`scripts/run_stage2_77.g`, `data/stage2.txt`, logs in `logs/stage2.txt.xz`) | 0 |
| 44516, 44546, 44755, 44956, which contain UT_3(49) with index 7 | Proposition 20 of `../order58/THEORY.md`; `scripts/check_open77.g`, `validation/open77.out` | 0 |
| 78084 | Proposition 21 of `../order58/THEORY.md`; the same files; confirmed by the enumeration in Stage 2, `validation/stage2_78084.out` | 0 |

The other eleven groups of maximal class that are left by Stage 1a are rejected by the rules.  They are also excluded by a theorem of Grazian and Parker (arXiv:2011.05011, Theorem C; Proposition 8.1 of the paper): for the 198 groups of maximal class of
order 7^7 it gives a criterion in terms of Aut(S) (`scripts/check_maxclass77.g`, with the proof in its header).

## Results

**219 fusion systems on 2 groups**, of which 191 are exotic.  All other groups have none.

| S | systems | exotic | how |
|---|--:|--:|---|
| SmallGroup(7^7,2393) = B(7,7;0,0,0,0), a Sylow 7-subgroup of PGL_7(q), v_7(q-1) = 1 | 89 | 86 | an elementary abelian group of order 7^6 extended by an element of order 7 with one Jordan block; generators: `scripts/construct_2393.g` |
| SmallGroup(7^7,111015) = 7^{1+2}_+ x SmallGroup(7^4,7) | 130 | 105 | `../order58/scripts/products58.g` with `PR_JOB := "7:3x4"`, `validation/products_7_3x4.out`; the realizable ones: `../order58/scripts/realizable_products.g`; generators: `../order58/scripts/construct_products.g` |

Both numbers were confirmed by second programs, which were written by helper sessions without knowledge of the first ones:

* `validation/index_p_second.g` for 2393: the numbers agree for every group O^{7'}(Aut_F(A)) and every group Out_F(S), and also the three realizable systems are the same;
* `validation/second_count77.g` for both groups: 89 systems, 86 of them exotic, and 130 systems, 105 of them exotic.

`../../results/check.g` accepts all 219 systems, and all of them pass the test for saturation, O_7(F) = 1 and O^7(F) = F.

## Files

| file | content |
|---|---|
| `scripts/common.g` | settings (p = 7, exponent 7); the tables for GL_n(7) are those of `../order76/data` |
| `scripts/tests77.g` | the tests of Stage 1a, with the theory |
| `scripts/stage1a.g`, `scripts/run_stage1a.py` | Stage 1a for a range of groups, on several cores |
| `scripts/stage1n.g` | the rules (N1)-(N10) of `../order58/scripts/natural.g` for the groups that are left by Stage 1a |
| `scripts/run_stage2_77.g` | Stage 2: the enumeration of all systems on one group |
| `scripts/index_p.g`, `scripts/count_index_p.g` | the number of systems on groups S = A<x> with A elementary abelian of order p^m, m < p, and x with one Jordan block on A; tests: 30, 8, 58 and 79 systems on 5^4#7, 7^4#7, 5^5#30 and 7^6#794 |
| `scripts/construct_2393.g` | the 89 systems on SmallGroup(7^7,2393) with generators |
| `scripts/table_2393.py`, `tables/sys_2393.tex` | the two tables of these systems in the paper, read off from `../../results/7_7/2393.g` |
| `scripts/products77.g`, `validation/products_cands.out` | the assumptions of the theorem on direct products |
| `scripts/check_open77.g`, `validation/open77.out` | the properties of the last five groups that are used in Section 12 of `../order58/THEORY.md` |
| `scripts/check_maxclass77.g`, `validation/maxclass77.out` | the criterion for the 198 groups of maximal class |
| `scripts/ut349.g` | the automorphism group of UT_3(49) for the groups 44516, 44546, 44755 and 44956 |
| `scripts/h77.g`, `logs/h77.out` | cohomology groups used in the theory: H^1(L_2(49), O) = 0 and Ext^1 between the simple modules of SL_2(7) |
| `scripts/stage1b.g`, `scripts/check_torus77.g` | Stage 1b (the tests with Aut(S) that were used before there were the rules (N1)-(N10)), and a program that prints the candidates of a group that are left by all rules |
| `scripts/summary77.py`, `validation/summary77.out` | checks that the data files belong together, and prints the numbers of this page |
| `data/stage1a.txt.xz` | one line for each of the 113 147 groups: number; status; pass; reason, or invariants and candidates |
| `data/stage1a_reports.txt` | the ranges of the final run of Stage 1a, with check sums |
| `data/after_stage1a.txt` | the 554 groups that are left by Stage 1a |
| `data/stage1n.txt.xz` | one line for each of them: number; status; reason, or remaining candidates; time in ms |
| `data/survivors.txt` | the 27 groups that are left by the rules, with the number of systems and the way in which they were treated |
| `data/stage2.txt`, `logs/stage2.txt.xz` | the enumeration for 19 of them: number of systems, number of Borel subgroups, time; the logs |
| `validation/index_p_second.g` | the second count for 2393, with matrices for all groups Aut_F(A) and the realizability of every system; tests: 30, 8 and 58 systems on 5^4#7, 7^4#7 and 5^5#30 |
| `validation/second_count77.g` | a separate count for both groups (89 and 130 systems), written by another helper session before it opened the other programs; tests: 30, 58, 8, 10 and 79 systems on 5^4#7, 5^5#30, 7^4#7, 7^5#32 and 7^6#794 |
| `validation/second_count77_check.g` | the list of the groups O^{7'}(Aut_F(A)) for this count, derived from the 7-modular character tables and not taken from the literature |
| `validation/stage2_78084.out` | the enumeration for the group 78084, which is excluded by an argument: 448 Borel subgroups, no system |
| `HELPERS.md` | commands for all stages, as they were given to the helper sessions |

## Validation of Stage 1a

`tests77.g` was compared with the classification in `../order76` on all 860 groups of order 7^6 (finished on 27 December 2026, about 20 minutes).  No group that
the old test rejected survives the new test, and the new test rejects six groups that survived the old one: five of class 2 and number 335,
which has no system.  122 groups survive both tests.  The groups with systems are 262 and 302, of class 2, and 773, 780, 794 and 807.  These four survive, and
all 361 essential subgroups of their 121 systems are among the candidates.

Rule (R8) was added after this comparison.  It keeps these four groups; of the 666 groups of order 7^6 of class at least 3 and rank at most 3 it keeps 324.
On the numbers 4001-4060 of order 7^7 the versions with and without (R8) leave the same four groups.

The rules (N1)-(N10) were checked on all known fusion systems: see `../order58/README.md`.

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
* 28 December 2026, 08:42 UTC: the repetition with the final programs is finished.  Stage 1a: three helper sessions computed all 113 147 groups again in seven ranges; the same 554 groups survive, no group is open, and for the numbers
  70001-80000 and 100001-113147, for which the output of the first run was kept, all lines are identical.  The rules (N1)-(N10): 27 groups are left.  Stage 2: no system on any of the 19 groups to which no theorem was applied (912 Borel
  subgroups).  There is one line for every group in `data/stage1a.txt.xz` and `data/stage1n.txt.xz`; `scripts/summary77.py` checks these files.  The results are now Section 9 of the paper in `../../writing/addendum`.
* 28 December 2026, 09:12 UTC: a helper session has finished the enumeration for the group 78084 (about an hour): no system, as Proposition 21 of `../order58/THEORY.md` says.
