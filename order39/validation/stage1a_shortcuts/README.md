# Two shortcuts in Stage 1a with the same outcome (24 November 2026)

Script: `scripts/stage1a_shortcuts.g`, which sets the switch `FS38_CENTRIC_BY_FAITHFUL` and the hook
`FS38_ExtraOrderTest` of `FS38_Cheap` in `../order38/scripts/reduce.g`. Both default to the old
behaviour when the file is not read.

## Why

Helper C's r4c4 units u4477-u4489 cost 1.2-2.7 s per group, and the radical-chain test saved only
about 10% there. The timer profile of `FS38_Cheap` (`profile.g`, `profile.txt`) on samples of
u4479-u4481 and of r3c4 u737 (helper A's range) gives 1.6-2.1 s per group. The chain step (the
characteristic subgroups, the stability kernel and the radical-chain test) takes about 600-900 ms
of that, the Frattini step 190-470 ms, and Aut(E) 260-450 ms.

The fine timers (`fine.g`, `fine.txt`) split these steps further.

* **The Frattini step.** It is mostly the centralizer `C_S(E)` (190-400 ms per group). The test
  `C_S(E) <= E` rejected no candidate in the samples (`n_phi = n_centric`).
* **The chain step.** `FS38_CharList` takes 215-275 ms per group, the stability kernel
  300-400 ms, and the radical-chain test 60-75 ms. Of the candidates that reach the chain step,
  58-62% have type `3^2` (|N_S(E):E| = 9).

## The shortcuts

1. **Centralizer test only for elementary abelian E.** For E not elementary abelian, the faithful
   test (N_S(E)/E acts faithfully on E/Phi(E)) implies C_S(E) <= E. The reason: C_S(E) lies in
   N_S(E), and an element of C_S(E) outside E would act trivially on E, hence on E/Phi(E). Both
   tests come before any test that depends on centricity, so the kept candidates are the same.
   `fine2.txt` confirms on the samples that no candidate fails the centralizer test and passes the
   faithful test.

2. **The order of Aut(E) through characteristic series**, before the stability kernel and
   Aut(E). FS38_Cheap rejects a candidate of non-cyclic type unless `FS38_RequiredDivisor( type )`
   divides |Aut(E)|. For type `3^2` that divisor is 5.
   * The lemma (proof in the header of the script): if a prime r <> 3 divides |Aut(E)|, then every
     characteristic series of E has a factor F with d(F) >= ord_r(3).
   * So a chain through the covering pairs of `FS38_CharList( E )` whose factors all need fewer
     generators proves that r does not divide |Aut(E)|.
   * On the samples (`fine2.g`, `fine2.txt`) this test caught:
     * r4c4 parent 28972: 229 of the 293 candidates of type 3^2 that reach the chain step;
     * r4c4 parent 28975: 255 of 277;
     * r3c4 parent 14407: 420 of 420;
     * r4c4 parent 4: 42 of 43.
   * It cost 2-3 ms per group.
   * Every candidate it caught was rejected later by the old code anyway: by the stability kernel,
     or (1 + 1 + 80 + 4 of them) by the order test after Aut(E). None was kept. (`fine2.g` stops
     with an error if the order test passes after this test rejected.)

## A/B test

`ab_test.g` (as in `../radical_chains/`) ran Stage 1a, that is `FS38_Cheap` with the (R3a)
wrapper as in the units, with the shortcuts off and on. The two runs were concurrent. The samples:

* the first descendants of r4c4 parents 28972, 28975, 28977 (C's range), 1 and 7 (B's range),
  13309 and 27706;
* the first descendants of r3c4 parents 14407 and 14392 (A's range) and 57;
* the known groups (`data/groups/known.txt`);
* the r4c5 groups with systems;
* samples of the survivors of r3c5, r5c4, r4c4 and r3c4;
* samples of r4c5 and q9302.

Results: see below.
