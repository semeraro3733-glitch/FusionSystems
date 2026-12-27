# Check of `stage9b.g`: Stage 1a and the Stage 1b prefilter of p9 in one GAP process (9 December 2026)

`validation/c3gen/stage9b.g` (`FS39_Run9UnitB`) runs Stage 1a of a p9 unit and, for each survivor, the prefilter of
Stage 1b (`FS39_PreFilter1b` of `scripts/stage1b.g`) in the same GAP process, on the candidates that Stage 1a has
just computed.  Until now these were two steps:

1. `stage9.g` (`FS39_Run9Unit`) in the context of `scripts/stage1a.g`, for Stage 1a;
2. `scripts/helper_follow.sh p9` with `scripts/stage1b2_batch.g`, which computes Stage 1a again for each survivor and
   then runs the prefilter and the rest of Stage 1b.

`run.sh` reruns p9 units 1 (2187#5867, 300 groups) and 3 (2187#5884, 257 groups) with the new runner.  `cmp.py`
compares the result (`out/`) with the results of the two-step runs in `data/stage1a/p9/` and `data/stage1b/p9.txt`.
All fields are compared except the last, which is the time in ms.

## Result (`out/cmp.out`)

| unit | lines (differ) | survive | codes (differ, missing) | prefilter rejections (differ from `data/stage1b/p9.txt`) | kept by the prefilter |
|---|---|---|---|---|---|
| 1 | 300 (0) | 90 | 90 (0, 0) | 90 (0) | 0 |
| 3 | 257 (0) | 32 | 32 (0, 0) | 32 (0) | 0 |

The Stage 1a lines and codes are identical to those of `stage9.g`.  The prefilter rejects exactly the survivors that
the old Stage 1b rejected, for the same reasons.

Times in CPU seconds.  The machine was fully loaded, so the figures are approximate.

| unit | Stage 1a, old | Stage 1a, new | Stage 1b of the survivors, old (batch, Stage 1a again) | prefilter, new | total, old | total, new |
|---|---:|---:|---:|---:|---:|---:|
| 1 | 343 | 389 | 168 | 34 | 510 | 423 |
| 3 | 359 | 385 | 55 | 11 | 414 | 395 |

Over both units the new runner takes 818 s instead of 924 s, about 11% less.  It also leaves the follow loop
with no Stage 1b work for the survivors that the prefilter rejects.

## Use

`validation/c3gen/run9s.sh` uses `stage9b.g` from 9 December 2026 (`PRE1B=1`, the default; `PRE1B=0` gives the old
runner).  The prefilter rejections of a finished unit are written to `data/stage1b/p9_partu<i>of1.txt`, and
`scripts/helper_follow.sh p9` merges that file into `data/stage1b/p9.txt` as one of its part files.  A unit that
was stopped part-way resumes from its partial file under either runner.
