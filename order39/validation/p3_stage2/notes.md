# p3: Stage 2 of the groups whose Stage 2 did not end inside the loop's batches (14 December 2026)

## Why

The local loop of family p3 (`scripts/helper_follow.sh p3`, started 05:40 UTC on 14 December) computes Stage 1b and
Stage 2 together, in batches of up to 40 groups per GAP process (`scripts/stage1b2_batch.g`).  Each batch process is
stopped after 3600 s (`timeout 3600`, -o 3g).  When a batch stops in the Stage 2 of a group, that group keeps its
Stage 1b line but has no result.  The loop's own Stage 2 pass would have run such groups again:

1. first in batches of 20 (3600 s each);
2. then one by one, at -o 3g and at most 7200 s each, with no further try (a line in `logs/stage2_unfinished.txt`).

At 19:28 UTC, 17 Stage 1b survivors were in this state: 5988, 5997, 6010, 6165, 18001, 18009, 20217, 20218, 20226,
20230, 20231, 20825, 20827, 20829, 20833, 21759 and 21840.

Their logs show where each batch stopped:
- eight in the Borel loop: 5997 at Borel 2 of 374, 20217 at 20 of 746, 20218 at 706 of 1400, 20226 at 407 of 746,
  20230 at 25 of 746, 20825 at 2 of 16, 20829 at 17 of 67, 20833 at 3 of 130;
- seven in the setup: 5988, 6010, 6165, 18001, 18009, 20231 and 20827;
- two at the memory limit in the setup's U-test attempt: 21759 and 21840.  `scripts/stage2.g` then raises the error
  again, since GAP had doubled the limit (`logs/stage2_p3.21759.log`, `logs/stage2_p3.21840.log`).

p3.20223 (the only p3 group with systems so far) is continued separately (`validation/p3_20223/`).  p3.23883 runs at
helper B (`data/helpers/p3_batches.md`).

## What runs

- The loop's parent process was stopped at 19:31 UTC, before its Stage 2 pass.  Its last Stage 1b worker (one
  subshell and its GAP batches) goes on with the groups that have no Stage 1b line yet: 149 at 19:28 UTC, IDs
  21237-22453.  It writes `data/stage1b/p3_part2of3.txt`.  The parent would have merged the part files at the end
  of the phase.  This is now done by hand when the worker ends: `p3_part1of3.txt`, `p3_part2of3.txt`,
  `p3_part3of3.txt` and helper B's `p3_part101of101.txt` go into `data/stage1b/p3.txt`, sorted and unique, as in the
  loop.
- `queue.sh` takes the groups of a list file one after the other:
  - Each group runs in `run_wq.g`: Stage 2 continued from the group's checkpoint, as `FS39_RunStage2( "p3", 0, ID )`
    would run it (the same log, checkpoint, result log and systems file; random seed 1).
  - The run adds `scripts/stage2_wq.g`: the hyperfocal bound for every Borel subgroup, the exact W-conjugacy test,
    N_A(T)-classes, and closures that meet Aut_B(P).  None of these changes the systems found (header of
    `scripts/stage2_wq.g`).
  - The group is rebuilt from its code in `data/stage1a/p3/u<unit>_codes.txt`.
  - Each run gets -o 6g and at most `TL` seconds (10800 in the first pass).
  - A group stopped by the time limit keeps its checkpoint, and a second pass over the list continues it.
  - The lock directories `work/p3/s2lock_<ID>` keep two workers on one list apart.
  - When a group is taken over, queue.sh writes a line for it in `logs/stage2_unfinished.txt`, so no loop starts it
    again.  When its result is written, it adds a line in `logs/stage2_resumed.txt`.
- `list1.txt` holds the 17 groups.  The order is: first those with few Borel subgroups left, then the setups, with
  the two memory cases last.
- Worker w1 started at 19:32 UTC (`queue_w1.log`); the output of each run is in `run_<ID>.out`.
- The Stage 1b worker ended at 20:43 UTC.  The part files were then merged by hand into `data/stage1b/p3.txt`
  (3695 local lines, 259 of them survivors; no conflicting lines), and Stage 1b of family p3 is finished.
- One more group had stopped in its Stage 2 setup inside the worker's last batch: p3.21452.  Its log ends after
  `e34.g` (10 candidates, 5 left by `pattern32.g`, 2 by `e34.g`), with no checkpoint.
- `list2.txt` is `list1.txt` with 21452 inserted after 20231.  Worker w2 started on it at 20:45:29 UTC
  (`queue_w2.log`).  The locks keep it off the groups that w1 has taken or finished.

## Results

The result lines (`logs/stage2_p3.<ID>_result.log`) and the times of `queue_w1.log`:

| Group | Run (UTC, 14 Dec) | Borel subgroups | Result line |
|---|---|---|---|
| p3.20825 | 19:32:43-19:46:18 | 16 | `p3.20825;0;560978;` |
| p3.20829 | 19:46:18-20:00:10 | 67 | `p3.20829;0;674612;` |
| p3.20833 | 20:00:10-20:21:18 | 130 | `p3.20833;0;1237579;` |

- p3.20218 (w1, from 20:21:18 UTC, 705 of 1400 Borel subgroups in the checkpoint): the first Borel subgroup of the
  run, 706, gave a system (741 s; |Out_F(S)| = 16, three essential classes of order 3^8).  So p3.20218 is the second
  p3 group with systems.  Its parent is 3^8#1379028, as for p3.20223.
- p3.20226 (w2, 20:45:29-21:11:21 UTC, 406 of 746 Borel subgroups in the checkpoint): no result.  The run
  stopped in its setup with `Error, reached the pre-set memory limit (setup of stage2.g, U-test attempt)`: the
  U-test attempt needed more than the 6 GB of `-o 6g` (`run_20226.out`).  The checkpoint is unchanged.  The U-test
  only proves early that a group has no system, so the group is continued without it: `run_wq_nou.g` is `run_wq.g`
  with `FS39_USE_UTEST := false` set before `scripts/stage2.g` is read, and `queue2.sh` is `queue.sh` with the GAP
  file of the run as the variable `RUNG`.  `list_l3.txt` holds 20226, for a third worker here.
  Worker w3 (`RUNG=validation/p3_stage2/run_wq_nou.g MEM=6g TL=21600 sh validation/p3_stage2/queue2.sh
  validation/p3_stage2/list_l3.txt w3`) started it at 21:30:26 UTC from the 406 Borel subgroups of the
  checkpoint, after the hand-made lock `work/p3/s2lock_20226` was removed.
  It stopped at 21:50:14 UTC (rc 0, checkpoint unchanged) with `Error, reached the pre-set memory limit` at the
  same place as the run of w2: right after `FS39_FlagClosures: table closures checked against the descent: the
  same 4 closures of orders [ 3, 12, 39, 39 ]` for the third proto-essential class (order 6561, |Out(P)| =
  3759701989635072 = 2^10 3^24 13, through a representation of degree 2187), so in the lift of these closures to
  Out(P) (`FS39_FlagLift`).  So the setup itself needs more than 6 GB; the words "U-test attempt" of the first
  error only name the `CALL_WITH_CATCH` around the setup in `scripts/stage2.g`.  p3.8051 ran out of memory in the
  same step (at helper C, under -o 3g and -o 10g) and ended in 13 minutes at -o 6g with the coset route of the lift
  (`FS39_FLAG_CONJ_MAXC := 50000`; `data/helpers/p3_reports.txt`).  `run_wq_maxc.g` is `run_wq.g` (with the
  U-test) with that setting and the progress lines of the lift (`FS39_FLAG_DEBUG := true`); the two routes of the
  lift give the same complements, the setting only chooses the route.  Worker w3 (`RUNG=validation/p3_stage2/
  run_wq_maxc.g MEM=10g TL=21600 sh validation/p3_stage2/queue2.sh validation/p3_stage2/list_l3.txt w3`) started
  it again at 21:54:23 UTC from the 406 Borel subgroups of the checkpoint.  A guard script stops only this run if
  the free memory of the machine falls below 1.2 GB.
  The progress lines show that the setting did not change the route here: for the third class (|R| = |O_3(Out(P))|
  = 3^20, |Out(P)/O_3| = 1078272, layers of dimensions [3, 2, 1]) all three closures that need a lift (orders 12, 39,
  39) have |C_R(Dt)| = 243 and |R : C_R(Dt)| = 3^15, so they take the lift by elements under either bound.  The step
  passed because of the higher limit: `#FLAG lifted: 3 (222778 ms, ... VmRSS: 8664188 kB)`, so it needs about
  8.7 GB; the class took 1193 s in all (`proto-essential of order 6561: 4 classes of automizer candidates`).
  The setup ended after 1631 s (`logs/stage2_p3.20226.log`); the U-test did not decide the group, and the Borel
  loop went on from Borel subgroup 407.  The run ended at 23:07:26 UTC with rc 0 and all 746 Borel subgroups in the
  checkpoint: `p3.20226;0;5426935;` ("p3.20226: 0 systems, incomplete false, 5426935 ms (this run 4286236 ms)").
- Worker w3 then took the remaining queued groups in a third lane at a higher limit: `list_l4.txt` (18001, 6165,
  20827, 18009, 5988, 5997), `MEM=10g TL=21600 sh validation/p3_stage2/queue2.sh validation/p3_stage2/list_l4.txt w3`
  (`run_wq.g`, U-test on), from 23:08:09 UTC.  The lanes skip each other's groups through the locks, so w1 and w2
  take the other groups of these lists in their order.  A guard script stops the current GAP run of w3 if the free
  memory of the machine falls below 1.2 GB (the group is then run again later).
- Worker w2 went on to p3.20217 at 21:11:21 UTC (19 Borel subgroups in the checkpoint).  It ended at 22:40:23 UTC
  with rc 0 and all 746 Borel subgroups in the checkpoint: `p3.20217;0;5174526;` (0 systems, complete).  w2 then
  started p3.20230 at 22:40:27 UTC (24 Borel subgroups in the checkpoint).
- p3.20218 reached the time limit of w1 (TL 10800) at 23:21:18 UTC (rc 124) with 1271 of its 1400 Borel subgroups
  in the checkpoint.  The lanes read their lists in order, so it was continued in a fourth lane: `list_r1.txt`
  (20218), `MEM=6g TL=21600 sh validation/p3_stage2/queue.sh validation/p3_stage2/list_r1.txt w4`, from 23:21:29
  UTC with the 1271 Borel subgroups of the checkpoint (`queue_w4.log`).
- Worker w1 went on to p3.6165 at 23:21:18 UTC.  The U-test decided it after the automizer candidates (31 s; "log_3
  |Z(S)| > the sum of the bounds c over the S-classes of proto-essential subgroups"): `p3.6165;0;31066;` (0 systems,
  complete).  The line `Error, FS39_UTEST_OK` of `run_6165.out` is the signal by which the U-test stops the setup
  (`scripts/stage2.g`), not a failure.  w1 then started p3.20827 at 23:22:00 UTC.
- p3.20827 (w1, 23:22:00-23:31:24 UTC): 16 Borel subgroups, `p3.20827;0;455190;` (0 systems, complete).  w1 then
  started p3.18009 at 23:31:24 UTC.
- p3.20230 (w2, from 22:40:27 UTC with 24 Borel subgroups in the checkpoint): it ended at 23:53 UTC with rc 0 and all 746
  Borel subgroups in the checkpoint: `p3.20230;0;3938474;` (0 systems, complete).  Lane w2 then ended (`list2.txt` done
  at 23:53:25 UTC).
- p3.18001 (w3, `-o 10g`, 23:08:09-23:34:43 UTC): the setup gave the answer (the class of order 2187 has no automizer
  candidates, the other one leaves no Borel subgroup): `p3.18001;0;1400890;` (0 systems, complete).  w3 then started
  p3.5988 at 23:34:43 UTC.  p3.5997, the last group of `list_l4.txt`, went to helper B (below), so these four
  lanes end with p3.20218 (w4), p3.20230 (w2), p3.18009 (w1) and p3.5988 (w3).
- p3.18009 (w1, 23:31:24-00:08:44 UTC): the class of order 2187 has no automizer candidates (`closures32.g`), and the
  setup gives the answer with the class of order 6561 alone: `p3.18009;0;1756608;` (0 systems, complete).  Lane w1
  then ended (`list1.txt` done at 00:08:44 UTC).

## Share of helper B (14 December, 21:20 UTC)

Helper B had two free cores.  It takes the five groups at the end of the lists that have no checkpoint (their
Stage 2 stopped in the setup, so nothing is lost by starting them on another machine):

- `list_b1.txt`: p3.21759 and p3.21840.  Their U-test attempts reached the memory limit of the loop's batches
  (`-o 3g`; the last line of their Stage 2 logs), so B runs them with `RUNG=validation/p3_stage2/run_wq_nou.g`.
- `list_b2.txt`: p3.6010, p3.20231 and p3.21452, with `run_wq.g` (U-test on).

The lock directories `work/p3/s2lock_<ID>` of these five groups were made here by hand at 21:17 UTC, so that w1
and w2 skip them.  B reports the result lines (and the systems files, if any); they are recorded here with a
provenance note.  Provenance of B's lines: `data/helpers/p3_batches.md`.

- p3.6010: k = 0 (B, lane b2 with `run_wq.g`, 21:20:53-21:25:54 UTC, 67 Borel subgroups; recorded 21:37 UTC).
- p3.20231: k = 0 (B, lane b2 with `run_wq.g`, 21:25:54-21:45:53 UTC, 130 Borel subgroups; recorded 21:47 UTC).
- p3.21759 (B, lane b1 with `run_wq_nou.g`, 21:20:51-21:40:27 UTC): the setup reached the limit of `-o 5g` even
  without the U-test, in the computation of Out(P) for a proto-essential subgroup of order 2187 (|Out(P)| =
  2^10 3^24 13).  No checkpoint.  At 21:49 UTC B was asked to run it again at `-o 12g` in a lane b3 after lane b1
  (`list_b3.txt`: 21759, then 21840 if that one also fails in b1).
- p3.21452: k = 0 (B, lane b2 with `run_wq.g`, 21:45:53-23:33:00 UTC; the U-test decided it after the long
  LayerClosures step, as for p3.23883, so there is no checkpoint; recorded 23:37 UTC).
- p3.5997: given to B at 23:30 UTC (lane b4, `list_b4.txt`, `run_wq.g`, `-o 6g`, TL 21600; from scratch, as B has no
  checkpoint of it).  B started it at 23:32:48 UTC; the lock `work/p3/s2lock_5997` was made here, so that w3 skips it.
- p3.5997: k = 0 (B, lane b4 with `run_wq.g`, 23:32:48-00:31:24 UTC, 374 Borel subgroups; the result line
  `p3.5997;0;3355757;`; recorded 00:52 UTC).
- p3.21759, second attempt (B, lane b3 with `run_wq_nou.g` at `-o 12g`, 00:12:06-00:32:34 UTC): killed by the kernel
  (rc 137) in the setup, at the automizer candidates of the second proto-essential subgroup of order 6561
  (|Out(P)| = 3759701989635072, FS39_FlagClosures).  The limit was not GAP's: all processes of B's session share a
  memory cgroup of 13.35 GiB, and p3.21759 had 10.30 GiB (and growing) beside lane b1 and a part of p9.34830.  So
  its setup needs more than 10.3 GiB.  No checkpoint; not run again at B.  (Corrected on 15 December, 02:30 UTC: this
  note said that the machine here has no such cgroup limit.  It has: the processes of this session share a memory
  cgroup of 13.35 GiB too, `memory.limit_in_bytes` 14338273280, which killed a run of p9.34830 at about 01:51 UTC.)
  p3.21759 is run here when it can have nearly all of that memory to itself.

## p3.5988: the setup of its second class of order 6561 (15 December)

Lane w3 started p3.5988 at 23:34:43 UTC (14 December) and again at 00:29:09 UTC after the container restart
(`queue_w3.log`).  Its first class of order 6561 was done at about 00:32 UTC; after that the run printed nothing (at
Info level 1) until it was stopped at 02:12:57 UTC (rc 143, no checkpoint).  The setup alone was then run with the
part-run driver (`validation/borel_split/run_part.g`, empty list of Borel subgroups) at Info level 2 with the flag
diagnostics (`s5988/`):

- `run_diag2.sh`, `run_diag2.out` (02:05-02:12 UTC): the first class takes about 2 minutes (its layer action is not
  the full product GL(3,3) x GL(2,3), so `scripts/flag_closures.g` gives 2 closures).  For the second class the layer
  action is the full product GL(5,3) x GL(2,3), with |O_3(Out(P))| = 3^15 and |Out(P)| = 2^14 3^26 5 11^2 13 =
  327545237337007472640.  `scripts/layer_matrix.g` finds 8 closures of the product, of orders [3, 12, 39, 39, 24,
  96, 60, 960], and FS39_FlagLift lifts 5 of them by the coset method and passes 2 (orders 60 and 960) to
  FS_LiftClosures; then nothing more was printed.
- `run_diag3.sh`, `run_diag3.out` (02:13-02:20 UTC), with `lift_timed.g` (a copy of the package's FS_LiftClosures
  with a timed `#LT` line per step): the two lifts by FS_LiftClosures took 3.3 s (A5: 27 classes of complements, one
  with a conjugate of t) and 0.3 s ((C2^4):A5: one complement), ending at 02:16:54 UTC; then again nothing until the
  run was stopped at 02:20:31 UTC.

So the time goes into the step after the lift, `FS_DedupConjugates( Concatenation( [ Tbar ], cls ), Centralizer(
Mbar, tb ) )`, which removes C_Out(P)(t)-conjugates among all the lifts.  It calls RepresentativeAction only for two
groups with the same order and the same class statistics.  The lifts have the orders of their images, and here the
only pair of equal orders is the two lifts of order 39, so the run of lane w3 spent about 1 h 40 min in
RepresentativeAction( C_Out(P)(t), K1, K2 ) for these two groups without an answer.  This is the step that stalled
r6c3.52915 on 29 November in `scripts/flag_closures.g`, which since then removes conjugates only among the lifts of
the same closure of the image (FS39_FLAG_DEDUP_ORIGIN); the full-product branch of `scripts/layer_matrix.g` still had
the dedup over all lifts.

Change (`scripts/layer_matrix.g`, FS39_LAYER_DEDUP_ORIGIN, on by default; installed at 02:25 UTC on 15 December):
the conjugates are removed only among the lifts of the same closure of the product (FS39_FlagLiftOrigin, set by
FS39_FlagLift).  A lift K of a closure Kbar of the product maps onto Kbar, and the image of C_Out(P)(t) lies in
C_Prod(x) = C(t1) x C(t2) (x = (t1, t2) the image of t), up to which CC_ProductClosures gives its closures.  So lifts
of closures of the product that are not conjugate under C_Prod(x) are not conjugate under C_Out(P)(t), and <t> is
the only closure of order 3 (FS39_FlagLift skips the closure of order 3).  The kept lifts stay in their order in the
list, so the list is that of the old dedup whenever the old dedup removes no lift of another closure of the product.
CC_ProductClosures can list a class of the product twice (it takes every normal 3'-subgroup N1, N2, not one per orbit;
`validation/flag_closures/product_fix/README.md`); then two conjugate lifts can remain, which costs time later but
loses no closure.  The final systems are compared up to isomorphism anyway.  With FS39_LAYER_DEDUP_ORIGIN := false
the old dedup is used.  p9.34830 and p9.30807 do not reach this branch (their layer actions are not full products).

- `run_diag4.sh`, `run_diag4.out` (02:20-02:24 UTC), with the first version of the change and `dedup_timed.g` (a copy
  of FS_DedupConjugates with a line per call that compares groups): the second class took 68 s (`8 closures of the
  product, 8 closures of Out(P)`; every closure of the product has one lift, so no RepresentativeAction was called).
  The whole setup took 195 s, and p3.5988 has 746 Borel subgroups (`stage2_p3.5988_partdiag4.log`).  The first
  version appended the lifts origin by origin; the installed one keeps their order (the only difference).
- Lane w3 runs p3.5988 again from 02:26:17 UTC with the installed files: `list_l5.txt` (5988), `RUNG=run_wq.g MEM=6g
  TL=43200 sh validation/p3_stage2/queue2.sh validation/p3_stage2/list_l5.txt w3` (`queue_w3.log`, `run_5988.out`).
  `scripts/stage2_wq.g` reads wquot4.g and wquot5.g since 02:25 UTC as well (`validation/wquot/notes.md`).

## Results before the stop of 15-25 December, and the two open groups (25 December)

All sessions stopped at about 02:36 UTC on 15 December (weekly usage limit); the processes here ran on until the
container went away, and the automatic publication of 03:33 UTC took the two results that had ended:

- p3.20218 (lane w4, `list_r1.txt`): 58 systems, `p3.20218;58;21175085;...` (1400 Borel subgroups; ended 03:02:21
  UTC, `queue_w4.log`; systems in `data/systems/p3.20218.g`).  S = SmallGroup(729,307) x 3^{1+2}_+; the systems are
  to be identified (products and diagonals, as for r6c3.52310).
- p3.5988 (lane w3, `list_l5.txt`, with FS39_LAYER_DEDUP_ORIGIN): 0 systems, complete, `p3.5988;0;3630269;` (746
  Borel subgroups; ended 03:28:44 UTC, `queue_w3.log`).

Still open at that time (closed on 25 December, below): p3.21759 and p3.21840 (no checkpoint anywhere).  From 25 December, p3.21840 goes to helper B with
`run_wq_nou_maxc.g` at -o 10g (its silent setup may be the dedup stall that FS39_LAYER_DEDUP_ORIGIN removed for
p3.5988), and p3.21759 runs here when this machine is free (its setup needed more than 10.3 GiB before that change).

## p3.21840 with the lift through the class (25 December 2026)

The setup stalled in `RightTransversal( R, C )` of the flag lift (|R| = 3^21, |C| = 3^11).  Helper B runs it from
08:48:24 UTC with `scripts/flaglift_class.g` read after the driver (`validation/flag_closures/classroute_notes.md`).
- That run stopped at 08:58:38 UTC at its limit of 1800 MB, in the setup before the flag lift (Out(P) of degree 118098).
- Second start, 09:35:15 UTC: the same with `FS39_OUTDATA_SMALLER2 := true` (Out(P) moved to degree 39366).  Finished at
  09:53:05 UTC: **0 systems, complete, all 67 Borel subgroups** (`p3.21840;0;1064710;`), setup 935 s, largest RSS seen
  1525644 kB; the class route was taken once (first class of order 6561, 18 s).  The files are in `b21840/` (sent by B
  compressed; sha256-16 checked here: checkpoint `ee5ccf6326f18be4`, log `c59ec217f569941f`, run output
  `74615ffae1cf2705`, result line `35e6d8d7013e61ae`).
- **Recorded (10:48 UTC):** the checks of FS39_OUTDATA_SMALLER2 passed (`validation/outdata_smaller2/notes.md`:
  Stage 2 of the nine groups with systems and of ten groups with 0 systems with the switch on, the same results and
  Info lines as without it; B's direct check of Out(P) in this group's setup).  So the result is in `logs/`
  (`stage2_p3.21840_result.log`, `.log` and `_ckpt.txt`, copied from `b21840/`, checksums as above).
- (Before the checks:) the result was to go to `logs/` only when the check of FS39_OUTDATA_SMALLER2 passed
  (`validation/outdata_smaller2/`).  B also tests the switch on this group directly (order of the image of Out(P) from
  the permutations, and Inn(P) mapped to 1), and can run the group without the switch (about 2.5 GB) when x3 or x4 ends.
- B's run without the switch (13:45:59-14:00 UTC): `p3.21840;0;884200;`, the same H line and the same checkpoint
  apart from the times (`validation/outdata_smaller2/notes.md`, section 4).

## p3.21759 with the lift through the class and FS39_OUTDATA_SMALLER2 (25 December 2026)

The same route as p3.21840: `run_class_s2.g` (`run_wq_nou_maxc.g`, then `scripts/flaglift_class.g`, `od_check.g`
(helper B's check of every fresh Out(P) of a model of large degree), FS39_OUTDATA_SMALLER2 := true).  Planned here with
`-o 10g` once one of the parts x1/x2 of p9.34830 had ended.  Since p3.21840 needed only about 1.5 GB on this route, it
started early, at 10:53:00 UTC, with `-o 2200m` on a free core beside x1 and x2 (queue2.sh, worker t1, output
`run_21759.out`).  If it stops at that limit, the planned run continues from its checkpoint (queue2.sh skips a group
whose lock is held, so the two never run together).  A guard stops this GAP if the memory cgroup passes 13.9e9 bytes.

**Result: 0 systems, complete** (`p3.21759;0;781824;`, 374 Borel subgroups, ended 11:06:07 UTC, rc 0; setup 436133 ms;
largest RSS seen about 600 MB).  `logs/stage2_p3.21759_result.log` (sha256-16 `46d35e59fbe827d7`), `.log`
(`2cfe3369d7a64f46`), `_ckpt.txt` (`63777aba30db57e9`, header `H 374 22739376`); run output `run_21759.out`
(`132dda8ec76e0d4e`); drivers `run_class.g` (`ed762b2448522050`) and `run_class_s2.g` (`883bd040fc61f195`).
- Setup: 18 candidates from Stage 1a, 4 of order 2187 excluded by pattern32.g; 6 Aut(S)-classes of proto-essential
  subgroups (orders 6561, 6561, 6561, 2187, 2187, 2187); the three classes of order 6561 gave 2, 1 and 2 classes of
  automizer candidates.
- What made the difference to the runs at helper B (10.3 GiB and still growing on 15 December, with `run_wq_nou.g`)
  is the coset route of the flag lift (`FS39_FLAG_CONJ_MAXC := 50000` of `run_wq_nou_maxc.g`; both routes give the same
  complements, `validation/flag_closures/conj_run1.out`): the three lifts had |R : C_R(Dt)| = 729, 729 and 59049
  (8, 32 and 0 lifts).  Neither the class route nor the second step of `outdata_smaller.g` was taken (no Out(P) of
  degree above 10000); the first step of `outdata_smaller.g` was taken 3 times (model degree 5094 -> 1458, 6552 -> 2187, 2184 -> 972).
- `od_check.g` checked the 3 fresh Out(P) of models of large degree (orders 154720246487040, 3759701989635072 and
  618880985948160): image order = |model|/|Inn(P)|, the same group as Mbar, Inn(P) mapped to 1, 30 random products
  respected; all true.

So all 388 survivors of p3 have their Stage 2 result (`writeup/totals39.py`: p3 388 of 388).
