# FusionSystems 1.2.11: orbits of automizer assignments in linear time (9 December 2026)

## What changed

`FS_FusionSystemsForBorel` (package file `lib/allfusion.gi`) takes, for each set D of B-classes, the assignments of
automizer candidates to the classes in D up to the stabilizer of D in N_{Aut(S)}(Aut_F(S)).  The orbits are found
by a union-find over the Cartesian product of the candidate lists.  Up to 1.2.10:

* each image tuple was located by `Position` in the list of all tuples, a linear search;
* the Cartesian product was formed again for each orbit representative;
* so the reduction was only made when the number `prod` of assignments was at most `FS_Options.tupleBound` = 200 000;
  above that, every assignment was tested.

In 1.2.11:

* the position of a tuple in the (lexicographically ordered) product is computed from its entries (mixed radix);
* the representatives are taken from the list formed once;
* the action of a generator on the candidates of a B-class is cached per Borel subgroup (it does not depend on D);
* the default `tupleBound` is 10^7.

The orbits, and so the representatives tested, are the same.  Only the time changes.

## Why

Syl_3(Alt(21)) (`known.4`) stopped in the first campaign (17 November 2026) at its Borel subgroup 3 (|Out_F(S)| = 2):
"essentials of orders [ 6561, 6561, 6561 ]: 531441 automizer assignments (of 531441)", above the old bound, after
more than six hours.  In this campaign the same Borel subgroup has 729, 729 and 1 candidates for its three classes
of order 3^8 (`known4_borel3_diag.txt`, from the instrumented copy `known4_borel_diag.g`):

* D = {1, 2, 3} and D = {1, 2}: 531 441 assignments each, 10 orbits each (21 generators of the stabilizer),
  226 s and 222 s;
* D = {1, 3}: 729 assignments, 1 orbit, 108 s, almost all of it the action of the generators on the 729 candidates
  of class 1 (computed again for each D before the cache);
* each of the 21 representatives tested so far takes about 10 ms and is rejected at once: the system is not
  3-perfect.

## Checks

* `uf_unit.g` (`uf_unit.out`): the union-find of 1.2.10 and of 1.2.11 on 300 random instances (1 to 4 positions,
  lists of length 1 to 7, 1 to 3 generators with random position permutations and random maps): the same
  representatives in all 300; 280 have a proper reduction.
* `check.g`: Stage 2 of eight groups with systems (r2c8.3, r3c4.124374, r3c4.116444, known.3, r4c5.23638,
  r4c5.23620, r4c4.6981759, r4c4.6984357) with the installed package 1.2.11 (union-find and cache) and tupleBound
  10^7, output in `out/`.  (A first run, with a copy of the new union-find without the cache, stopped after r2c8.3:
  the family r3c4 has no local list, and `check.g` now takes such groups from `data/systems/<label>.g`.)  The
  descriptions are compared with `logs/stage2_<label>_result.log` by `cmp.py`; the results are below.

## Results (9 December 2026, 06:18 UTC)

`python3 validation/tuples_1.2.11/cmp.py validation/tuples_1.2.11/out/results.txt`: all eight groups give the same
number of systems and the same descriptions as the official Stage 2 results.

| group | systems (1.2.11) | systems (official) | descriptions | Stage 2 time, ms (1.2.11 vs official) |
|---|---|---|---|---|
| r2c8.3 | 7 | 7 | same | 24 299 vs 24 710 |
| r3c4.124374 | 1 | 1 | same | 22 648 vs 28 110 |
| r3c4.116444 | 3 | 3 | same | 31 283 vs 37 009 |
| known.3 | 2 | 2 | same | 262 734 vs 130 914 |
| r4c5.23638 | 4 | 4 | same | 141 355 vs 161 183 |
| r4c5.23620 | 10 | 10 | same | 192 946 vs 201 095 |
| r4c4.6981759 | 15 | 15 | same | 321 130 vs 361 926 |
| r4c4.6984357 | 52 | 52 | same | 500 896 vs 545 281 |

The times (GAP `Runtime`, CPU ms) were taken on the shared campaign machine (load about 20 on 4 cores), so they
compare only roughly.  In these eight groups every logged set D has a single automizer assignment ("1 automizer
assignments (of 1)" throughout `out/*.run`), far below the old bound of 200 000, so 1.2.11 is not expected to be
faster here.  The longer time of known.3 is in the setup before the Borel loop (152 490 ms against 46 351 ms in
`logs/stage2_known.3.log`; the current Stage 2 has an extra step there, the restriction of the candidates of this
p-class 2 group by Lemmas 1, 4, 9 of `pclass2/notes.md`, which the official run of 17 November did not have), not
in the Borel loop that 1.2.11 changes (Borel 1/84: 24 839 ms against 21 083 ms).  The run logs are `out/check.run` and `out/check_from7.run`
(restart from the seventh group); `out/results.txt` holds one line per group ("label;systems;ms;descriptions").
