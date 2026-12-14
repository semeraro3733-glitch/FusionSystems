# The closure filter for FS_MaxenoughClosureCandidates (`scripts/maxenough_meets.g`, 14 December 2026)

## The filter

For a proto-essential subgroup P, let T = Aut_S(P), W = N_{Aut(P)}(T) and Aut_B(P) the automorphisms of P induced by the
Borel subgroup B. FS_MaxenoughClosureCandidates( F0, P, closures ) of the package (`lib/candidates.gi`) turns the
closures K (the candidates for O^{3'}(Aut_F(P)) up to W-conjugacy) into automizer candidates A = K^w Aut_B(P) with
N_A(T) = Aut_B(P). If |W : N_W(K)| <= FS_Options.closureCosetBound (200000), the package builds the action of W on the
cosets of N_W(K) and checks the cosets fixed by Aut_B(P). Above the bound it first calls FS_ClosureMeetsAutB, the
exact test of whether some W-conjugate of N_K(T) lies in Aut_B(P), and skips K when the test fails.

A closure K for which this test fails gives no candidate at any coset bound: a candidate A = K^w Aut_B(P) has
N_A(T) = Aut_B(P), and N_A(T) contains N_K(T)^w. `scripts/maxenough_meets.g` therefore removes such closures before
calling the package function, whatever the index. The result is the same. Only the coset actions for these closures are
not built.

With `FS39_ME_DBG := true` each call prints one line

    #ME |P| = .., |T| = .., |Aut_B(P)| = .., closures kept k of n, c candidates, t ms, RSS a -> b MB

and, for every kept closure whose scan raised the resident memory by more than `FS39_ME_DBG_MB` (200) MB, a line
`#ME   closure i: ...`. In this mode the package function is called once per kept closure, and the candidates are
merged without duplicates.

## Why

p9.30641 (helper A's handover, out of memory at -o 8g) was rerun here with the hyperfocal bound of
`validation/q425_trivial_borel/hypbound2.g` (`validation/p9_30641/run_hb2.g`). Its Borel 2 (|Out_F(S)| = 2) spent more
than 45 minutes in FS_MaxenoughClosureCandidates building the coset actions of 11 closures (indices up to 177147).
For each of them FS_ClosureMeetsAutB is false. The rerun `run_hb3.g` (from 12:39 UTC) has the same filter inline. There
the step reads "4 of 26 closures kept", 243 candidates in 75192 ms.

## Tests

Stage 2 from scratch with the random seed 1 and `FS39_ME_DBG := true`. Each result is compared with the recorded result
log `logs/stage2_<label>_result.log`: the number of systems, and the descriptions joined by " | ".

* `test.g` / `test.out` (12:49 UTC): p9.86644 (2 systems), p9.86660 (1), p9.89817 (3): same number, same descriptions.
  No #ME line, so FS_MaxenoughClosureCandidates was not called for these groups.
* `test2.g` / `test2.out` (12:59-13:31 UTC): r2c8.3 (7 systems, 21944 ms), r3c4.124374 (1, 20824 ms), r3c4.116444 (3,
  30819 ms), known.3 (2, 250054 ms), r4c5.23638 (4, 150831 ms): same number of systems for all five, and the same
  descriptions for the first four. Here the filter was used: 132 #ME lines. 99 of the calls kept 1 of 2 closures (0
  candidates), 32 kept 2 of 2 (1 candidate), and one kept 2 of 2 (27 candidates).
* For r4c5.23638 the descriptions differ only in the order of the direct factors in two structure descriptions of
  Out_F(E) for the class 3^5 #62: "D8 x SL(2,3)" for "SL(2,3) x D8" and "QD16 x SL(2,3)" for "SL(2,3) x QD16". Everything
  else agrees: Out_F(S), the essential classes, their numbers of S-classes and the orders of the Out_F(E)
  (`stage2_r4c5.23638_ckpt.txt` here against the recorded log).

## Use

* `validation/p9_30641/run_hb3.g` (the same filter inline).
* Sent to helper C at 13:34 UTC (inline and as f731ee6:order39/scripts/maxenough_meets.g, sha256 prefix
  7f17bdd74e5497c5) for a checkpoint resume of p9.42162 (out of memory at -o 8g in Borel 15 of 149), together with
  `validation/q425_trivial_borel/hypbound2.g`.
