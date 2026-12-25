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
