# Stage 1b again for the lines lost on 15 December 2026

The stop of 15-25 December 2026 lost the git-ignored Stage 1b files of the families p9, p3, q425, q453, q469, q440
and q9302 (README, entry of 25 December, 07:41 UTC).  `scripts/lost15dec.py` put inferred lines in their place,
`data/stage1b/<fam>_lost15dec.txt`: a group with a Stage 2 result survived Stage 1b, the others were rejected, and
the counts this gives equal those published at 03:33 UTC on 15 December.  The reasons of the rejections are lost.

Inferred lines (25 December 2026):

| family | reject | survive |
|---|---|---|
| p3 | 3436 | 259 |
| p9 | 4017 | 433 |
| q425 | 2599 | 1657 |
| q440 | 493 | 0 |
| q453 | 3229 | 345 |
| q469 | 1048 | 270 |
| q9302 | 790 | 181 |

Stage 1b is computed again for the rejected groups on a core that is free otherwise, as a check of the inferred
lines and to record the reasons.  A group that survives now would have to go to Stage 2.

* `redo1b.g`: the code of a Stage 1b process of the batch runner (`scripts/stage1b2_batch.g`, with the shortcuts of
  Stage 1a), then `FS39_RunStage1b` of `scripts/stage1b.g` (no Stage 2).  The codes of the groups come from
  `data/groups/<fam>.txt` and the unit code files `data/stage1a/<fam>/u<i>_codes.txt` (for p3 all 3695 groups of
  `p3_lost15dec.txt` have a code there; the 2136 codes of `data/groups/p3.txt` are among those of the unit files
  and agree with them).
* `run_redo1b.sh <fam>`: chunks of 40 groups per GAP process (-o 2g), resumable, stops when the file `STOP` exists;
  output `<fam>_stage1b_redo.txt` (lines as in `data/stage1b`), log `<fam>_redo.log`.  It runs with nice 19 and
  oom_score_adj 1000, so that the kernel stops it first if the memory of the session runs out.
* `run_all.sh`: the families one after the other, p3, q440, q469, q9302, q453, q425, p9 (from 25 December, 11:53 UTC;
  every family has a code for each of its rejected groups in these files: 15 612 groups in all).
* When a family is finished and every line agrees with the inferred one, the lines go to `data/stage1b/<fam>.txt`,
  where `scripts/progress.py` counts a real line in place of the inferred one.

## p3 (from 25 December 2026, 11:50 UTC)

Test on p3.1 and p3.14: both rejected (e34.g and a characteristic subgroup of order 9), 11 s for both, peak
216 MB.  The first 40 groups: all rejected (32 by e34.g, 8 by pattern32.g), about 2.2 s per group.

**p3 finished** at 15:03:21 UTC (25 December): 3436 lines, all reject, for exactly the 3436 groups inferred as
rejected (3113 by e34.g, 323 by pattern32.g, 0 otherwise).  They are in `data/stage1b/p3.txt` (sha256-16
3e409984b2da597b, a copy of `p3_stage1b_redo.txt`), which `scripts/progress.py` reads in place of the inferred
lines; the counts of the family do not change.

## q440 (from 25 December 2026, 15:04 UTC)

Finished at 15:33:19 UTC: 493 lines, all reject, for exactly the 493 groups inferred as rejected (388 by e34.g, 105 by
pattern32.g, 0 otherwise); in `data/stage1b/q440.txt` (sha256-16 b6271c5ca5ea1ee1).  The container of this
session restarted at about 15:31 UTC; run_all.sh was started again at 15:32 UTC (with nice 19 and oom_score_adj
1000 set by hand on its processes) and resumed q440 at line 469.  q469 from 15:33:19 UTC.

## q469 and q9302 (25 December 2026, 15:33-20:18 UTC; checked 26 December, 01:34 UTC)

* **q469** finished at 19:03:31 UTC: 1048 lines, all reject, for exactly the 1048 groups inferred as rejected.  All
  1048 are rejected by R6 ([S, O^3(Aut(S))] and the proto-essential subgroups do not generate S).
* **q9302** finished at 20:18:31 UTC: 790 lines, all reject, for exactly the 790 groups inferred as rejected.  571 are
  rejected by e34.g, 207 by pattern32.g and 12 by FS_CharacteristicSubgroupTest.
* The lines were copied to `data/stage1b/q469.txt` (sha256-16 0d693e4bb5069222) and `data/stage1b/q9302.txt`
  (3caec41843bfe333) on 26 December at 01:34 UTC.  The output of `scripts/progress.py` is the same before and after
  the copy, apart from its time line.

## Two runners at once (26 December 2026, 01:11 UTC)

`run_all.sh` was stopped at 01:11 UTC during q453 (1698 of its 3229 lines done; the q453 runner itself continues).
From then on two families run at once, both with nice 19 and oom_score_adj 1000: p9 (`run_redo1b.sh p9`, from
01:11:34 UTC) and, after q453, q425 (a shell loop that waits for the q453 runner to end).  The two runners write
different output files, so they do not interfere.

## p9 in two shares (26 December 2026, 02:26 UTC)

At 02:26 UTC the p9 runner here had 969 of the 4017 p9 lines.  Its shell was stopped; the GAP process of its last
chunk was left to finish.  The 3048 indices then left (in the order of `data/stage1b/p9_lost15dec.txt`) were split:
* the first 1000 (`p9_list_here.txt`) run here with `run_redo1b_list.sh` (same code as `run_redo1b.sh`, for an
  explicit list of indices; nice 19, oom_score_adj 1000), output `p9_stage1b_redo.txt` as before;
* the other 2048 (`p9_list_c.txt`, sha256-16 01fdd0692062309a, indices 6833 to 127983) run at helper C with the same
  script, in its own output file.  Its lines are added to `p9_stage1b_redo.txt` when both shares are done.

## q425 at helpers B and C (26 December 2026, 02:40 UTC)

The chain that would have started q425 here after q453 was stopped at 02:40 UTC (q453 then had 2680 of its 3229
lines).  The 2599 q425 reject indices (in the order of `data/stage1b/q425_lost15dec.txt`) are split between helpers B
and C, which each have a free core; both run `run_redo1b_list.sh` with their own output file:
* `q425_list_b.txt`: the first 1300 (301265 to 312860), sha256-16 662e6de99743f21e;
* `q425_list_c.txt`: the other 1299 (312861 to 323375), sha256-16 ed89b2c88a859782.
Their outputs are joined here into `q425_stage1b_redo.txt`.

The sha256-16 of `run_redo1b_list.sh` given to helper C at 02:29 UTC (e98cd518acfcca1e) was that of a draft.  The
committed file, with the time in its first comment line corrected, is 7db04f558951dab8, and C runs that file.

## q453 finished (26 December 2026, 03:39 UTC)

**q453** finished at 03:26:29 UTC: 3229 lines, all reject, for exactly the 3229 groups inferred as rejected.  The
reasons:
* 2584 by FS_CharacteristicSubgroupTest (a characteristic subgroup of S lies in all remaining candidates and is
  characteristic in each);
* 332 by e34.g;
* 313 by pattern32.g.

The lines were copied to `data/stage1b/q453.txt` (sha256-16 7a61d77fca533a66).  The output of `scripts/progress.py` is
the same before and after the copy.

## q425 finished (26 December 2026, 04:02 UTC)

The two shares of q425 ran at the helpers with `run_redo1b_list.sh` (MEM 2g, CHUNK 40), each in a worktree at ed643472:
* share b (helper B, `q425_list_b.txt`, 1300 indices): 02:43:04-03:46:59 UTC, 1300 lines, all reject;
  `q425_stage1b_redo_b.txt`, 429102 bytes, sha256-16 869945efaa444e2a (sent as gzip/base64, checked here);
* share c (helper C, `q425_list_c.txt`, 1299 indices): 02:43:01-03:55:57 UTC, 1299 lines, all reject;
  `q425_stage1b_redo_c.txt`, 462652 bytes, sha256-16 6ed1ccc24d2c1638 (sent as xz/base64 in two parts, checked here).

Each share has exactly one line for each index of its list.  Joined and sorted by index: `q425_stage1b_redo.txt`, 2599
lines, sha256-16 5baef6e97d045e75, for exactly the 2599 groups inferred as rejected (1143 by e34.g, 1456 by
pattern32.g, 0 otherwise).  The lines were copied to `data/stage1b/q425.txt` (5baef6e97d045e75).  The output of
`scripts/progress.py` is the same before and after the copy.

## p9 finished (26 December 2026, 04:54 UTC)

* Share here (`p9_list_here.txt` and the 969 lines before the split): 1969 lines, all reject, in
  `p9_stage1b_redo.txt` before the join.
* Share c (helper C, `p9_list_c.txt`, 2048 indices, `run_redo1b_list.sh` with MEM 2g, CHUNK 40, in a worktree at
  71a9d701): 02:29:27-04:49:35 UTC, 2048 lines, all reject; `p9_stage1b_redo_c.txt`, 675746 bytes, sha256-16
  e91dec2be59b51cd (sent as xz/base64 in four parts, checked here).  Its indices are exactly those of its list.

The two shares have no index in common.  Joined and sorted by index: `p9_stage1b_redo.txt`, 4017 lines, sha256-16
30a290fd025a1fc6, for exactly the 4017 groups inferred as rejected (2337 by e34.g, 1378 by pattern32.g, 302 by
FS_CharacteristicSubgroupTest).  The lines were added to `data/stage1b/p9.txt`, which had the 538 lines of the p9h
groups computed after the stop (no index in common); it now has 4555 lines (sha256-16 4d44010741df5944).  The 433
groups inferred as survivors have no Stage 1b line; their Stage 2 results are in `logs/`.  The output of
`scripts/progress.py` is the same before and after.

So all the reject lines lost in the stop are computed again, for all seven families, and every one is a reject again.
