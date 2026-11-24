# A further radical test in Stage 1a before Aut(E) (23 November 2026)

Script: `scripts/radical_chains.g` (the hook `FS38_ExtraRadicalTest` of `FS38_Cheap` in
`../order38/scripts/reduce.g`; read by `scripts/stage1a.g`).

## Why

The two large families r4c4 and r3c4 are computed by Stage 1a at about 1-2.5 s per group.
A full timer profile of `FS38_Cheap` on samples of r4c4 (`full_profile.g`, `full_profile.txt`)
shows that at the start of helper B's range (unit u1) the automorphism groups of the candidates
(autpgrp) take 57% of the time, and almost all candidates that reach Aut(E) are then rejected by
the radical test (Aut_S(E) meets O_3(Aut(E)) in more than Inn(E)): 60 of 75 in 15 groups
(`autcands.txt`).

## The test

For a candidate E (not elementary abelian) that passes the existing chain test, before Aut(E):
the characteristic subgroups of `FS38_CharList( E )`, together with Omega_1(X), Agemo_1(X) and the
preimage of Z(E/X) for each X of that list, closed once under intersections and products; for each
maximal chain 1 < E_1 < ... < E < of this poset, the elements of N_S(E) acting trivially on all
factors.  If some n in N_S(E) \ E does, the candidate is rejected.  If not, Omega_1(E) is added
(with its intersections and products with the subgroups before the closure) and the chains are
searched again.

Soundness: the automorphisms of a p-group acting trivially on all factors of a series of
characteristic subgroups form a normal p-subgroup of Aut(E), so c_n lies in O_3(Aut(E)) and is
not inner (E is centric).

Same outcome: such a candidate also fails the radical test of `FS38_Cheap` (N_S(E)/E acts
faithfully on E/Phi(E), tested before, so the image of c_n in GL(E/Phi(E)) is non-trivial and lies
in O_3 of the image of Aut(E)).  So the kept candidates, and the line of every group, are the
same with and without the test; only fewer automorphism groups are computed.

## Files

* `analysis_funcs.g`: the functions of the analysis (collecting the candidates that reach Aut(E),
  their outcome, the lattice and chain versions of the test).
* `autcands.txt`: the lattice version with a larger list on r4c4 u1, u100, u2345.
* `whichextra.g`, `whichextra.txt`: which single kind of extra subgroup catches the radical
  rejections (Omega, Agemo, Z(E/K) matter; centralisers, [X,E], centres do not).
* `chains.txt`: maximal chains instead of the lattice of all covering pairs.
* `variants.g`, `variants.txt`: variants V1 (no closure), V2 (closed once), V3 (with Omega_1(E))
  and the staged V2 -> V3 that `scripts/radical_chains.g` uses, on r4c4 u1, u2345 and r3c4 u734,
  u20: caught 35 of 50, 89 of 114, 30 of 30, 67 of 83 candidates that reach Aut(E), never a kept
  one.
* `ab_test.g`, `compare_ab.py`, `ab_false.txt`, `ab_true.txt`: the A/B test of Stage 1a itself
  (`FS38_Cheap` with the (R3a) wrapper, as in the units) with the test switched off and on, on the
  first groups of five parents of r4c4 and r3c4: the lines are compared without the time field.

## A/B results (23 November 2026, 20:15-21:30 UTC; `ab_summary.txt`)

Main session under load (8-10 processes on 4 cores), so the times of runs made at different
moments vary by up to about 10%; the "concurrent" runs (`abc_*.txt`) had the "off" and "on"
processes started together.

* With the test restricted to |E| > 3^6 and |N_S(E):E| = 3 (`ab_true.txt`, 480 groups): r4c4
  u1 region -30%, u2345 region -11%, r3c4 u20 region (parent 57) -20%; r4c4 u100 region and r3c4
  u734 region +7% and +6%, which the concurrent runs show to be load noise (0% and -2%; parent 57
  -12% there).  All 480 groups: -12%.  0 lines different.  The test was called 1028 times and
  rejected 806 candidates (667 in the first stage, 139 after adding Omega_1(E)).
* The first, unrestricted version (`ab_true_v1.txt`, 200 groups): also 0 lines different, but
  +4% at u2345: it bypassed the cache of |Aut(E)| for |E| <= 3^6 (`byshape.txt`).
* Rank 6 (q9302, r6c3; `ab6_*.txt`, 60 groups): no effect (+1%, noise), 0 lines different.

In all, 880 groups with identical lines.  Deployed in `scripts/stage1a.g` on 23 November 2026,
about 21:00 UTC; the helpers were told to take the files for their next units.

## At the helpers (23 November 2026, 21:20 UTC)

* Helper B took the files at 21:17 UTC (units started afterwards use the new code) and checked
  independently against its stored lines: r5c4 u1, indices 1-42: 0 of 42 lines differ, CPU 184.6 s
  -> 125.3 s (-32%); r4c4 u2, indices 3001-3040: 0 of 40 lines differ, 92.1 s -> 65.2 s (-29%).
* Helper C took the files at 21:24 UTC (its checkout has `scripts/r3a_rule.g`), after its own A/B
  test on 297 groups of its range (u4499, u4517, u4519, u4525, u4526): 0 lines differ; the test was
  called 441 times and rejected 239 candidates; CPU per group 1.07 s -> 0.97 s (-10%; per unit +1%
  to -18%).  Its first unit with the new code is u4489.
* Helper A stays on its current code (outcome identical; the gain near r3c4 u734 is negligible,
  and its workers run from a clone that must stay unchanged).
* Note: the new `scripts/stage1a.g` also reads `scripts/r3a_rule.g` (the (R3a) rule with the
  characteristic check), so a checkout taking the new stage1a.g needs that file too (pointed out by
  helper A; helper C was told).
* Helper B's first r4c4 units (report of 24 November, 05:22 UTC): u1-u8 on the old code 2040 ms per
  group (mean), u9-u24 on the new code 1271 ms (-38% on the means; the neighbouring units u5-u8 against
  u9-u12: 1853 against 1513 ms, -18%; the units differ in cost, the clean comparison is the A/B test).
* Helper C (report of 24 November, 05:21 UTC): its first unit with the new code, u4489, started at
  21:28 UTC on 23 November; u4477-u4489 (13 units, 39000 lines) finished normally with 0 error lines,
  and their Stage 1b and Stage 2 went as usual (0 systems).  The unit means rise as the unit numbers
  fall whatever the code (new code, u4477-u4489: 1.89 s per group; old code, u4490-u4502: 1.39 s), so
  C timed the same groups both ways: 297 groups of u4499-u4526, 1.07 -> 0.97 s (-10%); 120 groups of
  u4479 and u4480 recomputed with `FS39_USE_RADICAL_CHAINS := false`, 2.54 -> 2.25 s (-11%), 0 lines
  differ.  So about -10% in C's range.
