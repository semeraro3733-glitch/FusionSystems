# Stage 1b and Stage 2 of many groups in one GAP process (2 December 2026)

In r3c3 the follow loop (`scripts/helper_follow.sh r3c3`) fell behind Stage 1a. Stage 1a of this session's 161 units
gives about 115 survivors per unit, about 1000 an hour with four workers. Stage 1b and Stage 2 needed about 8.5 s and
18 s of wall time per group on the loaded machine, and 80-90% of the survivors of Stage 1a also survive Stage 1b
(4554 survivors of Stage 1a against 1418 Stage 1b results at 15:56 UTC).

## Where the time goes
`prof1b.g`, `prof1b.out` (four survivors of r3c3; CPU time):
* Aut(S) (FS_AutHandle, autpgrp) takes only 30-130 ms;
* Stage 1b spends most of its 3.7-5.3 s in the candidates of Stage 1a, computed again with the reference code of
  ../order38 (FS38_Cheap, 2.0-3.9 s), and in ProtoEssentialSubgroups (0.8-2.2 s);
* Stage 2 runs in a process of its own for each group: GAP with `scripts/stage2.g` takes 3.6 s to start, and
  FS39_Stage2 computes FS38_Cheap a third time (the first time is Stage 1a with `scripts/stage1a.g`).

## The two runners
* `scripts/stage2_batch.g`, FS39_RunStage2Batch( r, c, idxs ): FS39_RunStage2 for each group without a result, in
  one process. Before each group the random sources are reset to their state at the call, which is the state of a
  process started for one group. FS_Options.borelListFile is restored as well. Everything else is reset by
  FS39_Stage2 itself. So each group is computed exactly as in a process of its own; only the start of GAP is saved.
* `scripts/stage1b2_batch.g`, FS39_RunStage1b2Batch( r, c, idxs, file ): for each group, Stage 1b and then, for a
  survivor without a result, Stage 2 on the same group object. FS38_Cheap( S ) is computed once, as the first
  computation on S from the random state of a fresh process (as in a process for Stage 2 alone), and is returned
  again to Stage 1b and Stage 2 during the batch. Before Stage 2 the random sources are reset to their state after
  FS38_Cheap. Aut(S) and the automorphism groups of the candidates are those computed in Stage 1b (FS_AutHandle
  keeps them on the groups), so a few details of a Stage 2 log that depend on their generators could differ from a
  separate run, but the result cannot. The time in the Stage 1b line includes FS38_Cheap. The process reads
  `scripts/stage1b.g` and then `scripts/stage2.g`, so Stage 2 has exactly the definitions of a Stage 2 process. The
  wrappers of stage2.g around ProtoEssentialSubgroups and ProtoEssentialAutomizerCandidates only record results.

## Validation
Each run used a separate tree (`<VAL>`: FS39_DIR set by a file `setup.g` read first; empty `logs`, `data/systems`
and `data/stage1b`; its own family files; everything else linked to order39). The results were compared with the
results of the separate runs in order39 (`cmp_s2b.sh`, `cmp_s1b2.sh`; the time fields are left out).
* `s2b_*` (FS39_RunStage2Batch). The r3c4 batch mixes groups with systems and groups without: r3c4.116444 (3 systems),
  r3c4.124374 (1), 1629681, 1629702 and five groups of u891. All 9 results are the same, including the descriptions
  of the systems. The logs differ only through changes of the code since those runs (the R3a message of 23 November,
  the header of the recomputation runner). Then 40 survivors of r3c3 whose Stage 2 was computed today with the
  current code, among them the three slowest (r3c3.1, r3c3.2, r3c3.82): all 40 results and all 40 logs (without the
  times) are the same. 406 s for the 40 groups in one process.
* `s1b2_*` (FS39_RunStage1b2Batch). r3c4: the 7 groups above, against Stage 1b lines computed by FS39_RunStage1b in
  the same tree (`s1b2_ref1b_r3c4.txt`): the 7 Stage 1b lines (all fields but the time) and the 7 Stage 2 results are
  the same, including the systems of 116444 and 124374. 127 s, against 62 s for Stage 1b alone plus about 157 s for
  Stage 2 in separate processes. r3c3: every 5th Stage 1b line of `data/stage1b/r3c3.txt` (99 groups, 39 rejected
  and 60 kept by Stage 1b). All 99 Stage 1b lines and all 60 Stage 2 results are the same. 477 s in one process,
  against 458 s of Stage 1b, 253 s of Stage 2 and 60 starts of GAP (216 s) in the separate runs. Stage 2 after Stage 1b
  in the same process took 9 s for the 60 groups.

## Use
`scripts/helper_follow.sh` (BATCH=1, the default from 2 December 2026) runs Stage 1b and Stage 2 of the survivors of
Stage 1a with FS39_RunStage1b2Batch:
* in chunks of CHUNK = 40 groups, with W1B workers and part files as in `scripts/run_stage1b_par.sh`;
* each process is stopped after TB = 3600 s;
* a process that writes no line hands its first group to Stage 1b alone (`scripts/stage1b.g`, no time limit), as
  before;
* the survivors of Stage 1b still without a Stage 2 result go to FS39_RunStage2Batch, B2 = 20 groups per process,
  and then one by one as before. These are the groups whose batch was stopped, those that fail, and those whose
  Stage 1b came from the old runner.

BATCH=0 gives the loop as before. The r3c3 follow loop of this session was restarted with BATCH=1 at 16:27 UTC and
with W1B = W2 = 2 at 16:28 UTC (`work/r3c3/follow_workers`, read by `scripts/restart.sh`). At the second restart the
GAP process of the first one was left running for about 45 s. It computed Stage 1b and Stage 2 of r3c3.36376 at the
same time as worker 2 of the new loop. Both Stage 2 runs wrote the same complete log and result (0 systems), and the
second Stage 1b line is dropped when the part files are merged (one line per index).
