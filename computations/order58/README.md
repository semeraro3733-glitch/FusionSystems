# Saturated fusion systems on groups of order 5^8

Started on 27 December 2026.  The aim is the classification of the saturated fusion systems F with O_5(F) = 1 and
O^5(F) = F on the groups of order 5^8 = 390625, by the methods of `../order57` (order 5^7) and `../order39` (order 3^9).

The groups of order 5^8 are not in the SmallGroups library and have to be generated.  A first estimate (27 December):
about 8.5 * 10^7 groups have 5-class 2; they are covered by the classification of van Beek for groups of nilpotency class
two (arXiv:2409.18870).  For the others a saturated system with O_5(F) = 1 needs an automorphism of S of order prime to 5
(Diaz, Glesser, Mazza and Park), so that only the groups with such an automorphism have to be generated.

The theory is written up in `THEORY.md` (draft).  The groups that have to be tested:

* class at least 4, with an automorphism of order 2 of the kind described there (mode C): 109 805 pairs (S, class of the automorphism);
* class exactly 3, with an automorphism of order 4 (mode A): 105 577 pairs, and those of one last parent of order 5^7 (number 34289), which is still running;
* 41 further groups (`scripts/extra58.g`), for which the automorphism need not exist.

`data/lists/` contains the lists (`k5`, `k6`, `k7a`, `k7b`: parents of order 5^5, 5^6 and 5^7).  Three stages follow: the test with the
automorphism (`scripts/altest58.g`), the general tests (`scripts/tests58.g`), the tests with Aut(S), and then the enumeration of Parker and Semeraro.
Between the general tests and the tests with Aut(S) come the rules (N1)-(N5) (`scripts/natural.g`, Section 9 of `THEORY.md`).  `HELPERS.md` has the commands.

## State on 27 December, 17:29 UTC

| stage | class at least 4 | class 3 | the 41 further groups |
|---|---|---|---|
| lists | 109 805, complete | 105 577 + parent 34289 | 41 |
| test with the automorphism | finished: 7 041 left | finished except for parent 34289: 406 left | not used |
| general tests | 201 of the first 1 356 groups and 317 of the next 2 513 survive (4 are open); 2 466 entries are running | 30 of 613 entries of one list survive; 106 entries are running | finished: 14 left |
| rules (N1)-(N5), then tests with Aut(S) | running; almost all groups are rejected | none of the 30 is left | the 12 survivors that are not covered by known results all survive; they are treated as products |
| enumeration of the systems | finished for 95 groups | | |

(The numbers in the row "test with the automorphism" are pairs; a group can occur in several of them.)

## Results so far

* **Groups of maximal class** (`THEORY.md`, Section 8).  57 groups of maximal class of order 5^8 have an automorphism of order 2.  In four of them gamma_1(S) is abelian; their systems are known.
  Of the other 53 groups exactly one has systems F with O_5(F) = 1 and O^5(F) = F: the group 7.1287.10120, with **7 systems** (`data/systems/7.1287.10120.g`).  All essential subgroups are pearls 5^2 with
  automizer SL_2(5), at most one S-class in each of the five maximal subgroups other than gamma_1(S), and Out_F(S) is cyclic of order 4.  The seven systems correspond to the seven orbits of a dihedral group of order 10 on the
  non-empty subsets of these five subgroups.  By Theorem C of Grazian and Parker (arXiv:2011.05011) all seven are simple and exotic.  The result was checked with an independent criterion
  (`scripts/check_maxclass58.g`, `validation/maxclass.out`).
* 7.664.10100 and 7.897.1010 (class 6, 5^3 as smallest candidate) survive all tests but have no such system.
* 40 more groups, whose candidates have order at most 5^5, have no such system.

`data/stage2/results.txt` has one line for every group that has been finished: the group, the number of systems, and the reason if the enumeration was not needed.
The id of a group, for example 7.1287.10120, consists of the exponent of the order of the parent P = S/K (K the last term of the lower exponent-5 central series), its number in the SmallGroups library, and the digits of the
subspace that defines S; the function `S58_GroupOfId` in `scripts/stage1a58.g` constructs the group.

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

The rules (N1)-(N5) are checked separately (`scripts/check_natural.g`): for every known system the program must accept the set of all essential subgroups.  The tests with Aut(S), after these rules,
are checked with `scripts/check_1b58.g`: every essential subgroup must be left.  The faster functions of `scripts/fast58.g` gave the same result as the older ones on 218 groups;
the checks on known systems are being repeated with them (orders 5^4 and 5^5, number 23224 of order 5^7, and the direct products are finished, without a failure).

The two exceptions are systems on C_5 wr C_5, for which the theory (Proposition 6 of `THEORY.md`) allows that the automorphism does not exist.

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
