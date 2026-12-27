# The characteristic-subgroup test in the prefilter of Stage 1b (8 December 2026)

From 8 December 2026, 20:35 UTC, `FS39_PreFilter1b` (`scripts/stage1b.g`) ends, for groups of p-class > 2, with
the characteristic-subgroup test of the package (`FS_CharacteristicSubgroupTest`).  It runs on the candidates of
Stage 1a that the filters `pattern32.g` and `e34.g` leave.  The reason, and the soundness argument (the argument of
(R3')), are in `../notes.md`, section "State of the reduction".  `FS39_PREFILTER_CHAR := false` switches the test off.

## Files

* `pretest.g`: the prefilter on a sample of survivors of Stage 1a of q425.
  * Inputs: `sample_u109.txt` (40 groups of u109) and `sample_u107_u108_u110.txt` (40 of u107, u108, u110), as lines
    of the code files.
  * Outputs: `pretest_u109.out` and `pretest_u107_u108_u110.out`.
  * Result: all 80 are rejected, in 5.7 s on average (3.4-7.1 s, FS38_Cheap included).
  * Before the change, Stage 1b took about 10.6 s for such a group and rejected none of them.  Stage 2 then rejected
    each one in its setup (about 2 s) by this same test, on the proto-essential subgroups.
  * The reason line is the same for all 80: `e34.g` removes the elementary abelian candidate of order 3^6 (65 of
    them also lose their candidates of order 3^7 to `pattern32.g`), and the test succeeds on the two candidates left.
* `posctl.g` and `posctl2.g`: positive control, the groups with known systems (`data/systems`).
  * `posctl.g` takes the groups whose family file is stored here.
  * `posctl2.g` takes the five groups of r3c4 and r4c4 from their codes (`posctl2_in.txt`).
  * Outputs: `posctl.out`, `posctl2.out`.
  * Result: all 17 groups of p-class > 2 are kept.  The three of p-class 2 (`known.3`, `known.5`, `known.6`) do not
    go through the test.
* `timing.g`: the steps of the prefilter one by one, on 16 of the sample.  Output: `timing.out`.
  * FS38_Cheap: 2.8-3.9 s.
  * Aut(S): 0.4-0.6 s.
  * `pattern32.g` and `e34.g`: 0.02-0.17 s.
  * The test on the two candidates left: 0.7-1.6 s.
  * The test on all candidates of Stage 1a fails for every one of the 16, so the filters must run first.

Run each with:

    gap -q -b -o 3g -l ";<repo>/gap" scripts/stage1b2_batch.g -c '<variables>' validation/r4c3_425/prefilter_char/<file>.g

The variables are `INFILE` and `OUTFILE` for `pretest.g` and `timing.g`, `INFILE` alone for `posctl2.g`, and none
for `posctl.g`.

## The combined runner `../unit425b.g` (Stage 1a and the prefilter in one process)

The runner ran on the first 60 lines of unit u109 and the first 20 lines of unit u107.  Outputs:
`unit425b_u109_first60.out`, `unit425b_u107_first20.out` (the Stage 1a lines) and `unit425b_u107_first20_pre1b.out`
(the lines of Stage 1b for its rejections).

* The Stage 1a lines, without the time, are those of the finished units (`data/stage1a/q425/u109.txt.gz`,
  `u107.txt.gz`): 80 of 80.  So are the 21 code lines (`u107_codes.txt`); the 21st group was still in the
  prefilter when the test stopped.
* The 60 groups of u109 are all rejected in Stage 1a.  The 20 of u107 all survive it, and the prefilter rejects
  all 20:
  * 17 by `pattern32.g` (one class of order 3^7), `e34.g` and the test on the two candidates left;
  * 1 by the same with three candidates left;
  * 1 by the same after `pattern32.g` removed two classes of order 3^7;
  * 1 by `pattern32.g` and then (R3), a characteristic subgroup of order 3^6 in all remaining candidates.
* `run425.sh` uses the runner from 8 December, 20:47 UTC.  Unit u106 resumed with it at its group 2668.

## A faster form of the test (8 December 2026, 21:44 UTC)

The profile of FS38_Cheap on 12 survivors of u106 (`prof1a.g`, 3.4 s per group) puts 2.1 s into the automorphism
groups of the candidates (3 per group), and the package test then computes Aut(E) of the two candidates left again,
inside `FS_IsCharacteristicIn`, and enumerates the Aut(S)-invariant subgroups of a large subgroup C
(`SubgroupsSolvableGroup`): 1.3-2.7 s.  `FS39_CharacteristicSubgroupTestCands` (`scripts/stage1b.g`) replaces it:

* The subgroups W that are characteristic in S and in every candidate E are those invariant under generators of
  Aut(S) and of each Aut(E).  They are normal in S, so their product is one of them.  The largest one is reached
  from X = the intersection of the candidates by X := X meet X^a over all these generators until X is stable.  The
  test succeeds iff it is not trivial, which is exactly when the package test finds a W.  So the outcome is the same.
* The generators of Aut(E) come from the record of `AutomorphismGroupPGroup` that Stage 1a stored in the candidate
  record (field `aut`; `glAutos` and `agAutos` generate Aut(E)).  They are computed only for candidates without it
  (the elementary abelian ones).
* `FS39_PREFILTER_CHAR_AUTREC := false` goes back to the package function.

Checks, both tests on the same candidates (those left by `pattern32.g` and `e34.g`), with the function text taken
verbatim from the new `scripts/stage1b.g` (`autrec_fn.g`):

* `autrec.g` on 24 survivors of u106 (`autrec_in.txt`, output `autrec.out`): both true for all 24; 23 ms on average
  (17-45 ms) instead of 1.9 s (1.3-2.7 s).
* The same script on 32 groups of q453 and q469 that survived Stage 1b (`negctl_in.txt`, output `negctl.out`): both
  false for all 32, including the 16 of q469 with an elementary abelian candidate (no field `aut`).
* `posctl3.g` on the 17 groups of p-class > 2 with known systems (output `posctl3.out`): both false for all 17.
* An earlier version (`autrec_v1`: the package test with Aut(E) from the records but still with
  `SubgroupsSolvableGroup`) took 0.9-1.7 s.

The prefilter now costs about 0.5 s per survivor of q425 after FS38_Cheap (Aut(S) about 0.45 s, the filters, the
test), instead of about 2.5 s: about 4 s per survivor in all instead of 5.3 s.  Units of `run425.sh` started after
21:44 UTC use it (u106 finishes with the old one).

`canon.g` (with `canon_in.txt`, `canon.out`, `canon_dbg.g`) tried a test without automorphism groups: subgroups
built from S and from E by canonical operations (centres, Frattini and derived subgroups, Omega and agemo,
p-central series, centralizers, intersections, products).  It fails on all 12 groups tried.  The subgroups W found
by the package test have order 9 or 3 and lie in Z(S) = P_2(S) (order 27); |Aut(S)| = 2 * 3^18 on the group
examined, so these W are characteristic without being canonical.
