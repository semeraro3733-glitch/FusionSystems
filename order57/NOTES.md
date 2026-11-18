# Working notes of the campaign (state for a restart of the session)

Environment: 2 cores, 7 GB.  Background jobs are stopped whenever a turn of
the session ends (the machine is suspended), so the jobs only advance while
a turn is kept alive; `sh scripts/resume.sh` restarts whatever is not
running and is safe to call at any time.  GAP: see "Setting up" in
`../order38/README.md` (the wheel passagemath-gap 10.8.13 in /opt/gapenv,
wrapper /usr/local/bin/gap).

## State (update at every milestone)

* The session was suspended twice (17 Nov 21:48-22:15 and 23:04 - 18 Nov
  04:50 UTC); all jobs are resumable, `sh scripts/resume.sh` restarts them.
* `scripts/campaign.sh` (started by resume.sh) runs everything: Stage 1a
  first pass (`data/stage1a_pass1/part_{1,2}.txt`, two processes), and a
  follower for the survivors found so far: Stage 1b in batch
  (`data/stage1b/part_1.txt`; FS76_Stage1b repeats Stage 1a with the final
  tests, which is the second pass) and Stage 2 with a limit of 30 minutes
  per group (`logs/stage2_<id>_result.log`, `logs/stage2_timeout.txt`).
  `python3 -I scripts/progress.py -v` prints the state.
* Tables done and checked (`logs/check_tables.txt`): t-closures of GL_n(5),
  n = 2..5 (`data/gl<n>_c5_table.g`), T = 5^2 in GL_4(5), GL_5(5)
  (`data/gl<n>_5x5_table.g`).  GL_6(5) not done: needed only if a survivor
  of Stage 1b has an elementary abelian proto-essential subgroup of order 5^6.
* Validation: 5^3 (3 systems), 5^4 (30), 5^5 (58) agree with Parker-Semeraro
  (signatures).  5^6 running (`validation/5_6`, reference
  `validation/ps/All5to6.g`: 15 groups, 102 systems); compare with
  `scripts/compare_ps.g` (usage in its header).
* Stage 2 uses closures for all non-abelian proto-essentials with
  |Out_S(P)| = 5 (`scripts/stage2.g`, FS57_NonabelianClosures); for
  |Out_S(P)| = 25 and P = 5^{1+4}_+ the package's generic search is used
  (not yet met).

## To do

1. When the campaign has finished: groups in `logs/stage2_timeout.txt`
   (separate runs with more time), errors of Stage 1b.
2. Assemble `data/stage1a.txt`, `data/stage1b.txt`, `data/stage2.txt`,
   `RESULTS.md`, `README.md`; identification of the systems found (known
   groups: products, Sylow 5-subgroups of groups of Lie type).
3. Commit and push regularly (branch claude/order57).
