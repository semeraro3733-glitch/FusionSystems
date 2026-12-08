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
