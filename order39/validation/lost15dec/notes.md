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
