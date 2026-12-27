# Saturated fusion systems on groups of order 5^8

Started on 27 December 2026.  The aim is the classification of the saturated fusion systems F with O_5(F) = 1 and
O^5(F) = F on the groups of order 5^8 = 390625, by the methods of `../order57` (order 5^7) and `../order39` (order 3^9).

The groups of order 5^8 are not in the SmallGroups library and have to be generated.  A first estimate (27 December):
about 8.5 * 10^7 groups have 5-class 2; they are covered by the classification of van Beek for groups of nilpotency class
two (arXiv:2409.18870).  For the others a saturated system with O_5(F) = 1 needs an automorphism of S of order prime to 5
(Diaz, Glesser, Mazza and Park), so that only the groups with such an automorphism have to be generated.

The theory is written up in `THEORY.md` (draft).  The groups that have to be tested:

* class at least 4, with an automorphism of order 2 of the kind described there (mode C): about 109800 groups;
* class exactly 3, with an automorphism of order 4 (mode A): about 73700 groups;
* 41 further groups (`scripts/extra58.g`), for which the automorphism need not exist.

`data/lists/` contains the lists; the last parents of order 5^6 and 5^7 are still running.  Three stages follow: the test with the
automorphism (`scripts/altest58.g`), the general tests (`scripts/tests58.g`), the tests with Aut(S), and then the enumeration of Parker and Semeraro.
`HELPERS.md` has the commands.

## Validation

All systems known from the orders 5^3 to 5^7 and from `../families` are used as a check (`scripts/check_known58.g`): every essential subgroup of
maximal order must be found by the test with the automorphism, and every essential subgroup by the general tests.  State on 27 December, 13:55 UTC:

| test | systems checked | failures | exceptions (B') predicted by the theory |
|---|---|---|---|
| with the automorphism | 235 (orders 5^3 to 5^6, S_1, S_w, 5^7 no. 23224) | 0 | 2 (both on C_5 wr C_5) |
| general tests | 190 (orders 5^4 to 5^6) | 0 | |

## Log

* 27 December 2026: directory created; first the two new families in `../families`.
* 27 December 2026, 13:55 UTC: theory, lists and tests published; the first test has treated about 14000 of the 102268 entries of mode C from
  the parents of order 5^7.
