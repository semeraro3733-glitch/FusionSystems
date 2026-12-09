# Positive control for the tier-1 filter of the 3-class 3 families with |P_2(S)| = 9: Syl_3(Alt(21))

S = Syl_3(Alt(21)) = (C3 wr C3)^2 x C3 (order 3^9, rank 5, 3-class 3, |P_2(S)| = 9) has a saturated fusion system
with essential subgroups (that of Alt(21)), so no filter of `validation/c3gen` may drop it.  Its quotient S/P_3(S)
is SmallGroup(2187, 9107) (found with `id.g`, `id2.g`: invariants and isomorphism test against the parents in
`ids.txt` and 2187#9093, #9131; confirmed in the run below, which builds an isomorphism Q -> S/P_3(S)), one of the 15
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

      gap -q -b -o 3g -l ";$(pwd)/../gap" scripts/unit1a.g \
          -c 'PORD := 2187; PID := 9107; TAG := "alt21"; OUTDIR := "validation/c3gen/alt21";' \
          validation/c3gen/alt21/alt21_cand9.g

The full pipeline on S itself (Stage 1a, 1b, 2: the fusion systems) is the group `known.4` (`validation/known4_a6`).
