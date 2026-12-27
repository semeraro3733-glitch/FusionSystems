# Stage 2 of the q425 groups: the descent check once per signature, and the fusion-pattern test before Out(P) (9 December 2026)

Two changes to Stage 2, both on from 07:31 UTC on 9 December 2026 (deployed by replacing `scripts/flag_closures.g`
and `scripts/stage2.g`; GAP processes started before keep the old code).

## Where the time went

The Stage 2 groups 312xxx of q425 (r4c3, descendants of 729#425) took 80-240 s each, against a mean of 11 s
for the other q425 groups.  A profile of q425.312132 (`prof.g`: timers around `ProtoEssentialSubgroups` and
around `ProtoEssentialAutomizerCandidates`, one call per Aut(S)-class of proto-essential subgroups;
`out/prof_before.txt`):

| step | time |
|---|---|
| ProtoEssentialSubgroups (Gautam closure from the 3 Stage 1a candidates left by the filters) | 7.9 s |
| class of order 3^8 (layers of dimensions 2 and 4, 12 flag closures) | 129.7 s |
| two classes 3^{1+2}_+ x 3^4 with 2 candidates each | 20.1 s, 19.7 s |
| two classes 3^{1+2}_+ x 3^4 without candidates | 18.2 s, 20.6 s |
| total (0 systems, by the U-test) | 224.6 s |

* In the class of order 3^8, `FS39_FlagClosures` takes the 12 closures from the GL(2,3) and GL(4,3) tables and,
  with `FS39_FLAG_TABLES_CHECK` (on since 28 November 2026), checks them against the descent through Out(P)/O_3,
  of order 221 184.  The check took about 124 of the 130 s.
* The two classes without candidates were excluded by the fusion-pattern test (`scripts/pattern32.g`) before the
  setup and added back by the closure in `ProtoEssentialSubgroups`.  `ProtoEssentialAutomizerCandidates`
  computes Aut(P) and Out(P) (through a permutation representation of degree 972) before it calls the candidate
  function `FS39_Stage2Candidates`, which then gives [] through the same fusion-pattern test.

## The changes

1. `FS39_FLAG_CHECK_ONCE` (`scripts/flag_closures.g`): the comparison of the table or product closures with the
   descent is made for the first closures of each *signature* in a GAP process, the signature being the
   dimensions of the layers, |Out(P)/O_3|, the order of the image of t and the sorted orders of the table or
   product closures.  Later closures with a signature already checked use the table or product closures without
   the descent.  The check had passed 353 times in `logs/` (317 logs) and has never failed since the fixes of
   29 November 2026 (`validation/flag_closures/`); the table and product routes are the ones validated there.
   `FS39_FLAG_CHECK_ONCE := false` before reading the file restores the check for every closure.
2. `FS39_PEC_EARLY` (`scripts/stage2.g`): the wrapper of `ProtoEssentialAutomizerCandidates` calls
   `FS39_Pattern32Candidates( S, P )` first and returns [] when it is [] (except for elementary abelian P of
   order 3^7, which are left to `scripts/e3std7.g`).  This is the same test which `FS39_Stage2Candidates` applies
   after Out(P), so the result of the call is the same; only Aut(P) and Out(P) are no longer computed for these P.
   `FS39_PEC_EARLY := false` before reading the file switches it off.

## Checks

The three groups 312132, 312116 and 312131, in this order in one GAP process each time (`prof.g`), with the
check once alone (`out/prof_once.txt`, `out/stage2_*_once.log`) and with both changes (`out/prof_both.txt`,
`out/stage2_*_both.log`):

| group | before | check once | both changes | result |
|---|---|---|---|---|
| 312132 (first in the process: the signature is checked) | 224.6 s | 218.2 s | 215.0 s | 0 systems (U-test) |
| 312116 | (81.6 s in the official run of 8 December) | 94.6 s | 67.7 s | 0 systems (U-test) |
| 312131 | | 92.1 s | 63.7 s | 0 systems (U-test) |

* The Stage 2 logs of the two runs are identical up to the times (the same candidate counts per class, the same
  U-test record: classes [6561, 1, 0], [2187, 1, 1], [2187, 1, 1], total 2 < log_3 |Z(S)| = 3), and the log of
  312116 is identical to its official log `logs/stage2_q425.312116.log` up to the times.
* With the check once, the class of order 3^8 takes 7-10 s in the second and third groups (130 s in the first).
* With the early test, the two classes without candidates take 4-8 ms instead of 15-20 s.
* The set of checked signatures at the end holds the one signature
  `[ 2, 4 ];221184;3;[ 3, 24, 24, 24, 24, 24, 192, 192, 192, 192, 384, 1536 ]`.

The machine had a load of about 16 on 4 cores during these runs, so the times are only comparable with each
other.  The remaining time of a group (about 65 s) is ProtoEssentialSubgroups (9 s), the class of order 3^8
(7-10 s) and the two classes with candidates (about 18 s each, mostly Aut(P) and Out(P) of 3^{1+2}_+ x 3^4);
`scripts/autcache.g` (off, being validated in `validation/autcache/`) is meant to take Aut(P) and Out(P) of
these from the first such subgroup of the process.
