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

* 19 Nov 08:50: Stage 2 146 of 193 done; 30092 exceeded the three attempts
  (listed in logs/stage2_timeout.txt; separate longer run to do).  Systems so
  far on 8 groups (40 systems): the seven groups of maximal class 1287 (5),
  1297, 1321, 1360, 1363, 1374, 1384 (1 each) and 23224 (29; the official
  run agrees with the test run, scripts/compare_signatures.py).
* The rule (R0) of stage1b.g ("Aut(S) is a p-group", (R5) of the addendum)
  is no longer needed: `scripts/check_r0.g` (FS57_UseR0 := false) repeats
  Stage 1b for the 252 groups it rejected; all are rejected by (R6) (185)
  or (R7) (67) (`data/stage1b/r0check.txt`).
* Identification (addendum_v2, now archive/writing/addendum_v2/order57.tex):
  `scripts/maxclass.g` (Blackburn-type presentations of the maximal class
  groups: 1287 = B(5,7;0,0,0,0), 1297 = M', 1321/1360/1363/1374/1384 = M_f,
  f = 0..4), `scripts/identify_23224.g` (`logs/identify_23224.txt`: Q, E,
  strongly closed subgroups (only 1 and S), Out_F(A) up to conjugacy).  On
  23224: 15 realizable (j = 2,3,4,6,10,11,12,16,18,19,20,22,25,27,29; W(A6),
  W(E6), W(D6)-family, G(4,2,6), G(4,1,6) with Q; G(4,1,6)^+ = Alt(30),
  G(4,1,6) = Sym(30) with E), 14 exotic (G(4,4,6) and the 13 systems whose
  Out_F(A) permutes the six lines through Sigma = PGL(2,5) < Sym(6)).

* Workflow (user's request, 19 Nov 09:46): after pushing claude/order57,
  open a PR to claude/magma-fusion-systems-fast-5tza3s and merge it through
  the REST API (`gh api -X PUT repos/semeraro3733-glitch/FusionSystems/pulls/<n>/merge
  -f merge_method=merge`); first merge the default branch into claude/order57
  if the PR is not mergeable (other sessions push to it; PR #20 needed a
  .gitignore resolution).

* 19 Nov 17:10: Stage 2 complete.  181 of the 193 survivors of Stage 1b by
  the algorithm (32953: 107 systems, see the products section of the
  addendum); the other twelve, direct products S = Z_0 x X with Z_0 <> 1
  elementary abelian (33964, 33970, 33971, 34047, 34049, 34057, 34263,
  34265, 34266, 34268, 34270, 34271; the Borel enumeration of 34047 and 34049
  ran > 2 h twice without finishing, 33964 needed > 4.5 GB for its 2639 Borel
  groups), are decided theoretically: Lemma l:centre5 / Proposition
  p:abfactor of order57.tex.  With V = Z(S), W = Z(S) meet Phi(S) < V and
  K_E = O^{5'}(Aut_F(E)): U = V meet (C_E(K_E), E essential) is normal in
  F; the image of Aut_F(S) on V is a 5'-group; every essential E either has
  K_E centralizing V, or a 5'-element d in N_{Aut_F(E)}(Aut_S(E)) extending
  to Aut_F(S) on V ("tame" N_S(E)) with [V,d] <= W and C_V(d) <= C_V(K_E);
  then C_V(<d's>) <> 1 lies in U.  `scripts/abelian_factor.g`
  (`logs/abelian_factor.txt`, "all facts verified: true") checks the four
  kinds of candidates and the closures of the rows (4,1,1), (3,1,1,1) of
  GL_6(5) and the 142 + 71 groups H of GL_5(5) with T = 5^2.  The same check
  fails for most closures of the row (5,1) (as it must: 23224 has systems).
  They are recorded in `data/stage2_theory.txt` (assemble.py adds them to
  data/stage2.txt, progress.py counts them).  `scripts/identify_34049.g`:
  34049 = 5 x UT_3(25).
* CPU time (`scripts/cputime.py`, long runs now counted with their actual
  duration): 58 h (\CPUfive in addendum_v2.tex).

## To do

* 19 Nov 18:24: validation of order 5^6 complete: Stage 2 on all 94
  survivors of Stage 1b (1.1 h): systems exactly on the 15 groups of PS, 102
  systems.  Signatures (`scripts/compare56_full.g`, 18:40): equal for all
  groups of order 5^3, 5^4, 5^5 (full) and 5^6 (full for 72 systems,
  reduced for 30 on 240, 609, 630, 643); the groups of the reference systems
  on 632-634 and 640-642 identified by isomorphism tests.  compare_ps.g:
  automizer orders now via permutations of the elements of E (the groups of
  mappings exceeded 6 GB).  Section 5 of the addendum says exactly this.

## To do

1. Nothing for the classification.  Possible: full signatures for the 30
   reference systems of order 5^6 whose non-abelian automizers are not read
   off (the stored generators of E are not a pc sequence in a known order).
2. Commit and push regularly (branch claude/order57), PR + merge via the API.

## Stage 2: notes (18 Nov)

* 13432 exceeded 3 GB and then 4.5 GB in the quotient Aut(P) -> Out(P) of
  the package for P = UT_3(25) (handle of ../order76/scripts/aut_heisenberg.g).
  Fix (19:55): `FS57_HeisenbergOutData` in stage2.g builds Out(P) from the
  action on the Inn(P)-classes of complements of Z(P) in the 26 abelian
  subgroups of order 5^4 (650 points) and on P/Z(P) - 0 (624 points); 7 s,
  and the closures agree with the earlier run of 13414 (1 closure of
  Out/O_5, 2 of Out(P)).  13414 and 13432 run again in the sweep.
* `logs/sweep_nproc` (if present) limits the number of processes of the
  sweep; the sweep drops duplicate ids (13432 had two "survive" lines);
  run_stage2.sh keeps the log of the previous attempt (`.run.prev`).
* Killing an attempt's `sh -c` (child of xargs) stops xargs from starting
  new groups; kill only the gap process of an attempt.
* 23224 (= C5 wr C5 x C5, abelian A = 5^6 of index 5, row (5,1) with 33
  closures): the coset actions of the package (FS_MaxenoughClosureCandidates)
  took 15 minutes and more than 3 GB, and for Borel subgroups whose
  restriction to A contains scalars every coset is fixed (about 10^5
  candidates).  Fix (stage2.g, 18 Nov 22:50): (1) coset actions in a small
  faithful representation of W = N_{Aut(P)}(T); (2) for a characteristic
  proto-essential P (one class per Borel, and not if P contains N_S(Q) for
  another proto-essential Q) only one fixed coset per orbit of the
  normalizer of Aut_F(S) in Aut(S) (argument in the header).  Regression:
  the 15 groups of order 5^6 with reference systems give the same
  signatures (logs/check_reduction.txt, validation/5_6_reduction/).  A test
  run of 23224 found 29 systems in 16 minutes; the official run started at
  22:50 (`MEM=4g SEED=1 timeout 10800 sh scripts/run_stage2.sh 23224`, not
  restarted by resume.sh; if it is lost, remove nothing, just run it again).
