# Order 5^8: the computation

The aim is the classification of the saturated fusion systems F with O_5(F) = 1 and O^5(F) = F on the groups of order 5^8 = 390625, by the methods of
`../order57` (order 5^7) and `../order39` (order 3^9).  The classification is finished: there are **1 030 fusion systems on 8 groups**, of which 954 are exotic.  All groups were treated again with the final version of the programs, and there is one line of output
for every group.

| you are looking for | where it is |
|---|---|
| the results, with the proofs that are needed for them | Sections 7, 11.7, 12.7 and 12.8 of the [paper](../../writing/addendum/addendum.pdf) |
| all fusion systems, with generators, as GAP objects | [`../../results/5_8`](../../results/5_8/README.md) |
| the complete theory, with proofs | `THEORY.md` |
| the outcome for every group | `data/stage1n.txt.xz` (all 7 010 entries), `data/survivors.txt` (the 27 entries that are left by the rules); `python3 scripts/summary58.py` prints a summary |
| the groups that were finished by the enumeration or by hand during the work | `data/stage2/results.txt` |
| commands for all stages | `HELPERS.md` |

## Which groups have to be tested

The groups of order 5^8 are not in the SmallGroups library and have to be generated.  About 8.5 * 10^7 of them have 5-class 2; they are covered by the classification of van Beek for groups of
nilpotency class two (arXiv:2409.18870).  For the others a saturated system with O_5(F) = 1 needs an automorphism of S of order prime to 5 (Diaz, Glesser, Mazza and Park), so that only the groups
with such an automorphism have to be generated.  By Sections 2 to 6 of `THEORY.md` it is enough to test

* class at least 4, with an automorphism of order 2 of the kind described there (mode C): 109 805 pairs (S, class of the automorphism);
* class exactly 3, with an automorphism of order 4 (mode A): 106 869 pairs;
* 41 further groups (`scripts/extra58.g`), for which the automorphism need not exist.

`data/lists/` contains the lists (`k5`, `k6`, `k7a`, `k7b`: parents of order 5^5, 5^6 and 5^7), and in `after_al` the 6 969 entries that are left by the first test, with the 41 further groups.  (A few groups occur more than once in this list, with different ids.)

The id of a group, for example 7.1287.10120, consists of the exponent of the order of the parent P = S/K (K the last term of the lower exponent-5 central series), its number in the SmallGroups library, and the
digits of the subspace that defines S; the function `S58_GroupOfId` in `scripts/stage1a58.g` constructs the group.

## The stages

| stage | groups |
|---|---|
| test with the automorphism (`scripts/altest58.g`) | about 7 450 of the 216 674 pairs are left |
| general tests (`scripts/tests58.g`) and rules (N1)-(N10) (`scripts/natural.g`): the stage `1n` | 27 of the 7 010 entries are left, which are 19 different groups |
| tests with Aut(S) (`scripts/stage1b58.g`), a theorem or the enumeration (Parker and Semeraro) | 8 groups have fusion systems (13 of the 27 entries), 11 groups have none (14 entries): `data/survivors.txt` |

The reasons for the rejection of the other 6 983 entries:

| reason | entries |
|---|--:|
| all candidates for essential subgroups contain a common characteristic subgroup of S that is also characteristic in them, or invariant under their automorphism groups | 3 921 |
| there is no candidate | 2 189 |
| (N1): no candidate, or only one normal subgroup, is left | 428 |
| (N3): the centre of S is too large | 342 |
| (N8), (N9): Aut(S), or Aut(Q) for a characteristic subgroup Q, does not contain the torus of the automizer of an essential subgroup | 47 |
| (N4): 4 does not divide the order of Aut(S) | 30 |
| (N5), (N6), (N7): invariant subgroups of the centre, trivial composition factors | 26 |

The last groups were settled by arguments: Theorem 17 and Propositions 16D, 16E, 16H and 16I of `THEORY.md`; the facts about the groups that the proofs use are checked by `scripts/check_open58.g` (`validation/open58.out`).

## Results

**1 030 fusion systems on 8 groups**, of which 954 are exotic.  All other groups have none.

| S | systems | exotic | how |
|---|--:|--:|---|
| S_0, a Sylow 5-subgroup of PSp_4(25) | 33 | 28 | `../families/order5_8`; known (Grazian, Parker, Semeraro and van Beek, arXiv:2502.20873) |
| S_1, the centralizer of Z_2(P) in a Sylow 5-subgroup P of the Monster | 9 | 9 | `../families/order5_8`; known (van Beek, arXiv:2201.01790) |
| S_w (w a generator of GF(25)^*) | 4 | 4 | `../families/order5_8`; new |
| 7.1287.10120 = B(5,8;0,1,0,0), of maximal class | 7 | 7 | Section 8 of `THEORY.md` |
| 7.1287.10020 = B(5,8;0,0,0,0), a Sylow 5-subgroup of PSL_5(q), where 25 divides q-1 exactly | 30 | 27 | Section 8 of `THEORY.md`, `scripts/psl5.g` |
| (C_5 wr C_5) x C_5^2, Sylow 5-subgroup of Alt(35) | 13 | 1 | Section 11 of `THEORY.md`, `scripts/b4.g` |
| 5^{1+2}_+ x 5^5#30 | 186 | 175 | Section 10 of `THEORY.md`, `scripts/products58.g`, `scripts/realizable_products.g` |
| 5^4#7 x 5^4#7 | 748 | 703 | Section 10 of `THEORY.md`, `scripts/products58.g`, `scripts/realizable_products.g` |

* **Groups of maximal class.**  57 groups of maximal class of order 5^8 have an automorphism of order 2.  In four of them gamma_1(S) is abelian; their systems are known.  Of the other 53 groups exactly one has systems with
  O_5(F) = 1 and O^5(F) = F: the group 7.1287.10120.  All essential subgroups are pearls 5^2 with automizer SL_2(5), at most one S-class in each of the five maximal subgroups other than gamma_1(S), and Out_F(S) is cyclic of
  order 4.  Aut(S) permutes these five subgroups cyclically, and the seven systems correspond to the seven orbits on their non-empty subsets.  S is the group B(5,8;0,1,0,0) of Blackburn
  (`scripts/present_maxclass58.g`, `validation/present_maxclass.out`).  By Theorem C of Grazian and Parker (arXiv:2011.05011) all seven are simple and
  exotic.  The result was checked with an independent criterion (`scripts/check_maxclass58.g`, `validation/maxclass.out`).
* **Direct products.**  Theorem 17 of `THEORY.md` reduces the systems on most direct products to the systems on the factors.  `scripts/products58.g` counts them, and `scripts/construct_products.g` constructs all of them with generators.
* **The number 1 030 was counted twice.**  `scripts/count58.g` and `scripts/count58_types.g` were written by a helper session without the programs above; they start from the lists of groups Out_F(S) and of possible automizers and count up to
  isomorphism: 33 + 748 + 186 + 13 + 30 + 7 systems, and the 9 + 4 systems on S_1 and S_w (`validation/count58.out`).

## Validation

All systems known from the orders 5^3 to 5^7 and from `../families` are used as a check (`scripts/check_known58.g`; logs in `validation/`): every
essential subgroup of maximal order must be found by the test with the automorphism, and every essential subgroup by the general tests.  Finished:

| systems | test with the automorphism | general tests |
|---|---|---|
| on groups of order 5^3 | 3 | |
| 5^4 | 30 | 30 |
| 5^5 | 58 | 58 |
| 5^6 | 102 (2 exceptions, see below) | 102 |
| 5^7: numbers 1287, 1297, 1321, 1360, 1363, 1374, 1384 | 11 | 11 |
| 5^7: number 23224 | 29 | 29 |
| 5^7: number 32953 | 107 | 107 |
| direct products 5^3 x 5^5 | 40 | 60 |
| direct products 5^4 x 5^4 | 60 | 60 |
| S_1 (nine systems of van Beek) and S_w | 13 | 13 |
| total | 453, no failure | 470, no failure |

The rules (N1)-(N10) are checked separately (`scripts/check_natural.g`): for every known system the program must accept the set of all essential subgroups.  This was done for 1 598 systems of the
orders 5^3 to 5^8 and 7^3 to 7^6, among them the 900 products of two systems on 5^4#7 (logs `validation/natural_*.out`), without a failure, and the inequalities in the rules (N3), (N6) and (N7) were also tested with the true group Aut_F(S) for all invariant subgroups.  A second program for the rules (N8)-(N10)
(`scripts/natural_second.g`, written independently by one of the helper sessions) also accepts all known systems, and gives the same result on the groups for which it was run.  One warning: rule (N9) does not apply to any class of essential subgroups of the known systems, so these systems do not test it.  It is checked by its proof, by
the second program, and by the enumeration for some of the groups that it rejects.  The tests with Aut(S), after these rules, are checked with `scripts/check_1b58.g`: every essential subgroup must be left.  The faster
functions of `scripts/fast58.g` gave the same result as the older ones on 218 groups, and the checks on known systems were repeated with them, without a failure.

The two exceptions are systems on C_5 wr C_5, for which the theory (Proposition 6 of `THEORY.md`) allows that the automorphism does not exist.

The rules were also compared with the enumeration.  On 126 groups of order 5^8 both were run: the rules reject 108 of them, and the enumeration finds no system on any of these 108; of the other 18 groups 10 (as ids, 8 groups) have systems
(`validation/rules_against_stage2.txt`).  In addition a helper session enumerated the systems on some groups that are finished by the rules (N8) and (N9) or by separate arguments.  With the candidates
reduced by (N1)-(N7) only, there are no systems on 7.22389.0100100100, 7.22389.0100100200, 7.22389.0100100300, 7.22389.0100100400, 7.22389.1000000000, 7.22394.100000000, 7.22423.1000000000 and 7.115.1144041
(a test of (N9)); with the candidates reduced also by (N8) there are none on 7.13414.010020000 and 7.13414.200010000.  For 7.22389.0100100000 (time) and 7.4145.031200000 (memory) the enumeration did not finish;
these two groups are settled by the proofs only.

Two more checks were made by a helper session.  The rules also accept 217 further systems of order 5^8 which were constructed with generators: 174 products on 5^{1+2}_+ x 5^5#30, the 30 systems on 7.1287.10020 and the 13 on
(C_5 wr C_5) x C_5^2.  And the lists of pairs (a group S of order 5^8, a class of automorphisms of S) were counted a second time for every parent, with programs which were written independently.  There is no difference:

* By descendants (`validation/second_descendants.py`, `.g`).  Here all immediate descendants of order 5^8 of a parent are generated, and the classes are counted in Aut(S).  This was done for 3 814 of the 3 817 groups of order 5^5, 5^6
  and 5^7 which have such descendants, 28 829 737 groups S in all.  The other three parents (6.38, 6.220 and 7.34289) have too many descendants in one step for the pq program.  This also shows that the parents which do not occur in our
  lists give no pairs.
* By automorphisms of the parents (`validation/second_automorphisms.py`, `.g` and `validation/second_orbits.c`), the method of our lists, for all 3 817 parents.  Every single
  entry of the lists was checked as well: the automorphisms which belong to a parent are pairwise not conjugate, and the entries are in pairwise different orbits.  So the lists contain every pair exactly once.

The table `validation/second_enumeration.txt` contains the numbers for each parent, and explains the two ways.

All 1 030 fusion systems of `../../results/5_8` were tested directly (`../../results/check.g` with `SAT := 1`): each of them is saturated, O_5(F) = 1 and O^5(F) = F.

## Log

* 27 December 2026: directory created; first the two new families in `../families`.
* 27 December 2026, 13:55 UTC: theory, lists and tests published; the first test has treated about 14000 of the 102268 entries of mode C from
  the parents of order 5^7.
* 27 December 2026, 15:20 UTC: the lists are complete except for one parent; the test with the automorphism is finished for class at least 4 (7 041 of
  109 805 pairs are left); all checks on known systems are finished without a failure.
* 27 December 2026, 15:45 UTC: `THEORY.md` read again line by line against the programs: no gap; the exceptional groups of Section 7, the numbers of pairs
  and the choice of the eigenvectors are described more precisely.  The tests with Aut(S) work with the runner `scripts/run_list58.py`.
* 27 December 2026, 16:20 UTC: Stage 2 works (`scripts/run_stage2_58.g`, `scripts/run_stage2_list58.py`).  The groups of maximal class are finished: one group with seven systems, all exotic.
* 27 December 2026, 17:02 UTC: new rules (N1)-(N4) for the survivors of the general tests, with proofs in Section 9 of `THEORY.md` (`scripts/natural.g`, stage `1n`).  They
  concern the centre of S and candidates E = N x C or N o C with a natural SL_2(5)-module N, which is the shape of most of the survivors.  The check on known systems is running
  (`scripts/check_natural.g`).  Stage 2 is finished for 40 more groups whose candidates have order at most 5^5: no systems.
* 27 December 2026, 17:29 UTC: two more rules: (N2b) (Proposition 15) and (N5), on the subgroups of the centre that are invariant under Aut(S); the rules are now applied to all sets of candidates that can be the set of
  the essential subgroups.  `scripts/fast58.g`: faster versions of five steps (automorphism groups of candidates E with |Phi(E)| = 5 written down, composition factors instead of PCore).  Most groups that had survived all
  earlier tests are rejected now in a few seconds.
* 27 December 2026, 19:56 UTC: the rules (N3), (N5), (N6), (N7) now also cover essential subgroups with |N_S(E)/E| = 25 (Section 9 of `THEORY.md`); they reject two of the groups that had been left.  Products are settled by Theorem 17, four groups
  with the parent 6.92 by Proposition 16D, and the five groups with the parent UT_3(25) by Proposition 16E: four of them are the groups S_0 (twice), S_1 and S_w, and the fifth has no systems.  12 groups are left, all of them in the enumeration.
* 27 December 2026, 20:34 UTC: three more rules: (N8) and (N9), the torus of the automizer of an essential subgroup of natural type must come from Aut(S) or from Aut(Q), Q characteristic in S, and (N10), on the Jordan blocks if the automizer
  has only composition factors of dimension 1 and 2.  With them and Propositions 16F to 16I the last 12 groups are finished: none of them has a system.  For two of them Stage 2 gave the same result.
* 27 December 2026, 21:45 UTC: new layout of the repository.  All systems of product type and the systems on the groups of maximal class are divided into realizable and exotic ones: 76 and 954.  Next: the repetition with the final programs (`HELPERS.md`, last section).
* 27 December 2026, 21:50 UTC: the repetition with the final programs starts on three helper sessions.  Correction in `scripts/natural.g`: the program stopped with an error if (N8) excluded all of more than 12 classes of candidates (a
  missing component in the result; no result was wrong).
* 28 December 2026, 07:15 UTC: all 1 030 fusion systems are in `../../results/5_8` with generators.  The repetition is finished: 7 010 entries, no open case; 27 entries (19 groups) are left by the rules, all of them known before, and 8 of these
  groups have fusion systems.
