# 3-class 3 with |P_2(S)| = 3: the U-level filter in codimension 1

8-9 December 2026.  This directory treats the groups S of order 3^9 and 3-class 3 with |P_2(S)| = 3.  These are
the immediate descendants of order 3^9 (step size 1) of the parents Q of order 3^8 and 3-class 2
(`../c3plan/byorder.out`):

| rank | parents of order 3^8 | groups | treated before |
|---|---|---|---|
| 5 (r5c3) | 4 255 | 100 451 014 | nowhere: r5c3 was outside the computation (`../c3plan/README.md`) |
| 4 (r4c3) | 17 192 | 2 007 055 | Stage 1a units 1-447 of r4c3 (helpers A and B); units 448-670 go through this filter instead (from 9 December) |
| 3 (r3c3) | 4 (6561#2228-2231) | 1 605 | Stage 1a unit 322 of r3c3 |

The production run is r5c3: `parents3_all.txt`, with the 911 parents that have 78 732 descendants each first.  Since
9 December the 7 220 parents of the r4c3 units 448-670 (666 055 groups, helper C's range, not started there) also go
through this filter (`parents3_r4c3_C.txt`, section 3 for the check on rank 4).  The parents of the other r4c3 units
and of r3c3 stay with their Stage 1a units.

The method is that of `../c3gen` (|P_2(S)| = 9, codimension 2): Lemma R3Z, the tier-1 tests on U, and the orbit ladder
with one U per isomorphism class.  Section numbers like "c3gen 2.1" refer to `../c3gen/notes.md`.  Here U < M has
codimension 1 with U + N = M, and Z = P_2(S) = M/U has order 3 and is central in S.  U is given by an m x 1 matrix p
over GF(3) (U = left kernel of p, pi_U(v) = v p).

## 1. What changes from codimension 2

**Lemma R3Z (c3gen 1) holds as stated.**  Its proof only uses that Z = P_2(S) is central and characteristic.

**Candidates (c3gen 1.1).**  Gautam's series runs through D = S' cap Z, which is 1 or Z.
* If D = 1, then S' maps isomorphically onto Q', and every candidate {s : [s, x] in Z_i} is the preimage of
  C_Q(xA_i/A_i) with A_i = Z_i Z/Z.  So all candidates are upper candidates.
* If D = Z, the only lower candidates are C_S(x) for x of order 3 in S.  The candidates {s : [s, x] in Z} are the upper
  candidates C_Q(x)^/U.  The random-U check of `cand3.g` confirms this on the groups.
* For x of order 3 in Q with lift x^, the element x = x^U has order 3 iff pi_U(x^3) = 0 (x^3 lies in M and does not
  depend on the lift).  Let c_x : C_Q(x)^ -> M, c -> [c, x^], with image I_x; then C_S(x) = c_x^{-1}(U cap I_x)/U.
  If pi_U(I_x) = 0, this is the upper candidate C_Q(x)^/U.  Otherwise it has index 3 in it and is given by
  J = U cap I_x, which has codimension 1 in I_x.  J is determined by the reduced echelon form of the vector I_x p,
  the key under which `cand3.g` lists the lower candidates in advance (`f9_cands` in `filt3.h`, `LowerOf` in `cand3.g`).
  If D = 1, then pi_U(I_x) = 0 for all x, which is consistent with the first point.

**Tier 1 (c3gen 2): every "dim Z = 2" becomes 1.**
* |E/Phi(E)| = 3^(r + 1 - rkF).  The rank condition is r + 1 - rkF < 2 log_3 |T|.
* dim Omega_1(Z(E)) = 1 + dO.  A verbal subgroup gives w(E) = Z iff w(Eh) <= M and rank pi_U(w(Eh)) = 1.
* (iii'): the dimensions 1 + dO, 1 + dZ and 1 + dO - a.
* X1i line invariants (c3gen 2.2): 1 - rkF + s - rF, 1 + nJ - rO and 1 + zd0 + nl - rZ.  X1ia, kQn and the rank
  conditions of X2 use r + 1 - rkF < 4.
* A5: log_3 |Q| - lq + 1 = 5 with r + 1 - rkF = 4.  GLT: the Z-coordinate enters the signature only when rkF = 0.

**Two arguments that change.**
* **GC3 (c3gen 2.1).**  When Kbar <> 1, the Frobenius argument gives dim C_W(Tbar) <= dim W - 2.  Here C_W(Tbar)
  contains Z, which has dimension 1, so GC3 needs dim W = 1 + dO <= 2 (for dim Z = 2 it was dim W <= 3).  The bound
  is sharp: Kbar = 2^2 acting monomially on W = GF(3)^3, with Tbar = C_3 permuting the coordinates, has
  C_W(Tbar) = <(1,1,1)> moved by Kbar.  GC3t ((tau - 1)^2 = 0 on W) does not depend on dim Z and is unchanged.
* **X2e = X2d (c3gen 2.4).**  GL(Z) = {1, -1}, and -1 is the only reflection, with (-1)-eigenline Z.  So "no element
  of A_Z is a reflection with eigenline <c>" means that A_Z is trivial, which is X2d.  The X2e block is left out of
  `filt3.h`, and the Aut(S)-reflection-line data are left out of `cand3.g`.

The data, the orbit ladder and the residual follow `../c3gen` exactly:
* p is m x 1;
* level 0 of the ladder is the (3^nN - 1)/2 normalised non-zero vectors of GF(3)^nN, so `lev0.c` is not needed;
* chi(h) is the scalar of h on M/U.

## 2. Files

* `cand3.g` (from `../c3gen/cand9.g`): the candidate data per parent (`cand3<TAG>_6561_<PID>.dat`) and the GAP
  prototype of tier 1.  With NSAMPLE > 0 it checks the prototype on random U against the groups and against
  `../c3gen/r3zlib.g` (CandCheck).
* `filt3.h` (from `../c3gen/filt9.h`), `enum3.c` (from `../c3gen/enum9.c`): tier 1 in C, and the top level of the
  ladder with the count check against GRPS39.  `enum3 data nodes` writes the residual U as lines
  "R <m digits of p> <ord3p>[d] <node> <orbit size mod T> <candidate ids>".
* `ladder3.g` (from `../c3gen/ladder9.g`): the orbit ladder (`nodes3<TAG>_6561_<PID>.txt`).
* `run3.sh PID [TAG [MEM [PORD]]]`: one parent (GAP step, then enum3).
* `run3all.sh LIST [TAG]`: the parents of a list one by one.
* `run3lane.sh LIST [TAG [MEM [K]]]`: the same with the GAP step for K parents in one process.  GAP's start costs
  about 12 s on the loaded machine.  A parent gives the same `.dat` and node files in a batch as alone (checked with
  `cmp` on 802385, 802664 and 802768), because `cand3.g` resets the random sources for each parent.  Several lanes
  can share one list (lock directories `lock3<TAG>_6561_<PID>`).  Log: `run3all<TAG>.log`, one line
  "<PID> <expected> ok <residual U> <seconds>" per parent.
* `setup3.g`, `stage3.g`, `mkunits3s.py`, `run3s.sh` (from the p9 files of `../c3gen`): the family p3, which is
  the residual U as groups.  `mkunits3s.py` appends the finished parents with residual to `units3s_manifest.txt`
  (units of at most 3000 groups; index = offset + line number).  `run3s.sh` runs Stage 1a (`FS39_Run3Unit`) into
  `data/stage1a/p3/u<i>.txt.gz` and `u<i>_codes.txt`.  `scripts/helper_follow.sh p3` then does Stage 1b and Stage 2.
  `stage3.g` checks that the basis of `setup3.g` is the B line of the node file, and for each group that it has
  order 3^9, rank d, 3-class 3 and |P_2(S)| = 3.

## 3. Validation

* 6561#802121 (d = 5, m = 14, nN = 2, |G_M| = 38 263 752, kernel of Aut(Q) -> G_M a 3-group): 1 upper candidate,
  134 classes of x of order 3 (k = 0: 26, 3: 54, 4: 54), 71 lower candidates.  Ladder: 2 nodes, F = 12, mass check
  ok.  enum3: COUNT OK (64 groups), residual 0.  The random-U check (`cand3.g`, TAG t, NSAMPLE 20, SEED 1,
  `cand3t_6561_802121.out`) compares the tier-1 prototype with the groups S = Qs/U and with r3zlib.g.  Result: tier 1
  complete on 20 of 20 samples, R3Z (r3zlib) on 20, 0 mismatches.  ord3p and detok agree with |Aut(S)| (autpgrp) on
  all 20, and 48 kO1F verdicts were checked in S.  The reasons used were GCo 252, VF3 288, kO1F 48 and kPhi 110.
  The check takes 20-40 s per sample.
* 6561#1105201 (one of the 911 parents with 78 732 descendants): 56 upper and 98 lower candidates, 4 nodes, COUNT OK,
  residual 0, GAP step 11.7 s, enum3 0.2 s.
* Ten parents spread over the list (`parents3_val.txt`), all COUNT OK:

| parent | groups | residual U | seconds (one GAP process each) |
|---|---|---|---|
| 802170 | 2 279 | 34 | 90 |
| 802385 | 3 402 | 0 | 17 |
| 1225270 | 78 732 | 0 | 32 |
| 1324995 | 39 609 | 1 | 44 |
| 1325178 | 16 524 | 0 | 36 |
| 802664 | 6 561 | 0 | 20 |
| 802768 | 3 321 | 0 | 20 |
| 803084 | 1 518 | 12 | 44 |
| 804339 | 475 | 1 | 38 |
| 802297 | 82 | 0 | 25 |

  48 of the 152 503 groups (0.03%) are left over.
* Family p3 on the 34 residual U of 802170 (`stage3.g` directly, outside the manifest): all groups have the expected
  invariants.  Stage 1a rejects 21 and 13 survive, about 1.4 s per group on the loaded machine.

* Rank 4 (r4c3): twelve parents from units that helper A has done by Stage 1a (`parents3_r4val.txt`), batched
  six per GAP process, all COUNT OK:

| parent | groups | residual U |
|---|---|---|
| 267318 | 1 | 0 |
| 269195 | 9 | 0 |
| 267145 | 76 | 2 |
| 267103 | 99 | 1 |
| 266957 | 147 | 15 |
| 266518 | 171 | 1 |
| 266477 | 207 | 1 |
| 274783 | 306 | 0 |
| 267107 | 369 | 13 |
| 267270 | 621 | 0 |
| 274948 | 817 | 18 |
| 267026 | 2 448 | 28 |

  79 of the 5 271 groups (1.5%) are left over, against 176 Stage 1a survivors in A's units.  The two lists overlap
  only in part, which is expected: the filter and Stage 1a use different tests.  The two batches took 42 s and 198 s
  of wall time on the loaded machine, about 0.05 s per group.  Stage 1a on helper A takes about 0.44 s per group.
  Counting p3 Stage 1a on the residual too, the filter needs a fifth or less of the CPU time.
* Random-U check on 6561#267026 (d = 4, m = 11, n = 5, |G_M| = 486; 17 upper candidates, 104 classes of x with
  52 distinct lower candidates; TAG t, NSAMPLE 20, SEED 2, `cand3t_6561_267026.out`): tier 1 complete on 20 of 20
  samples, R3Z on 20, 0 mismatches.  ord3p and detok agree with |Aut(S)| on all 20.  973 kO1F verdicts and 529
  quadratic tests were checked in S.  The reasons used were GCo 180, VD2 60, kO1 2, kO1F 973, kQ 529, rank 108 and
  type 6.
* Family p3 on the 28 residual U of 267026 (`stage3.g` directly): all have the expected invariants (rank 4), and
  Stage 1a rejects all 28.

## 4. Production

* Since 8 December 2026, 23:21 UTC: two lanes `run3lane.sh parents3_all.txt x 3g 8` on this machine.  The big
  parents (78 732 descendants each) take 33-44 s each per lane.  All those done by 23:50 UTC (81) have residual 0.
* Since 23:52 UTC: a third lane `run3lane.sh parents3_r4c3_C.txt x 3g 16` for the r4c3 units 448-670.  One parent,
  6561#274983, also has 643 of its 1 512 descendants in unit 447 (helper A).  The filter treats all its descendants.
  `scripts/progress.py` counts a unit of 448-670 as done once all its parents are COUNT OK.
* The residual goes to the family p3 (`mkunits3s.py`, then `run3s.sh` and `helper_follow.sh p3`).  `mkunits3s.py`
  takes only the parents of `parents3_all.txt` and of the lists `parents3_r4c3_*.txt`.  The rank-4 validation
  parents are left out, because Stage 1a has done their descendants.
* 13 December 2026, 19:12 UTC: helper C takes the tails of both lists, in reverse order, with lanes of its own
  (`run3lane.sh`, tag x): `helperC_r5c3_1.txt` (lines 2001-4255 of `parents3_all.txt`, 2255 parents, of which 7
  were already done here) and `helperC_r4c3_1.txt` (lines 4401-7220 of `parents3_r4c3_C.txt`, 2820 parents).  Their
  lock directories were made here, so the lanes here stop where C's chunks begin.  At 19:10 UTC the lanes here had
  done 1708 of the 4255 r5c3 parents (about 67 per hour) and 3984 of the 7220 r4c3 parents (about 123 per hour).
* C reports one record per parent in blocks `FS39-C3 v1` (`T PID expected residual sha16`, where sha16 is the start
  of the sha256 of `res3x_6561_PID.txt`).  `scripts/ingest_c3p3.py` checks every block: its END line, the
  numbering, that each PID is in one of C's chunk lists, that the expected orbit count is the number of
  descendants in the GRPS39 metadata (`parents3_counts.txt`, or the class matrix for r4c3), that residual 0 goes
  with the hash of the empty file, and that a parent done here too gives the same three values.  It records the
  blocks in `data/helpers/c3p3.txt`.  The Stage 1a of a residual needs the data file of `cand3.g`, so every parent
  with residual > 0 is run again here: the script adds it to `helper_rerun.txt` and removes its lock directory,
  and a lane runs that list (`run3lane.sh helper_rerun.txt x 3g 8`).  `ingest_c3p3.py --verify` compares the
  reruns with C's records.  `scripts/progress.py` counts C's records for the parents not done here.
* Controls sent to C, to be run first: 1348851 (13338 descendants, residual 1, sha16 e807055eaac511cd) and 1188391
  (13554 descendants, residual 0).
* 13 December 2026, 20:15 UTC: C's first r4c3 parents, 285046 and 285043, failed at the 3g limit in `cand3.g`
  (Aut(Q)): AutPGrp took its random slow path in BlockOrbitStabilizer, the same for every run since `cand3.g`
  resets the random sources for each parent.  New `autretry.g` (cap and retries as in `scripts/unit1a.g`; the
  first try is the plain call, so other parents give the same files as before: the control 1348851 gave
  byte-identical `.dat`, node and residual files).  285042, 285043, 285045 and 285046 need 7 tries (about 3.3 s);
  285043 and 285046 were rerun here (`helper_rerun_f.txt`, residual 0 each).
* 13 December 2026, 20:30 UTC: the lanes here would have run out of parents within 2 hours, while C's chunks would
  have taken more than a day, so C's chunks were halved.  C keeps the first 1150 parents of its r5c3 list (lines
  3106-4255 of `parents3_all.txt`) and the first 1410 of its r4c3 list (lines 5811-7220 of `parents3_r4c3_C.txt`);
  `helperC_r5c3_1.txt` and `helperC_r4c3_1.txt` were cut to these.  The lock directories of the other halves (lines
  2001-3105 and 4401-5810) were removed, so the lanes here go on into them.  The full lists of 13 December, 19:12
  UTC are kept as `Cfull_r5c3_1.txt` and `Cfull_r4c3_1.txt` (outside the glob `helperC_*.txt` of the ingest).
* 14 December 2026, 04:30 UTC: the four parents 6561#281158 (r4c3), 804320, 803490 and 804447 (r5c3) fail in
  `cand3.g`, line 83 (`Size( GM )`).  The nice monomorphism of the matrix group G_M <= GL(m, 3) (m = 18 for 281158)
  is built from orbits of vectors of M.  At 3g every run failed; at 7g 281158 was killed by the OOM killer with
  5.3 GB resident (04:09 UTC), and 804447 reached the 7g limit.  `heavy/cand3h.g` and `heavy/ladder3h.g` (made by
  copying `cand3.g` and `ladder3.g` with exact, checked replacements) do not form G_M:
  - AUTP = Aut(Q) acts faithfully on the elements of Q (degree 6560).  It is generated by the permutations of
    `AQ.glAutos` and `AQ.agAutos`, and |AUTP| = |Aut(Q)| is checked.
  - phiA: AUTP -> G_M maps generator i to the matrix `GMB[i]`.  This is a homomorphism, since the action on M of a
    lift to Qs does not depend on the lift.
  - The ladder acts with AUTP (pc if it is soluble) through phiA.  The orbits are those of G_M.  Every stabiliser
    contains K = ker phiA, so the 3'-part of a stabiliser in AUTP is that of the stabiliser in Aut(Q), which is
    the 3'-part of |Aut(S)|.
  - The node file gets KER3 = 1 and K3P = 1, because the group acting is Aut(Q) itself, and `enum3.c` is unchanged.
    An |H| of 10^19 or more is written as its 3'-part: `enum3.c` reads at most 19 digits and uses only the
    3'-part.
  - `cand3h.g` also prints the 3'-part of |K| (the K3P of `cand3.g`) for the record.  It is the product over the
    primes r <> 3 of |K cap P_r|, for P_r a Sylow r-subgroup of AUTP; K is normal.
  - Validation with `heavy/run3h.sh PID h 3g heavy/test`, against `run3.sh`:
    - 802141 (soluble Aut(Q), pc branch): 152 orbits in 13 nodes, residual 11, aut3 0, 9 trivial on Z.
    - 802316: 44 orbits in 3 nodes, residual 1, aut3 1, 2 trivial on Z.

    Both give the same values as `run3.sh`.  The composition series of M/N may differ, because MTX is randomised.
    The residual U are orbit representatives, so only their number is compared.
  - The four parents run in production with `heavy/run3h.sh PID x 4g` (started from a wrapper script in the
    scratchpad, `heavy7.sh`), under the usual file names, so `mkunits3s.py` takes their residual.  The run3allx.log line is marked `heavy7.sh`.
  - Results (14 December 2026, all four finished by 04:55 UTC; `enum3x_6561_<PID>.log`). Each has COUNT OK (the orbit count of the enumeration
    equals the count expected from the ladder):

    | parent | nodes | orbits | residual |
    |---|---:|---:|---:|
    | 281158 | 67 | 3888 | 6 |
    | 804320 | 8 | 295 | 16 |
    | 803490 | 13 | 433 | 36 |
    | 804447 | 2 | 69 | 3 |

    With these, the filter has done every parent: the 4255 of r5c3 and the 7220 of the r4c3 units 448-670.
    Helper C's T records cover the parents of its chunks, and the reruns here give the same residual files: for the
    665 reruns finished by 05:00 UTC, the sha256 matches the T record.

## 5. Still to do

* Random-U checks on parents with residual (e.g. 802170, 803084) and on a parent of the r3c3 list (6561#2228-2231),
  to compare with Stage 1a unit 322 of r3c3 when it is done.
* Possibly B's remaining r4c3 units (u123-u223, about 1 700 parents) in the same way, if B is needed elsewhere.
* Rates and the residual distribution over the whole list (section 4).
