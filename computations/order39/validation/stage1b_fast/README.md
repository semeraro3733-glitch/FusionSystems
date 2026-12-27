# Stage 1b in the batch runner: the filters of Stage 2 first, and the shortcuts of Stage 1a (7 December 2026)

After the filters of `scripts/e34.g` (`validation/e34/README.md`), Stage 2 of most survivors takes well under a second.
Stage 1b became the larger part of the follow loops. On the r4c3 sample (55 survivors of Stage 1a) it took 5-6.5 s
per group, against 0.1 s for Stage 2.

## Where Stage 1b spends its time (prof.g, prof.out)
Five r4c3 survivors, timed in the environment of the batch runner (`scripts/stage1b2_batch.g`):

| group | FS38_Cheap | Aut(S) (FS_AutHandle) | ProtoEssentialSubgroups | Stage 1b in all |
|---|---:|---:|---:|---:|
| p306_10 | 2.4 s | 0.5 s | 1.1 s | 4.3 s |
| p306_16 | 1.9 s | 0.5 s | 0.6 s | 3.3 s |
| p3623_18 | 5.0 s | 0.5 s | 13.8 s | 21.1 s |
| p3623_26 | 11.6 s | 0.5 s | 8.3 s | 20.4 s |
| p3623_41 | 7.9 s | 0.4 s | 5.2 s | 13.1 s |

* FS38_Cheap: the candidates of Stage 1a, computed again in Stage 1b with the code of `../order38/scripts/reduce.g`.
  The batch runner computes them once for Stage 1b and Stage 2.
* ProtoEssentialSubgroups: the classes of candidates under Aut(S).
* Aut(S) itself is cheap.

## Two changes
1. **The filters of Stage 2 before Stage 1b** (`FS39_PreFilter1b` in `scripts/stage1b.g`, `FS39_PREFILTER_E34`).
   * Since 18 November, a group of p-class 2 has gone through the filters of Stage 2 (pattern32.g, pclass2_filter.g)
     before Stage 1b. Now a group of p-class > 2 goes through the filters of Stage 2 that need no Aut(S):
     * `FS39_Pattern32Filter`, then `FS39_E34Filter`;
     * each is followed by the rules (R3a) (with the characteristic check), (R3) and (R3'), as in Stage 2.
   * This happens when `scripts/e34.g` is loaded, that is in the batch runner, which reads `scripts/stage2.g`.
     `scripts/stage1b.g` alone does not load it and works as before.
   * A rejected group gets the Stage 1b line `i;reject;|Aut(S)|=not computed;<reason>;;<ms>`, as the groups of
     p-class 2 have since 18 November.
   * Soundness:
     * the filters only drop candidates that cannot be essential (`validation/e34/README.md`, `scripts/pattern32.g`);
     * the rules then act on a list that still contains every essential subgroup up to S-conjugacy, as in Stage 1a.
     * So a rejected group has no saturated fusion system F with O_3(F) = 1. Stage 2 would reject it with the same
       filters before its setup.
   * The filters run on a copy of the Stage 1a record, with new subgroup objects for the candidates. Stage 1b of a
     group they keep therefore sees the candidates without the attributes the filters compute; see the note on
     cached attributes in `validation/e34/README.md`.
2. **Three shortcuts of Stage 1a in the batch runner** (`scripts/stage1b2_batch.g`, `FS39_BATCH_SHORTCUTS`). These are
   `scripts/radical_chains.g`, `scripts/stage1a_shortcuts.g` and `scripts/stage1a_omega.g`, which `scripts/stage1a.g`
   has used since 23 November, 24 November and 7 December. Each was checked to give the same Stage 1a lines
   (`validation/radical_chains/`, `validation/stage1a_shortcuts/`, `validation/r4c3_prof/`). They make FS38_Cheap of the
   batch runner faster without changing the candidates it returns. The caches of Stage 1a (stage1a_cache.g,
   stage1a_keep.g) are not used here.

## Validation
Three sets of groups went through the driver `phase2.g`, which runs Stage 1b and Stage 2 as the batch runner does,
with the logs in a scratch directory:
* the r4c3 sample (`r4c3_in.txt`, 55 survivors of Stage 1a);
* the r4c4 survivor cluster (`r4c4_in.txt`, 18 groups);
* 40 r3c3 survivors (`r3c3_in.txt`, every 70th line of `data/stage1b/r3c3.txt`).

The references are the runs of `validation/e34` with the current defaults (`r4c3_ref.txt`, `r4c4_ref.txt`) and the
production results of r3c3 (`r3c3_ref.txt`). 16 of the r3c3 groups had no Stage 2 result yet (k=NA). The results are
in `results.txt`.

* **Shortcuts alone** (`val_fast.g`, `run.sh`, `*_fast.txt`):
  * all Stage 1b lines (without the time) are the same: r4c3 55 of 55, r4c4 18 of 18, r3c3 40 of 40;
  * all Stage 2 results with a reference are the same (97). The 16 r3c3 groups without one give k = 0.
  * Stage 1b time: r4c3 360 s -> 309 s, r4c4 124 s -> 102 s.
* **Pre-filter and shortcuts** (`prefilter.g` = the function now in `scripts/stage1b.g`; `val_pre.g`, `run_pre.sh`,
  `*_pre.txt`):
  * all 113 groups are rejected by the pre-filter, and every rejection agrees with the reference:
    * r4c3: 35 with k = 0 and 20 rejected by Stage 1b;
    * r4c4: 18 with k = 0;
    * r3c3: 20 with k = 0, 4 rejected by Stage 1b, and the 16 without a reference, which got k = 0 in the run with
      the shortcuts alone.
  * Stage 1b + Stage 2 time:
    * r4c3 365 s -> 123 s;
    * r4c4 127 s -> 35 s;
    * r3c3 505 s -> 49 s. The r3c3 references are production times on the loaded machine, before the filters of
      Stage 2.
* **Groups with known systems** (`check_pre_sys.g`, `pre_sys.out`):
  * the pre-filter keeps all 15 groups of order 3^9 with saturated fusion systems that are stored here.
  * The five groups kept only by the helpers (r3c4.116444, r3c4.124374, r4c4.6980491, r4c4.6981759, r4c4.6984357)
    are to be checked by them.
* **Smoke test of the real runner** (`smoke_r3c3_part.txt`):
  * `scripts/stage1b2_batch.g` with both changes, in a scratch tree, on 8 r3c3 groups;
  * all 8 are rejected by the pre-filter in 0.6-1.3 s each, and all 8 have k = 0 in production.

## Production spot check (7 December 2026, 18:43 UTC; `prod_check/`)
From 18:11 UTC to about 18:35 UTC the r3c3 follow loop rejected 1272 of 1592 groups before Stage 1b. All of these
rejections have the same reason: two candidates of order 729, one C9 x 3^4 with |N_S(P) : P| = 9 (the abelian test of
e34.g) and one elementary abelian 3^6 with |N_S(P) : P| = 27 (the table test). `run_prod.sh` takes 10 of them at random
(`sample_idx.txt`, codes from `work/r3c3/codes_all.txt` in `prod_in.txt`) and runs Stage 1b and Stage 2 with the driver
`phase2.g` in two ways:

| run | settings | Stage 1b | Stage 2 | time |
|---|---|---|---|---|
| A (`prod_A.g`, `out_A.txt`) | pre-filter off, filters of e34.g in Stage 2 on | all 10 survive (the two candidates above) | k = 0 for all 10, 0.2-0.3 s each | 45 s |
| B (`prod_B.g`, `out_B.txt`) | pre-filter and all filters of e34.g off: the path before 7 December | all 10 survive | k = 0 for all 10, 12-22 s each | 219 s |

So each of the 10 rejections agrees with the old path, where the package itself searched the automizer candidates of
both candidates and found none.

## Use
The changes are in `scripts/stage1b.g` and `scripts/stage1b2_batch.g` from 7 December 2026, about 18:10 UTC. The follow
loops (`scripts/helper_follow.sh`, BATCH=1) take them with their next batch.

Because the pre-filter rejects groups before Stage 1b, the number of Stage 1b survivors of a family now depends on when
its groups went through Stage 1b. The final number of groups with systems does not.

For r4c3 the estimate is now about 2-2.5 s per Stage 1a survivor for Stage 1b and Stage 2 together, mostly FS38_Cheap.
That is about 60-70 CPU-hours for about 100 000 survivors, against about 220 CPU-hours for Stage 1a.
