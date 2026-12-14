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

## Results

(filled in as the runs end)
