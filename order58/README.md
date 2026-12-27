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
`HELPERS.md` has the commands.

## State on 27 December, 15:45 UTC

| stage | class at least 4 | class 3 | the 41 further groups |
|---|---|---|---|
| lists | 109 805, complete | 105 577 + parent 34289 | 41 |
| test with the automorphism | finished: 7 041 left | 74 903 done: 270 left; the others are running | not used |
| general tests | running: 163 of the first 1 463 and 143 of the first 879 survive | not started | finished: 14 left |
| tests with Aut(S) | 14 groups as a test: 7 survive | | running: the first 11 survive |
| enumeration of the systems | | | |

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

The two exceptions are systems on C_5 wr C_5, for which the theory (Proposition 6 of `THEORY.md`) allows that the automorphism does not exist.

## Log

* 27 December 2026: directory created; first the two new families in `../families`.
* 27 December 2026, 13:55 UTC: theory, lists and tests published; the first test has treated about 14000 of the 102268 entries of mode C from
  the parents of order 5^7.
* 27 December 2026, 15:20 UTC: the lists are complete except for one parent; the test with the automorphism is finished for class at least 4 (7 041 of
  109 805 pairs are left); all checks on known systems are finished without a failure.
* 27 December 2026, 15:45 UTC: `THEORY.md` read again line by line against the programs: no gap; the exceptional groups of Section 7, the numbers of pairs
  and the choice of the eigenvectors are described more precisely.  The tests with Aut(S) work with the runner `scripts/run_list58.py`.
