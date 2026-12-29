# Order 3^10 (work in progress)

Goal: all saturated fusion systems F on groups S of order 3^10 with O_3(F) = 1 and O^3(F) = F, as in [`../../results`](../../results/README.md) for the smaller orders.
The groups of order 3^10 cannot be listed one after the other (even their number is not known), so the method used for 3^9 is replaced by a reduction to explicit lists of groups S.

* [`REDUCTION.md`](REDUCTION.md): the reduction with complete proofs.  Every F of this kind lives on a group S of one of the lists below.  The last section says which parts have had a second, independent reading.
* This page: the state of the computation, the programs, the tests.

## The lists of groups and their state (29 December 2026)

E\* is the set of the essential subgroups E such that O^{3'}(Aut_F(E)) does not normalise Ω_1(Z(S)).  A member E of E\* is *small* if O^{3'}(Aut_F(E))/Inn(E) = SL_2(3) with only one non-central chief factor in E, otherwise *large*.

| case of Theorem A | groups S | state |
|---|---|---|
| (1) E large and normal in S, \|S/E\| = 3 | 620,924 pairs (S,W) of seven types, 2,627 more from successive extensions (one further set, (3,0,3), is being generated), about 30 groups with E elementary abelian | programs ready and tested; main run not yet started |
| (1) E large and normal in S, \|S/E\| ≥ 9 | 832 groups ([`lists/large_quotient_10.txt`](lists/large_quotient_10.txt)) | Stage 1a finished: 366 left (isomorphic copies not yet removed); Stage 1b to follow |
| (3) all members of E\* small | 88 groups; 26 of them if O^3(F) = F | enumeration finished on 23 of the 26 groups: 345 systems |
| (4) the family T(F_9; b,e,c) | 54 groups | finished: 44 systems on 34 groups ([`../../results/3_10`](../../results/3_10)) |
| (5) | 17 groups | open; 3^{1+2}_+ wr 3 in progress |
| (6) E large, no large member of E\* normal in S | 1,182 groups ([`lists/case6_10.txt`](lists/case6_10.txt)) | Stage 1 running |

New systems will be added to `results/3_10` when the enumeration on the groups of a list is finished and checked.

## The programs

| folder | contents |
|---|---|
| [`scripts/`](scripts) | the pairs (S,W) of the main list and the filter (REDUCTION.md, Sections 7 and 8), case (6) (Section 10), Stage 1a and 1b for groups given by codes |
| [`generators/`](generators) | successive extensions: the sets of 7.6 and 7.7 and the groups with \|S/E\| ≥ 9 of Section 9 |
| [`lists/`](lists) | the groups found by these generators, one code in each line (for `large_quotient_*.txt`: name;...;code of S; for the other files: code of G, E = O_3(G), S a Sylow 3-subgroup of G) |
| [`validation/`](validation) | tests on the known systems, small computations quoted in the proofs |

All programs need GAP 4.12 or later and the packages `SmallGrp`, `sglppow` (order 3^8), `AutPGrp`, `irredsol`, `primgrp`, `anupq`, `io`.  The main list, started in `scripts/`:

```bash
gap -q -b -o 3g -l ";../../../gap" -c 'GENDIR := ".";; NN := 9;; OUT := "/tmp/counts.txt";; TYPES := [ "M", "A", "B", "C", "D", "NM", "ME" ];;' count_items.g < /dev/null
```

```bash
python3 make_chunks.py 9 /tmp/counts.txt 150 /tmp/run9
```

```bash
sh queue.sh /tmp/run9 4
```

NN is the exponent (|S| = 3^NN); every chunk writes lines `D;...` (summary of a part of the list) and `P;...` (one line for every pair that is not rejected by the first filter); the format is explained at the top of [`scripts/run_items.g`](scripts/run_items.g).
The groups S that are left go to `stage1.g` and then to the enumeration (Stage 2) with the programs for order 3^9.

## Tests

| test | result |
|---|---|
| Theorem A on all known systems with O_3(F) = 1, O^3(F) = F of orders 3^5, ..., 3^9 and the 44 systems of order 3^10 | true for all 1,257 |
| Theorem 3: all systems of these orders for which the members of E\* are small | 445 systems, all on groups of the lists; the 38 groups are exactly those left by Theorem 4 |
| Lemma V and both filters on all pairs (S,W) that belong to known systems (`validation/known_pairs.g`) | 3^5: 30 pairs, 3^6: 43, 3^7: 27, 3^8: 238; no pair wrongly rejected; 3^9: not yet run |
| Rule (T1'') on the small essential subgroups that are not normal in S (`validation/known_small.g`) | 1,143 subgroups (3^5, ..., 3^9), no exception |
| Main list for 3^8: 1,063 pairs and the sets of the extension method | all known groups of case (1), \|S/E\| = 3, survive |
| Main list for 3^9: 15,350 pairs and the sets | running; types M, A and B finished, no failure |
| Groups with \|S/E\| ≥ 9 for 3^6, ..., 3^9 (2, 12, 43, 163 groups) | contain the Sylow 3-subgroups of all known systems of this kind |
| The extension method against the library of small groups and against the direct construction | no difference |
