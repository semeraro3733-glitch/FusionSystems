# Positive control for the tier-1 filter of the 3-class 3 families with |P_2(S)| = 9: Syl_3(Alt(21))

S = Syl_3(Alt(21)) = (C3 wr C3)^2 x C3 (order 3^9, rank 5, 3-class 3, |P_2(S)| = 9) has a saturated fusion system
with essential subgroups (that of Alt(21)), so no filter of `validation/c3gen` may drop it.  Its quotient S/P_2(S)
(P_2(S) = `PCentralSeries(S, 3)[3]` in GAP, of order 9; this file said S/P_3(S) until 13 December, 21:40 UTC, counting
the terms of GAP's list from 1) is SmallGroup(2187, 9107) (found with `id.g`, `id2.g`: invariants and isomorphism test against the parents in
`ids.txt` and 2187#9093, #9131; confirmed in the run below, which builds an isomorphism Q -> S/P_2(S)), one of the 15
r5c3 parents of `parents9_r5c3.txt`.  So S is one of the descendants S = Qs/U of order 3^9 of Q = 2187#9107 that the tier-1 filter
(`cand9.g`, `filt9.h`, `enum9.c`) and its reference implementation `r3zlib.g` look at.

## Runs (9 December 2026)

* `alt21_r3z.g` (reference implementation of the R3Z filter on the actual group, `r3zlib.g`): U of S constructed from
  a homomorphism of the 3-covering group Qs of Q onto S (kernel of order 3^15 inside the multiplicator M, U + N = M);
  verdict `FAIL` (`alt21_r3z.log`, `r3zfiltalt21_2187_9107.out`): R3Z does not hold, S is kept.
* `alt21_cand9.g` = `cand9.g` of 9 December with the random sample U replaced by the U of S (`UALTB`, rank 15,
  supplements the nucleus N): the candidate data of 2187#9107 (24 upper and 18 972 lower candidates, about 46 min
  of CPU) and the tier-1 verdict of S, checked against the group-theoretic values (`cand9alt21_2187_9107.out`,
  `.smp`): `T1=false;R3Z=false`, with `ord3p=64` (|Aut(S)|_{3'} = 64, detok false) and "samples 1: tier 1 complete
  0, R3Z 0, mismatches 0".  So tier 1 leaves S to the full pipeline (Stage 1a), as it must.  The candidate data file
  (`cand9alt21_2187_9107.dat`, 50.9 MB, md5 b6dba89286b37f2937e87a6c81b00199) is not kept; it is the same
  computation as `cand9.g` on 2187#9107 and can be rerun:

      gap -q -b -o 3g -l ";$(pwd)/../../gap" scripts/unit1a.g \
          -c 'PORD := 2187; PID := 9107; TAG := "alt21"; OUTDIR := "validation/c3gen/alt21";' \
          validation/c3gen/alt21/alt21_cand9.g

The full pipeline on S itself (Stage 1a, 1b, 2: the fusion systems) is the group `known.4` (`validation/known4_a6`).

## The production run of 2187#9107 (13 December 2026)

* `run9all.sh` (c3gen, part 8 of r5c3) finished 2187#9107 at 21:14 UTC: cand9 (24 upper and 18 972 lower
  candidates, 1842 s of CPU), ladder9 (318 nodes), enum9 COUNT OK with 1 273 495 orbits (the expected number), and
  a residual of 2067 U, 5589 s in all (`run9allx.log`).  The candidate data file `cand9x_2187_9107.dat` has the md5
  b6dba89286b37f2937e87a6c81b00199 of the file above, so the production run and this check computed the same data.
* `find_known4.g` (output `../../r5c3_psu8/find_known4_9107.out`): line 452 of `res9x_2187_9107.txt` has the
  invariants of known.4, and its direct factors are C_3, SmallGroup(81,7) = C3 wr C3 twice, so it is isomorphic to
  known.4 = (C3 wr C3)^2 x C3.  (The first run stopped after line 452 at a factor of order 6561, which has no IdGroup;
  `find_known4.g` now gives such a factor the id [ size, 0 ] and goes on.)
  The rerun scanned all 2067 lines (finished 21:43 UTC): "# lines isomorphic to known.4: [ 452 ]".  So exactly one
  of the groups left over for 2187#9107 is isomorphic to known.4, as the positive control requires.  The other groups
  with the invariants of known.4 (lines up to 491) split as C_3 x (an indecomposable group of order 6561) or as
  C_3 x 81#i x 81#j with {i, j} <> {7, 7}.
* p9 unit 184 is 2187#9107 (lines 1..2067, offset 118473), so known.4 is p9.118925.  It goes through Stage 1a like
  the other groups.  Its Stage 2 result is the one of known.4 (72 systems, computed with the E3 automizer hook of
  `validation/known4_a6`): `logs/stage2_p9.118925_result.log` is `logs/stage2_known.4_result.log` with the label
  changed, so the runners skip the group (about 11 hours of Stage 2).
