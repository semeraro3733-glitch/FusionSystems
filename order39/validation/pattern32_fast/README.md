# A cheaper fusion-pattern test (scripts/pattern32.g, 9 December 2026)

`FS39_Pattern32Candidates( S, P )` decides whether a candidate P with N_S(P)/P = 3^2 is excluded by the
fusion-pattern test: for M = P/Phi(P) (and M = Omega_1(P)/Phi(P) when P is abelian with invariants 9, 3, ..., 3),
the image T of N_S(P) in GL(M) must have order 9, and the Jordan types on M of its four subgroups of order 3 must be
all equal or equal in two pairs; otherwise no group with a strongly 3-embedded subgroup fits and P is not essential.

On the q425 sample the Stage 1a tests before the automorphism step spent 10.1 of their 10.9 s in this function
(1739 calls; `validation/stage1a_lazy/e34conj_q425_prof.txt`).  Two changes, installed at 13:51 UTC:

1. Two optional arguments N and FP: the subgroups N_S(P) and Phi(P) when the caller already has them.  Stage 1a
   (`scripts/stage1a_lazy.g`, `FS39_LZ_E34Excluded`) passes the N_S(E) and Phi(E) of pass 1.  Without them, or with
   `fail`, the function computes them as before.  All other callers (the Stage 1b prefilter, `stage2.g`,
   `r3a_check.g`, `tables27.g`) still pass two arguments.
2. T is no longer formed as a matrix group.  P acts trivially on M: inner automorphisms are trivial on P/Phi(P), and
   in the second case P is abelian.  So T is a quotient of N_S(P)/P, which is 3^2 since every generator of N_S(P) has
   its cube in P (checked before, as in the old code).  With x the first image of a generator that is not 1 and y
   the first image not in {1, x, x^2}:
   * |T| = 9 if and only if y exists;
   * then <x>, <y>, <xy>, <xy^2> are the four subgroups of order 3, and a generator of a subgroup of order 3 has
     the same Jordan type as its square.

   So the answer is that of `Size( T )` and `FS39_Pattern32Allowed( T )` before.  `FS39_Pattern32Types` and
   `FS39_Pattern32Allowed` stay in the file for `scripts/pattern32_check.g`.

## Checks

* `shadow.g` (read after the new `pattern32.g`): every call in a run goes through a wrapper that returns the new
  result on the call's own arguments (with N and Phi when Stage 1a passes them).  The wrapper compares that result
  with two others, each computed on a new subgroup object with the generators of P:
  * the function before 9 December (`FS39_Pattern32CandidatesOld`, the old code);
  * the new function without N and Phi.

  Each difference would be written as a line `DIFFERENT: ...`.  The drivers `ab9t_sh.g` (p9) and `q425_sh.g` (q425)
  write the totals at the end.

  | sample | calls | with N, Phi | excluded | differences | old ms | new ms (with N, Phi) | new ms (without) |
  |---|---|---|---|---|---|---|---|
  | 2187#9134, lines 41-80 of `validation/c3gen/res9x_2187_9134.txt` | 122 | 122 | 51 | 0 | 784 | 203 | 632 |
  | 2187#6010, lines 101-130 of `validation/c3gen/res9x_2187_6010.txt` | 521 | 521 | 118 | 0 | 3481 | 638 | 2267 |
  | q425 sample (`validation/stage1a_lazy/e34ab_q425_in.txt`, 120 groups) | 1739 | 1739 | 411 | 0 | 11098 | 2284 | 7923 |

  The outcome lines of the shadow runs (`shadow_*_out.txt`) are those of the old code without the times
  (`time_*_old.txt` for p9; `validation/stage1a_lazy/e34ab_q425_now.txt` for q425).

* Positive control (the 15 groups of `validation/stage1a_lazy/cl_e34.txt` with systems, Stage 1a to Stage 2 with
  the new files): `control.txt` is identical to `cl_e34.txt` apart from the times: 742 essentials, none missing.

* Timing pairs (old and new files side by side on the loaded machine, with `validation/stage1a_lazy/ab9t.g` and
  `q425ab.g`; the new run read the new `pattern32.g` and `stage1a_lazy.g` from the scratch directory, identical to
  the installed files):

  | sample | old | new | outcome lines |
  |---|---|---|---|
  | 2187#9134, lines 41-80 | 48.0 s | 47.9 s | identical |
  | 2187#6010, lines 101-130 | 28.3 s | 25.2 s | identical |
  | q425 sample, 120 groups | 138.4 s | 131.9 s | identical |

  The gain is small where the test is a small part of the time (9134: 0.6 s of 48 s), about 10% on 6010 and 5% on
  q425 (where the shadow run puts the saving at 8.8 s).

## Files

* `shadow.g`, `ab9t_sh.g`, `q425_sh.g`: the shadow check and its drivers; `q425ab.g`: the q425 timing driver.
* `shadow_9134_totals.txt`, `shadow_6010_totals.txt`, `shadow_q425_totals.txt`: totals (every 200 calls, and at the end).
* `shadow_9134_out.txt`, `shadow_6010_out.txt`, `shadow_q425_out.txt`: outcome lines of the shadow runs.
* `control.txt`: the positive control.
* `time_*_old.txt`, `time_*_new.txt`: the timing pairs.
