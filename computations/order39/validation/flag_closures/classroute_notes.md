# The lift through the class of t under R (`scripts/flaglift_class.g`, 25 December 2026)

**Why.** p3.21840 stalled in its Stage 2 setup.  Helper B found the call: `RightTransversal( R, C )` in the coset route
of `FS39_FlagLift` (`scripts/flag_closures.g`), with R = O_3(Out(P)) of order 3^21 and C = C_R(Dt) of order 3^11
(177147 elements, above `FS39_FLAG_CONJ_MAXC`, so the lift by elements was not taken).  It had not returned after 39 min.

**The route.**  A coset C r passes iff n = t_j^(r^-1) lies in N.  Such n run through the class of t_j under R, which
is the class of t under R moved by a_j (R is normal), and they lie in N.  Conjugation by C (C <= R) keeps that set, and
the C_R(t_j)-orbits of the cosets that pass correspond to the C-classes of these n.  For a representative n = t_j^u
(u in R) the complement is ( Dt <n> )^(u^-1) moved by a_j^-1, as in the lift by elements.  So this is the lift by
elements enumerated from the class side: |R : C_R(t)| elements instead of |C|.  The argument was checked here against
the text of the lift by elements (the passing C-orbits on n0 C are the same: psi(n) = psi(t_j) as R = ker psi).

**The file.**  `scripts/make_flaglift_class.py` (helper B; sha256-16 `64239bd2b351daa4`, 5528 bytes) writes
`scripts/flaglift_class.g` (`943e3845e9d01ee9`, 17431 bytes) from `scripts/flag_closures.g` (`477af9e4e2ed0786`): the
same `FS39_FlagLift` with one branch added, and the helper `FS39_RClass`.  It was rebuilt here from the script and gave
the same sha256-16.  It is read after `scripts/stage2_wq.g` (switch `FS39_FLAG_CLASSROUTE`, true when the file is read)
and is not read by the default drivers.
- The branch is taken only when `FS39_FLAG_CONJ` holds, the lift by elements was not taken (so |C| > `FS39_FLAG_CONJ_MAXC`),
  `Index( R, C ) * Length( reps )` is above `FS39_FLAG_CONJ_MINCOSETS`, and the class of t under R has at most `maxorb`
  elements.  Otherwise the text runs as before.  (One case besides the coset route: when `Index( R, C ) * Length( reps )`
  is above `FS_Options.liftDirectBound` = 10^8, the text as it is passes the closure to the package's `FS_LiftClosures`;
  the branch then takes its place.  Both give the lifts.)

**Checks (helper B, 25 December).**
- On the 10 groups of `conj_run1.g`, with `FS39_FLAG_CONJ_MINCOSETS` and `FS39_FLAG_CONJ_MAXC` set to 0 so that every
  lift takes the new branch: `FS39_FlagClosures` gave the same closures, up to conjugacy under C_Out(P)(t), as the text as
  it is, for all 23 candidates; the lift alone (number of lifts and closures for every closure of the image) agreed in 23
  of 23 calls.
- p3.21840 against all 59049 cosets of C in R (representatives along a chain of 10 subgroups of index 3 from a pc image
  of R, the orders confirmed in the permutation group): for t_1 and t_2, 243 cosets pass each, and the class of t_j
  (729 elements) has 3 members in N, each found 81 times = |C_R(t_j)-orbit|, as expected; one closure of order 24.  The
  new branch took 32 s there, including A, C_A(t), Dt, N and C.

**Use.**  p3.21840 at helper B from 08:48:24 UTC on 25 December: `run_wq_nou_maxc.g`, then `flaglift_class.g`,
-o 1800m, `FS39_FLAG_DEBUG` on, with a guard that stops only this run when the cgroup's memory passes 12838224128 bytes.

**Files of the checks** (sent by helper B at 09:30 UTC, compressed; the checksums and sizes were checked here).  B
rewrote both scripts so that they stand alone and take their paths from `FS39_Path`, and ran them again with
`flaglift_class.g` `943e3845e9d01ee9`: the same results as above.  In the outputs, only the lines starting with # matter
(the rest are GAP syntax warnings).
- `classroute_check.g` (`196a97e37acad3d7`) and `classroute_check.out` (`5da488b42961469d`): 10 groups, 23 candidates,
  the branch taken for all 23; 23 the same, 0 different, 0 failed.
- `classroute_cosets.g` (`bf5f1f71802c72d2`) and `classroute_cosets.out` (`4b7d1822d5b57a23`): the lift of p3.21840
  against all 59049 cosets, for t_1 and t_2: "the class route agrees with all cosets: true".

**p3.21840, second start (25 December).**  The run of 08:48:24 UTC stopped at 08:58:38 UTC at its limit of 1800 MB.
This was in the setup, after the line of `outdata_smaller.g` (|Out(P)| = 469962748704384) and before the flag lift, so
the new branch was not reached.  The cause was Out(P) of degree 118098; in B's tests it had 59049 points.
- With `FS39_OUTDATA_SMALLER2 := true` (`scripts/outdata_smaller.g`), Out(P) moves to degree 39366.  B ran the setup
  alone at -o 1800m (09:14-09:28 UTC): 873686 ms, largest RSS seen 1506668 kB.  In both classes of order 6561 the class
  of t under R has 729 elements, 3 of them in N, 1 C-class; 2 lifts; 2 classes of automizer candidates per class.  So
  p3.21840 has 67 Borel subgroups (key file `65c848e411b9266d`, 2029 bytes).
- The full run started at B at 09:35:15 UTC with this switch (agreed at 09:34 UTC): from the beginning, -o 1800m, the
  same guard.  Its header line: FS39_OUTDATA_SMALLER2 = true, FS39_OUTDATA_DEGREE = 1000, FS39_OUTDATA_DEGREE2 = 10000,
  FS39_FLAG_CLASSROUTE = true, FS39_FLAG_CONJ_MAXC = 50000, FS39_USE_UTEST = false; commit 682ef1cf; sha256-16
  flaglift_class.g 943e3845e9d01ee9, outdata_smaller.g 422cf02df1669f18, flag_closures.g 477af9e4e2ed0786,
  layer_matrix.g 8749ecaae94b5094, stage2.g b0d24335cded0afd, stage2_wq.g 3fddd85eba700b2d, run_wq_nou_maxc.g
  813de158f342faf1, run_wq_nou.g f4533fe55cf8d4de, run_wq.g 305322a22cd36326.  B compared the first class: without
  the switch (classroute_cosets.out) and with it, 2 closures of Out(P) of orders 3 and 24, and the same counts in the
  class route.  The switch had not been validated before.  The
  check is in `validation/outdata_smaller2/` (the nine groups with systems of `validation/wquot/test.g`, with the
  thresholds lowered so that the step fires).  The result of p3.21840 counts only if that check passes.
