# Working notes of the campaign (state for a restart of the session)

Environment: 2 cores, 7 GB.  Background jobs are stopped whenever a turn of
the session ends (the machine is suspended), so the jobs only advance while
a turn is kept alive; `sh scripts/resume.sh` restarts whatever is not
running and is safe to call at any time.  GAP: see "Setting up" in
`../order38/README.md` (the wheel passagemath-gap 10.8.13 in /opt/gapenv,
wrapper /usr/local/bin/gap).

## State (update at every milestone)

* The machine is suspended whenever the session is idle (17 Nov 21:48-22:15,
  23:04 - 18 Nov 04:50, 06:39-06:41 UTC); all jobs are resumable,
  `sh scripts/resume.sh` restarts them (do not put the patterns of resume.sh
  into the same shell command: pgrep then finds the calling shell).
* `scripts/campaign.sh` (started by resume.sh) runs everything: Stage 1a
  first pass (`data/stage1a_pass1/part_{1,2}.txt`, two processes), and a
  follower for the survivors found so far: Stage 1b in batch
  (`data/stage1b/part_1.txt`; FS76_Stage1b repeats Stage 1a with the final
  tests, which is the second pass) and Stage 2 with a limit of 30 minutes
  per group (`logs/stage2_<id>_result.log`, `logs/stage2_timeout.txt`).
  `python3 -I scripts/progress.py -v` prints the state;
  `python3 -I scripts/assemble.py` writes data/stage1a.txt, stage1b.txt, stage2.txt.
* Rules added on 18 Nov (all in `scripts/tests5.g`, `scripts/stage1b.g`, with
  proofs in the headers): (N3) sharpened (2-part of N_K(T)), (N5) closures
  inside the image of Aut(E) in GL(E/Phi(E)) (by adjoining conjugates, or from
  the tables when the image is very large), (R7) compatibility of the
  proto-essential subgroups with the 2-elements of Aut(S).  When the rules
  change, the "survive" lines of `data/stage1b/part_1.txt` must be removed
  (and `attempts_1.txt`) so that the batch treats them again; Stage 2
  results stay valid.  `logs/check_rules.txt`: the 17 groups of order 5^4,
  5^5, 5^6 with fusion systems survive Stage 1b with all rules.
* Tables done and checked (`logs/check_tables.txt`): t-closures of GL_n(5),
  n = 2..5, T = 5^2 in GL_4(5), GL_5(5); GL_6(5): the row (5,1) only
  (`data/gl6_types.txt`, `scripts/run_gl6.sh`; 35 minutes).  Other rows of
  GL_6(5) are needed only for the Jordan types of elementary abelian
  proto-essential subgroups of order 5^6 of survivors of Stage 1b: add the
  type to data/gl6_types.txt (a GAP list of all types wanted) and run
  resume.sh.  Stage 2 of a group with such a subgroup must wait for its row.
  First pass: only 23224 and 24936 have such candidates (18 Nov 17:30,
  /tmp/t57/jt6.g): in 23224 t has Jordan type (5,1) (row done); in 24936
  the type is (2,2,2) but that subgroup is the only candidate and normal
  in S (the unique abelian subgroup of index 5), so (R3a) rejects 24936 in
  Stage 1b and no new row is needed.  After the end of Stage 1a: 33964
  (type (4,1,1)), 34046 ((2,2,1,1), rejected by (R5) in Stage 1b) and
  34263 ((3,1,1,1)); the rows (4,1,1) and (3,1,1,1) were requested on
  18 Nov 18:51 (data/gl6_types.txt; resume.sh starts run_gl6.sh again when
  a list of types is not yet in logs/gl6_done.txt).  33964 and 34263 are in
  `logs/stage2_defer.txt` (run_stage2.sh skips them, so the sweep lists them
  in logs/stage2_timeout.txt): when the rows are done, remove them from both
  files and run their Stage 2.
* Validation: 5^3 (3 systems), 5^4 (30), 5^5 (58) agree with Parker-Semeraro
  (signatures).  5^6: the 15 groups with reference systems give the same
  numbers (102 systems); the comparison of the signatures
  (`scripts/compare_ps.g`, needs more than 20 minutes) and Stage 2 of the
  other 79 survivors of Stage 1b of order 5^6 (`scripts/validation56.sh`,
  started by resume.sh when the campaign is finished) are still to do.

* 18 Nov 12:16: the follower is paused (`logs/pause_follower`) until Stage 1a
  has finished: with three sessions sharing two cores Stage 2 got too little
  CPU time and three groups ran into the 30 minute limit (10820, 13414,
  13432; the list `logs/stage2_timeout.txt` was emptied, they are tried
  again).  Their slow step is FS_OutData (the quotient Aut(P) -> Out(P) in a
  permutation model of degree 15600, 5 minutes and more for the subgroups P
  of order 5^6 with class-preserving outer automorphisms); the sweep now
  makes three attempts with different seeds (`FS57_Seed`).  When Stage 1a
  is done the campaign continues by itself with two processes.

* 18 Nov 19:15: Stage 1a (34297 groups, 18:12) and Stage 1b (1129
  survivors of the first pass) are complete: 193 survivors of Stage 1b;
  the Stage 2 sweep (two processes) started at 18:55; row (4,1,1) done
  at 19:13 (9 closures, 14 minutes).

## To do

1. When the campaign has finished: groups in `logs/stage2_timeout.txt`
   (separate runs with more time), INCOMPLETE results, errors of Stage 1b.
2. `python3 -I scripts/assemble.py`, `RESULTS.md` (../order76/scripts/summary.py),
   update `README.md` (rules N5, R7, table route, GL_6(5), results);
   identification of the systems found.
3. Commit and push regularly (branch claude/order57).

## Stage 2: separate runs (18 Nov)

* 13432 needs more than 3 GB (GAP: "reached the pre-set memory limit" in
  TryPcgsPermGroup after the proto-essential subgroups, attempts 2 and 3);
  it is in logs/stage2_timeout.txt and runs separately since 19:40:
  `MEM=4500m SEED=1 timeout 14400 sh scripts/run_stage2.sh 13432`
  (not restarted by resume.sh).  Meanwhile `logs/sweep_nproc` (= 1) limits
  the sweep to one process (remove the file when 13432 is done).
* The sweep now drops duplicate ids (13432 had two "survive" lines) and
  run_stage2.sh keeps the log of the previous attempt (`.run.prev`).
