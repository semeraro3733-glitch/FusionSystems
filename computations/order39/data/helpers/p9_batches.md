# p9 groups of this session's units computed by helpers (raw lines)

These groups are Stage 1a survivors of units of this session, not of helper units. The local p9 loop could not reach them in time, so they were sent to a helper for Stage 1b and Stage 2. The helper ran them in a separate worktree, with an empty p9 state apart from the given groups, and sent back its Stage 1b file and its result lines as raw lines. They are in no FS39-REPORT. The lines were written here unchanged into `data/stage1b/p9.txt` and `logs/stage2_p9.<index>_result.log`.

## Helper B: 140 groups of u184 (parent 2187#9107) and u187 (2187#9106), 14 December 2026

- **Groups:** 71 Stage 1a survivors of u184 (IDs 118965–120343) and 69 of u187 (IDs 123765–126253). None had a Stage 1b line or a Stage 2 result here.
- **Setup:** a worktree of 56b6a746 (the merge of [semeraro3733-glitch/fusionsystems#494](https://github.com/semeraro3733-glitch/fusionsystems/pull/494)), with the scripts unchanged.
  - The input files were built from the committed `u184`/`u187` Stage 1a files and codes. B checked their sha256 prefixes: Stage 1a lines `887ec4e8a56c35b3`, codes `ea223a40ee928c62`.
  - The run command was `W1B=3 W2=3 sh scripts/helper_follow.sh p9` with the default limits: BATCH 1, CHUNK 40, TB 3600 s, MEM1B2 4g, MEM2 3g, TLIMIT 7200 s.
- **Run:**
  - Stage 1b+2 batches ran 12:32:07–14:23:53 UTC.
  - The Stage 2 step for the 5 groups the batches left (119013, 119021, 123769, 123790, 123808) ran 14:23:53–15:20:59 UTC.
  - The longest Stage 2 run was p9.123790 at 2981.8 s.
- **Returned:**
  - (a) B's `data/stage1b/p9.txt`: 140 lines, 28351 bytes, sha256 `ccfccc8dafc779b3…`. All 140 survive.
  - (b) The 140 result lines: 3740 bytes, sha256 `021612af961e6f40…`. k is 0 for 138 groups and 4 for p9.119950 and p9.119975. None is INCOMPLETE.
  - (c) `logs/stage2_unfinished.txt` is empty.
- **Ingested** at 16:02 UTC on 14 December, after checking the checksums and that every ID is a Stage 1a survivor of u184/u187 here.
  - p9.119950 and p9.119975 were also computed here with seeds 1 and 2 (`validation/p9_9107_sys`).
  - Their result logs and system files here come from the local seed-1 run. They have the same k and descriptions as B's.

## Helper B: 10 heavy groups of u184 (parent 2187#9107) and u188 (2187#9106), 14 December 2026

- **Groups:** p9.118486, 118515, 118528, 118625, 118688 (u184) and p9.127369, 127411, 127430, 128103, 128128 (u188).
  All are Stage 1b survivors here whose local Stage 2 runs did not finish.
- **Setup:** the worktree of the section above.  The Stage 1a lines and codes of the 10 groups were sent as blocks with
  sha256 prefixes, and B checked them.  The run command was `BATCH=0 W2=1 TLIMIT=21600 MEM2=6g sh scripts/helper_follow.sh p9`
  (from 17:21 UTC with `W2=2`).  So Stage 2 had 6 GB and 6 h per group.
- **Returned:** the result lines of the first 8 groups, at 17:35 UTC: 8 lines, 3154 bytes, sha256 `470d275fd6518013…`.
  k is 0 for 7 groups and 10 for p9.118625.  None is INCOMPLETE.
- **Ingested** at 18:45 UTC on 14 December with `scripts/ingest_raw_results.py`.  It checked the checksum, that every ID is
  a Stage 1b survivor here, and that p9.118625 has the same result as here.
  - p9.118625 was verified and identified here before (`validation/p9_118625_sys`).
  - p9.128103 and p9.128128 are still running at B.
  - The last two came at 20:44 UTC: "p9.128103;0;8710863;" and "p9.128128;0;8938538;" (2 lines, 42 bytes,
    sha256 `e7333ff9a6c15229…`).  Both are complete (128103 ended at 19:54 UTC, 128128 at 19:58 UTC; the logs end with
    DONE).  B's container restarted at about 20:40 UTC, after both had ended.  Ingested at 21:12 UTC with
    `scripts/ingest_raw_results.py`.  So the 10 groups are done, and only p9.118625 has systems (k = 10).

## Helper A: finished groups of u34 (parent 2187#6478), u53 (2187#5878) and u61 (2187#6477), 14 December 2026

- **Groups:** the Stage 1b survivors of these units whose Stage 2 A finished in its own tree.  These units are A's, but
  some of their groups were held back for the memory problems of their Borel subgroups, so A sent no S records for them.
  Instead A sent the raw result lines of the finished groups.
- **Returned:** at 19:06 UTC: 156 lines, 2874 bytes, sha256 `35cbb2196a897cca…`, the text of A's
  `logs/stage2_p9.N_result.log` files, sorted by N.  Per unit: u34 50 lines (54 Stage 1b survivors), u53 42 (45),
  u61 64 (79).  k is 0 for all 156 lines, and none is INCOMPLETE.
- **Open at A's count:** 22 groups.  u34: 30641, 30807, 30812, 30813.  u53: 34830, 34831, 34832.  u61: 41326, 41433,
  42107, 42108, 42109, 42110, 42111, 42112, 42153, 42159, 42162, 42300, 42301, 42464, 42465.
  - p9.30641 and p9.30807 run here; 30812-30813, 34830-34832, 42107, 42109-42111, 42153, 42159, 42300, 42301, 42464,
    42465 and 41433 run at A; 41326, 42108, 42112 and 42162 run at helper C.
- **Helper C's p9.42112:** "p9.42112;0;1300389;" (20 bytes with the newline, sha256 `6ae33b268aaa1117…`), complete,
  run 18:41-19:03 UTC from its checkpoint with `scripts/stage2_wq.g`.  So 21 groups of these units are open.
- **Ingested** at 19:06 UTC on 14 December with `scripts/ingest_raw_results.py`.  It checked the checksums, that every
  ID is a Stage 1b survivor here, and that no result log was here before (all 157 lines are new).
- **p9.30641 here:** 0 systems, complete, at 19:25 UTC (`validation/p9_30641/run_hb5.g`, resumed from the checkpoint
  of Borel subgroups 1-8 through `scripts/stage2_wq.g`; `validation/q425_trivial_borel/notes.md`).  Its result log
  `logs/stage2_p9.30641_result.log` was written here at 19:26 UTC.  So 20 groups of these units are open.
- **Helper C's p9.42108:** "p9.42108;0;1151691;" (20 bytes with the newline, sha256 `60c4ecabf498c5f9…`),
  complete, run 19:02-19:22 UTC from scratch with `scripts/stage2_wq.g` at -o 8g (setup 431 s, 5 Borel subgroups,
  peak RSS 1647 MB).  Its result log was written here at 19:35 UTC with `scripts/ingest_raw_results.py`.  So 19
  groups of these units are open: p9.30807 here, 16 at A, and p9.41326 and p9.42162 at C.
- **Helper A's p9.30812:** "p9.30812;0;5161989;" (20 bytes with the newline, sha256 `1670d2d49fd742c0…`), complete,
  sent at 21:07 UTC.  It came from run 1 of A's 4g rerun with `scripts/stage2_wq.g`, 18:45:37-20:12:47 UTC (cpu
  5103 s).  Its result log was written here at 21:12 UTC with `scripts/ingest_raw_results.py`.  So 18 groups of these
  units are open: p9.30807 here, 15 at A, and p9.41326 and p9.42162 at C.
- **Helper A's p9.42107:** "p9.42107;0;2991700;" (20 bytes with the newline, sha256 `a1708e976326a42c…`), complete
  (the log ends with DONE, all 16 Borel subgroups done), sent at 21:46 UTC.  It came from run 1 of A's 4g rerun with
  `scripts/stage2_wq.g`, 20:52:13-21:42:58 UTC, resumed from the checkpoint of 13 December (8 of the 16 Borel
  subgroups).  Its result log was written here at 21:47 UTC with `scripts/ingest_raw_results.py`.  So 17 groups of
  these units are open: p9.30807 here, 14 at A, and p9.41326 and p9.42162 at C.
- **Helper A's p9.41433, p9.42109, p9.42110 and p9.42111** (sent at 21:52, 22:24, 22:33 and 23:11 UTC), each
  complete (the Stage 2 log ends with DONE, all Borel subgroups done, 0 systems in each, no Error in the run file):
  - `p9.41433;0;23929890;` (21 bytes with the newline, sha256 `99ca68ef49626c74…`): A's long run with `-o 4g` and the
    code before `scripts/stage2_wq.g`, 16:15:06-21:49:25 UTC, resumed from the checkpoint of 14 December (2 of the 67
    Borel subgroups); the last one, 67/67 (|Out_F(S)| = 16), took 959865 ms.
  - `p9.42109;0;2331256;` (20 bytes, sha256 `1c017395c71384e5…`): run 1 of A's 4g rerun with `scripts/stage2_wq.g`,
    21:42:58-22:22:17 UTC, resumed from the checkpoint of 13 December (9 of 16 Borel subgroups; setup 380439 ms).
  - `p9.42110;0;1181669;` (20 bytes, sha256 `a87e137db89dafc7…`): run 1 of the same rerun, 22:12:48-22:32:27 UTC,
    from the checkpoint of 13 December (4 of 5 Borel subgroups; setup 605732 ms).
  - `p9.42111;0;2768358;` (20 bytes, sha256 `35797c96132a14ad…`): run 1 of the same rerun, 22:22:17-23:08:58 UTC,
    from the checkpoint of 13 December (8 of 16 Borel subgroups; setup 809728 ms).
  Their result logs were written here at 23:28 UTC with `scripts/ingest_raw_results.py` (checksums matched).  So 13
  groups of these units are open: p9.30807 here; 30813, 34830, 34831, 34832, 42153, 42159, 42300, 42301, 42464 and
  42465 at A; and p9.41326 and p9.42162 at C.
- **Helper A's p9.34831:** "p9.34831;0;13796625;" (21 bytes with the newline, sha256 `fa4713531843fdb5…`), complete
  (the log ends with "# 0 fusion systems (13796625 ms)" and DONE, all 27 Borel subgroups done), sent at 01:19 UTC on
  15 December.  Run 2 of A's long run with `scripts/stage2_wq.g` at -o 4g, restarted after A's outage at 00:14:38 UTC
  from the checkpoint of 23 of the 27 Borel subgroups (setup 1226374 ms; Borel subgroups 24-27: 653753, 435, 611407
  and 1227622 ms).  Borel subgroups 1-12 come from the follow-loop chunk of 13 December (the code before
  `scripts/stage2_wq.g`, -o 3g), 13-15 from run 1 of A's runner v2 (`scripts/stage2_wq.g`; it timed out) and 16-23
  from run 2 before the outage; all 27 have k 0.  The ms of the line is the sum of the 27 Borel times and the last
  setup.  Its result log was written here at 01:23 UTC on 15 December with `scripts/ingest_raw_results.py` (checksum
  matched).  So 12 groups of these units are open: p9.30807 here; 30813, 34830 (its Borel loop split between A, B and
  this session), 34832, 42153, 42159, 42300, 42301, 42464 and 42465 at A; and p9.41326 and p9.42162 at C.
- **25 December 2026 (after the stop of 15-25 December):** p9.30807 has its result here (k = 0).  A restarted its 8
  held groups from scratch at 07:46 UTC (tree `/home/user/fsp9h` at 682ef1cf, `scripts/stage2_wq.g` `3fddd85eba700b2d`,
  -o 4g, up to 3 at a time).  **p9.30813:** "p9.30813;0;4040680;" (20 bytes, sha256-16 `33fd50eaf780172f`, checked),
  finished 08:54:17 UTC, one fresh run (wall 4071 s, peak RSS 3.0 GB), 8 Borel subgroups, all with 0 systems; held in
  `p9a_hold/a_results_0855.txt` and ingested at 08:59 UTC with `scripts/ingest_raw_results.py`.  Its slot now runs
  part x6 of p9.34830 (`validation/borel_split/notes.md`).  **p9.42464:** "p9.42464;0;4200770;" (sha256-16
  `e0e0bb8f9ab51695`, checked), finished 09:01:04 UTC (wall 4237 s, peak RSS 2.0 GB, 8 Borel subgroups, all with
  0 systems); held in `p9a_hold/a_results_0901.txt`, ingested at 09:02 UTC; A then started 34832 in that slot.
  **p9.42301:** "p9.42301;0;4391443;" (sha256-16 `9598d6612f63332c`, checked), finished 09:08:00 UTC (wall 4413 s,
  peak RSS 2.9 GB, 16 Borel subgroups, all with 0 systems); held in `p9a_hold/a_results_0908.txt`, ingested at
  09:09 UTC; A then started 42465.  So 8 groups of these units are open: 34830 (parts), 34832, 42153, 42159, 42300
  and 42465 at A, and p9.41326 and p9.42162 at C.
  **Helper C's p9.41326:** "p9.41326;0;9901226;" (20 bytes with the newline, sha256-16 `a73009bef5168ebd`, checked),
  complete (the Stage 2 log ends with "# 0 fusion systems (9901226 ms) ..." and DONE; all 67 Borel subgroups 0 systems).
  Run from scratch with the tip code (run_wq.g: stage2.g `b0d24335cded0afd`, stage2_wq.g `3fddd85eba700b2d`), -o 8g,
  07:42:07-10:27:38 UTC (9931 s), rc 0, peak RSS 2051 MB.  The ms of the line is the setup (208014) plus the 67 Borel
  times; Borel subgroups by |Out_F(S)|: 1 (1), 2 (15), 4 (35), 8 (15), 16 (1); the longest, 40 (|Out_F(S)| = 4), took
  2201301 ms.  Sent at 10:28 UTC, held in `p9c_hold/c_result_41326_1028.txt`, ingested at 11:23 UTC with
  `scripts/ingest_raw_results.py` (unit u61).  **p9.42162** started at C at 10:27:38 UTC on the same core, from
  scratch, the same way: setup 578800 ms, RSS 1702 MB; 149 Borel subgroups by |Out_F(S)|: 1 (1), 2 (11), 4 (31),
  8 (47), 16 (43), 32 (15), 64 (1).  Borel subgroups 1-14 took 71.8 s in all; Borel 15, where the run of 14 December
  had reached its 8g limit (and a later one the cgroup limit at about 7.6 GB), ended at about 10:57 UTC with 0
  systems in 1113040 ms at 1702 MB (VmHWM), so the wquot5 code passes it at no extra memory.  So 7 groups of these
  units are open: 34830 (parts), 34832, 42153, 42159, 42300 and 42465 at A, and p9.42162 at C.
  **State at A, 12:47 UTC** (A's message): p9.34832 (from 09:01:04 UTC, -o 4g, setup 997837 ms, RSS 1.83 GB) has
  18 of 19 Borel subgroups done, 0 systems, on 19 since 12:36:32 UTC; p9.42465 (from 09:08:00 UTC, setup 1022747 ms,
  RSS 2.81 GB) 17 of 19, 0 systems, on 18 since 12:46:18 UTC.  Their Borel subgroups take up to 35 min (34832:
  2088784 ms for 5; 42465: 2027039 ms for 9).  42300, 42159 and 42153 (all with parent 2187#6477, as p9.42162) have not
  started; A starts them when 34832, 42465 and part x6 end (about 13:00, 13:30-14:00 and 14:50 UTC), from scratch
  with -o 4g.  Their code lines, from A's `data/stage1a/p9/uheld_codes.txt` (sha256-16 of each line with its
  newline, checked here): `42300;2187;6477;16;396384205151137922375098492215018205383719395072` (`1126c3a3bc40e629`),
  `42159;2187;6477;16;23402920178518244077282708869730269839503083414236929` (`22ecc76385e87705`),
  `42153;2187;6477;16;396384205151137919734605743801441105563700440832` (`9b856dea64aae27a`).  If one of them has many
  Borel subgroups (p9.42162 has 149), its top range is split off to parts here (from about 15:30 UTC) and on A's
  fourth core (from about 14:50 UTC) with `validation/borel_split/run_part.g`, as for p9.34830.
  **p9.34832:** "p9.34832;0;14487816;" (21 bytes with the newline, sha256-16 `72034b0585182a03`, checked), complete:
  all 19 Borel subgroups with 0 systems (|Out_F(S)| 1, 2, 4, 8 and 16; the longest, 5, took 2088784 ms), setup
  997837 ms, run 1 at -o 4g, 09:01:04-13:03:34 UTC, peak RSS 1.83 GB (A's message of 13:04 UTC).  Its checkpoint (39
  lines, sha256-16 `347fed14738025cb`) was rebuilt here from the B lines of the message and checked; the B times and
  the setup add up to the ms of the line.  Held in `p9a_hold/a_results_1304.txt` (checkpoint `p9a_hold/
  a_ckpt_34832.txt`) and ingested at 13:06 UTC with `scripts/ingest_raw_results.py` (unit u53).  A started 42300 in
  its slot at 13:03:34 UTC.  At 13:04 UTC 42465 had 18 of 19 Borel subgroups done and part x6 of p9.34830 20 of 24
  (B 120: |Out_F(S)| = 16, 1510124 ms), all with 0 systems.  The 3'-part of |Aut(S)| (the fourth field of the code
  line) is 16 for 42300, 42159 and 42153, so each has at most a few dozen Borel subgroups.
  **p9.42300** (A's message of 13:15 UTC): run 1 from 13:03:34 UTC at -o 4g, setup 565519 ms, RSS 2.17 GB after the
  setup, header "H 27 88799"; |Out_F(S)| of the 27 Borel subgroups: 1 once, 2 seven times, 4 eleven times, 8 seven
  times, 16 once.  Borel subgroups 1-15 took 68-14776 ms each, all with 0 systems (1 skipped by the hyperfocal bound);
  16 (|Out_F(S)| = 4) in a full search from 13:13:30 UTC; 12 left after it, at most about 5 h.  Not split (reply of
  13:20 UTC): at worst the 6 h limit of A's runs costs one resume with a new setup.  A's free core from about 14:50
  UTC takes part w3 of p9.131054 instead (`validation/borel_split/notes.md`).
  **p9.42465:** "p9.42465;0;15583352;" (21 bytes with the newline, sha256-16 `5eef0c571cac9baf`, checked), complete:
  all 19 Borel subgroups with 0 systems (|Out_F(S)| 1, 2 three times, 4 seven times, 8 seven times, 16 once; eleven took
  13-34 min each), setup 1022747 ms, run 1 at -o 4g, 09:08:00-13:29:08 UTC, peak RSS 2.81 GB (A's message of 13:29
  UTC).  Checkpoint (39 lines, sha256-16 `7d8dbd0e1d029fb2`) rebuilt here from the B lines of the message and
  checked; the B times and the setup add up to the ms of the line.  Held in `p9a_hold/a_results_1329.txt` (checkpoint
  `p9a_hold/a_ckpt_42465.txt`) and ingested at 13:30 UTC (unit u61).  A started 42159 in its slot at 13:29:08 UTC.
  Part x6 of p9.34830 had 21 of 24 done at 13:29 UTC (B 126: |Out_F(S)| = 16, 1517941 ms), 0 systems.
  **p9.42159** (A's message of 13:35 UTC): run 1 from 13:29:08 UTC at -o 4g, setup 298921 ms, RSS 0.99 GB after the
  setup, header "H 27 84073"; the same list of |Out_F(S)| as p9.42300 (1 once, 2 seven times, 4 eleven times, 8 seven
  times, 16 once).  Borel subgroups 1-3 with 0 systems (45924, 273 and 138 ms); 4 (|Out_F(S)| = 2) in a full search
  from 13:34:58 UTC.

## Helper C: the 538 Stage 1a survivors of units 188-190 (IDs 128145-135430, parent 2187#9106), from 25 December 2026

- **Why:** the Stage 1b lines and results of this range were lost in the stop of 15-25 December (no publication
  had taken them; `scripts/lost15dec.py` leaves the range out).  C's earlier work on 203 of these groups was lost with
  its container as well; of its results only 19 result lines had reached this session by message (all k = 0).
- **Setup** (C, 07:43 UTC): `validation/c3gen/mk_p9h.py` (sent to C by message), run by C in a worktree at 682ef1cf, gave the same files
  (538 groups; unit file sha256-16 `9ef4492f7672c159`, codes file `c8419616f33377bd`).  Tree `/home/user/fsp9h` at C,
  with only `u188h.txt.gz` and `u188h_codes.txt` in `data/stage1a/p9`, no `data/groups/p9.txt` and no p9 result logs;
  its `scripts/stage2.g` reads `scripts/stage2_wq.g` at the end (stage2_wq.g `3fddd85eba700b2d`).  The loop
  `scripts/helper_follow.sh p9` (BATCH 1, W1B=3 W2=3, CHUNK 40, TB 3600, MEM1B2 4g, MEM2 3g) started at 07:42:07 UTC.
- **Returned so far:** at 08:36 UTC, 67 result lines (IDs 128145-129526), all k = 0, none INCOMPLETE: 67 lines,
  sha256-16 `6aaaa6de6f0edb0a` (checked here), held in `p9h_hold/c_results_0835.txt`.  All 67 IDs are among the 538,
  and none had a result log here.  C reported 133 of the 538 Stage 1b lines done at that time (69 survive).
- **Stage 1b lines:** C sends them in blocks of about 100, in ID order among the lines done and not yet sent; each block is
  checked here (sha256-16 of the lines with a newline after each) and appended to `data/stage1b/p9.txt`, which had no
  lines before (the p9 Stage 1b lines of the other ranges were lost; `data/stage1b/p9_lost15dec.txt` holds the inferred ones).
  - Block 1 (08:39 UTC): 100 lines, IDs 128145-129472 (57 survive, 43 reject), sha256-16 `879b6e272a2fd100` (checked):
    lines 1-100 of `data/stage1b/p9.txt`.  All 56 held results with IDs in this range are survivors; 48 of the 148 IDs of
    the range were not yet done at C.
  - Block 2 (08:47 UTC, sent as `gzip -9nc | base64 -w 0`): 129 lines, IDs 128191-131056 (27 survive, 102 reject),
    35005 bytes, sha256-16 `848fcba632aaeb31` (checked after decoding): lines 101-229 of `data/stage1b/p9.txt`.
  - Block 3 (09:43 UTC, gzip/base64): 109 lines, IDs 128263-131076 (37 survive, 72 reject), 30490 bytes, sha256-16
    `bad1bcf271beb4e3` (checked after decoding; no ID in blocks 1-2, all among the 538): lines 230-338.  So 338 of the
    538 lines are here (121 survive, 217 reject).
- **Results ingested** at 08:49 UTC with `scripts/ingest_raw_results.py` (checksums, form, Stage 1b survivors here, no
  result log before): `p9h_hold/c_results_0835.txt` (67 lines, `6aaaa6de6f0edb0a`) and `p9h_hold/c_results_0847.txt`
  (14 lines, 08:47 UTC, `cb609466ed58b07c`); at 09:45 UTC `p9h_hold/c_results_0943.txt` (34 lines, 09:43 UTC,
  `f2d51e25556e48e8`, every ID a survivor of blocks 1-3).  So 115 groups of the range are done, all with k = 0, none
  INCOMPLETE.  (p9.129611, whose Stage 2 reached 4 GB in the U-test of its setup on 14 December, ended in 111899 ms
  with the current code.)  At 09:43 UTC C had 6 survivors in Stage 2, and p9.41326 at Borel 39 of 67 (0 systems so far).
  Later result lines are held in `p9h_hold/` and ingested the same way once their Stage 1b lines are here.
- **State at 12:43 UTC** (C's message): 345 Stage 1b lines done at C (128 survive, 217 reject; 7 survivors more than
  the 338 lines here: 131075, 131077-131081, 131083), 115 Stage 2 results (all 0 systems, none INCOMPLETE), two
  workers since 11:20:53 UTC.  13 survivors have no result yet: 128146, 131054-131057, 131075-131081, 131083, all on
  the pending list of the run of 15 December; several have many Borel subgroups (131054: 1816, 131075: 746, 131055:
  118).  193 groups of the 538 still need Stage 1b.  Asked C at 12:46 UTC for the state of each of the 13, to take
  131054 (or a range of its Borel subgroups) here.
- **The 13 heavy survivors** (C's message of 12:55 UTC): the checkpoints of C's snapshot of 12:55 UTC are in
  `p9h_hold/c_ckpts_1255.txt` (one block "== p9.ID" a group, 606 lines, sha256-16 `9cbd977859f1f820`, checked); all
  Borel subgroups in them have 0 systems and none is INCOMPLETE.  Done of the total (setup): 128146 14 of 67 (169 s),
  131054 38 of 1816 (436 s), 131055 24 of 118 (474 s), 131056 15 of 78 (2002 s), 131057 none (setup not ended in
  60 min), 131075 93 of 746 (662 s), 131076 31 of 67 (1449 s), 131077 none (setup not ended in 40 min), 131078 26 of
  67 (1402 s), 131079 8 of 16 (879 s), 131080 15 of 238 (1195 s), 131081 13 of 16 (1381 s), 131083 14 of 27 (1964 s).
  Most Borel subgroups take seconds; in most groups one with |Out_F(S)| = 4 (in 128146 one with 2) took 13-34 min.
  The fourth field of the code line is the 3'-part of |Aut(S)| (512 for 131054, 128 for 131075 and 131080, 8-32 for
  the others).  Division (this session's message of 13:04 UTC): 131054 here, in parts w1-w8
  (`validation/borel_split/notes.md`); 131075 held for parts as well; the other 11 at C without a time limit,
  resuming from these checkpoints, one per core as C's cores free up.
  C's message of 13:14 UTC: all 13 have "held" lines in its `logs/stage2_unfinished.txt` (131075 since 13:06:12
  UTC), so the p9h loop (now only Stage 1b of the last 193 groups and Stage 2 of new survivors) runs none of them.
  131083 goes on without a time limit in the batch process that holds its setup (1964 s; E 1-15 of 27 at 13:14 UTC).
  The other 10 wait in a queue in a new worktree at C (at 682ef1cf; their codes checked against unit u188h), one
  run_wq.g run each, -o 8g, no time limit, resuming from the p9h checkpoint; a supervisor starts a run when a core
  and 3.5 GiB are free.  C sends each result line with its checkpoint and the number of Borel subgroups it found in
  the checkpoint at its start (to show that it resumed).
  C's message of 13:37 UTC: **p9.131082** (a new survivor; 4 candidate classes of orders 6561, 2187, 729, 729;
  |Aut(S)| = 167365651248) began its Stage 2 at 13:21:20 UTC in a p9h batch process at -o 4g; after 14 min of setup
  the U-test attempt raised the memory limit from 4 GB to 8 GB, so stage2.g ended the process (as it does since 13
  December when the setup goes over the limit).  No checkpoint.  C holds the group and runs it with -o 10g when x5
  has ended (about 18:30 UTC), ahead of its queue (reply of 13:39 UTC); this session has no room for it before then.
  C's message of 13:50 UTC: a waiter gives x5's core to 131082 as soon as x5 ends; the run is a normal
  FS39_RunStage2( "p9", 0, 131082 ) in C's worktree at 682ef1cf with `validation/borel_split/run_part.g` as the loader
  and FS39_PART set to all Borel subgroups, so it also writes the key file of a part run after its setup (checked by C
  on p9.129418: the same header, B lines and result as its batch run).  C sends the header, setup time, RSS, classes,
  counts of |Out_F(S)| and the key file after the setup, so that parts can be defined at once.  About 7-9 GB are free
  for it beside C's part of 42162 and two p9h workers; its GAP has oom_score_adj 1000 and a guard stops it when less
  than 1 GiB is free.
  The Stage 1b lines of 131082 and 131084 (both survive; 268 bytes, sha256-16 `3faf02b27a5c5db2`, checked; copy in
  `p9h_hold/c_stage1b_1337.txt`) were added to `data/stage1b/p9.txt` (347 lines: 130 survive, 217 reject).
- **Stage 1b lines, block 4** (12:55 UTC, gzip/base64): 7 lines (131075, 131077-131081, 131083; all survive), 857
  bytes, sha256-16 `b566416d1f5d1aff` (checked after decoding; copy `p9h_hold/c_stage1b_1255.txt`): lines 339-345
  of `data/stage1b/p9.txt`, so 345 of the 538 lines are here (128 survive, 217 reject).
- **p9.131084 and C's queue** (C's message of 14:03 UTC): setup of 131084 in its batch process "H 8 6190", 8 Borel
  subgroups, setup 1224795 ms (ended 13:57:15 UTC), VmRSS 1893 MB; |Out_F(S)| = 1, 2, 4, 8 occur 1, 3, 3, 1 times;
  Borel subgroups 1-5 done there, 0 systems each (7070, 138, 12371, 124, 146 ms).  C stopped the batch process at
  14:02:16 UTC (its worker went on with 131501, 131503, ...); left 6, 7 (|Out_F(S)| = 4) and 8 (8).  C's no-limit
  queue: 131081 (3 left), 131084 (3 left), 131079 (8), 131076 (36), 131078 (41), 128146 (53), 131056 (63), 131055
  (94 of 118), 131080 (223 of 238), 131057, 131077; 131082 runs before all of them, when x5 ends.  From 14:03 UTC a
  script at C handles each new slow survivor (held line, place in the queue, setup data, stop of its batch process
  5 min after the setup), and C sends the setup data.
  Reply (14:08 UTC): 131080 is split here into parts u1-u4 (`validation/borel_split/p9_131080/launch_u.sh`) and held
  for this session; 131055 stays in C's queue (one Borel subgroup of 24 heavy so far: 23, |Out_F(S)| = 4, 1904805 ms).
  C's message of 14:09 UTC: 131080 is out of C's queue (held line: at this session, parts u1-u4).  Its checkpoint at
  C has E 1-25, not 1-15: the batch process did 16-25 after the snapshot of 12:55 UTC, before its limit at 13:21 UTC
  (all 0 systems; 16 and 25 took 1192986 and 976442 ms).  The whole checkpoint (51 lines, 576 bytes, sha256-16
  `1745905bf9202624`, checked) is in `p9h_hold/c_ckpt_131080_1318.txt`; launch_u.sh now takes 26-238.  VmRSS of
  C's batch process after the setup of 131080: 1725 MB (-o 4g, not reached).  No times yet for Borel subgroups of
  131055 with |Out_F(S)| of 8 or more; C sends them from its run.
- **Stage 1b lines, block 6** (C's message of 14:28 UTC, gzip/base64): 76 lines, IDs 131501-132898 (17 survive, 59
  reject, 0 errors), 19693 bytes, sha256-16 `7f9b160962112014` (checked after decoding; all among the 538, rebuilt
  here with `validation/c3gen/mk_p9h.py`, unit file `9ef4492f7672c159` as at C; none already here; copy
  `p9h_hold/c_stage1b_1428.txt`): lines 348-423 of `data/stage1b/p9.txt`, so 423 of the 538 lines are here (147
  survive, 276 reject).  C's state at 14:28 UTC: 131083 at E 20 of 27, 42162 at E 43, x5 at B 19 of 23.
- **Results ingested** at 14:53 UTC with `scripts/ingest_raw_results.py`: `p9h_hold/c_results_1428.txt` (16 lines,
  300 bytes, `ae8b03569bafb648`, C's message of 14:28 UTC) and `p9h_hold/c_results_1447.txt` (p9.132898, C's message
  of 14:49 UTC, `1e84961ef3aa36c4`), all with k = 0, none INCOMPLETE; they are the 17 survivors of block 6.
  p9.132898 ("H 5 2458", setup 660446 ms, VmRSS 2290 MB, |Out_F(S)| 1, 2, 4 occurring 1, 3, 1 times) was flagged as
  slow at 14:43 UTC and finished in its batch at 14:47:55 UTC (1174328 ms, the longest Stage 2 of a finished group of
  the range); p9.132896 took 740106 ms.  So 132 groups of the range are done at C, all with k = 0.  C's Stage 1b is
  at 424 of 538 (worker 2 alone; worker 1 on 131083, E 21 of 27); C's no-limit queue: 131081, 131084, 131079,
  131076, 131078, 128146, 131056, 131055, 131057, 131077.
- **Block 7 and p9.132900** (C's message of 15:06 UTC, read here at 15:35 UTC after the restart of this session's
  container): Stage 1b block 7, 2 lines (132900 and 133077, both survive), 288 bytes, sha256-16 `5e83ab2b677a4922`
  (checked; both among the 538 and new; `p9h_hold/c_stage1b_1506.txt`): 425 of the 538 lines are here.
  `p9.132900;0;1070988;` (sha256-16 `79e0f1e1d49e350d`, `p9h_hold/c_results_1506.txt`, ingested at 15:36 UTC; "H 2
  394", setup 696082 ms, VmRSS 2290 MB, both Borel subgroups complete): 133 results of the range at C, all k = 0.
  133077 in Stage 2 at C.
- **p9.42153 at A** (A's message of 15:07 UTC): run 1 from 14:57:59 UTC at -o 4g, setup 417876 ms, "H 67 609069",
  RSS 2.73 GB after the setup; 5 candidates (orders 6561 and four of 729; e34.g excludes the elementary abelian
  ones), 2 Aut(S)-classes of proto-essential subgroups (orders 6561, 729); |Out_F(S)| = 1 once, 2 15 times, 4 35, 8 15,
  16 once; Borel subgroups 1-16 with 0 systems by 15:07 UTC.  At 15:07 UTC 42300 had 20 of 27 and 42159 13 of 27 done,
  all with 0 systems.
- **Blocks 8-10 and 20 results** (C's messages of 15:47, 16:21 and 16:33 UTC, read here at 16:57 UTC): Stage 1b block 8
  (4 lines, 133079, 133153, 133155, 133157, all survive; 533 bytes, sha256-16 `478c21ad0cfeed19`), block 9 (5 lines:
  131484 reject; 131502, 131504, 133289, 133291 survive; 911 bytes, `9c9072dc352609fb`) and block 10 (73 lines, IDs
  131554-133313, 15 survive, 58 reject; 19611 bytes, `eb830a033fa684f2`), all checked after decoding, all among the 538
  (`mk_p9h.py`, unit file `9ef4492f7672c159`) and new; copies `p9h_hold/c_stage1b_1547.txt`, `_1621.txt`, `_1633.txt`:
  lines 426-507 of `data/stage1b/p9.txt`, so 507 of the 538 lines are here.  Results, ingested at 17:00 UTC with
  `scripts/ingest_raw_results.py`, all k = 0, none INCOMPLETE: `p9h_hold/c_results_1547.txt` (133079, 133153;
  `4976da77ae4603c5`), `c_results_1621.txt` (131083, 131502, 131504, 133157, 133289; `1a7997dee1f24ab9`) and
  `c_results_1633.txt` (13 groups 131600-131836; `e9734c0fea66f8ee`): 153 results of the range at C, all k = 0.
  p9.131083: 27 Borel subgroups, "H 27 84073", setup 1964063 ms, Borels 12188868 ms (11 took 712-1699 s); checkpoint
  55 lines, 660 bytes, `c03fbf8e89ae90b3` (`p9h_hold/c_ckpt_131083_1621.txt`).  133079 ("H 16 29118", setup 452 s,
  VmRSS 1733 MB) and 133157 ("H 5 2458") finished in their batches after being flagged.
- **Held at C** (messages of 16:33 and 16:45 UTC): p9.131082 runs alone with all its Borel subgroups at -o 10g from
  16:29:03 UTC (setup done 16:43:41 UTC, "H 27 84073" as 131083, VmHWM 4208 MB; key file 788 bytes,
  `fe76df628c1325f4`; expected end about 20:05 UTC).  133155, 133291 and 133293 reached the 4g limit of their batch
  processes in the U-test attempt of the setup; they go to the end of C's queue with -o 8g in fresh processes (14
  groups in the queue).
- **p9.42300** (helper A, message of 16:55 UTC): `p9.42300;0;13789234;` (21 bytes, `c8ce15f83a9354ce`, checked;
  `p9a_hold/a_results_1655.txt`, ingested at 17:00 UTC).  Checkpoint rebuilt here from A's 27 B lines with their E
  lines: 55 lines, 667 bytes, `eb3c1bd7cccbfa59` as at A (`p9a_hold/a_ckpt_42300.txt`); "H 27 88799", 0 systems in
  all 27; setup 565519 ms.  A's message of 16:11 UTC: none of its 8 held groups (42300, 42159, 42153, 30813, 42464,
  42301, 34832, 42465) has a class of order 2187 or a "too large for the enumeration" line.
- **Block 11 and 15 results** (C's message of 18:04 UTC, read here at 18:18 UTC): Stage 1b block 11 (17 lines,
  IDs 132895-135423, all survive; 2792 bytes, sha256-16 `7ce3a6a099ac6192`, checked after decoding; all among the 538
  of `mk_p9h.py` (unit file `9ef4492f7672c159`) and new; copy `p9h_hold/c_stage1b_1804.txt`): lines 508-524 of
  `data/stage1b/p9.txt`, so 524 of the 538 lines are here.  The 14 left are all in C's worker 1 chunk: 133158, 133290,
  133292, 133312, 133314, 133316, 133367, 133369, 133371, 135395, 135409, 135411, 135422, 135430.  Results (15 lines,
  299 bytes, `a7e5136cdc0ffec1`, `p9h_hold/c_results_1804.txt`), ingested with `scripts/ingest_raw_results.py`, all
  k = 0, none INCOMPLETE: 132895, 132897, 133076, 133078, 133080, 133154, 133313, 133315, 133368, 133370, 135394,
  135408, 135410, 135421, 135423 (168 results of the range at C).  Held at C since 17:10 UTC: 133366 (stopped by C's
  memory guard for 131082 at 17:01 UTC, in its setup) and 132899 (4g limit in the U-test attempt); both go to the end
  of C's queue at -o 8g, which now has 16 groups.  133156 was in its Stage 2 setup in a batch at 18:01 UTC.
- **p9.42159** (helper A, messages of 18:08 and 18:15 UTC): `p9.42159;0;16660529;` (21 bytes, `7e6d7e942c535d8f`,
  checked; `p9a_hold/a_results_1808.txt`, ingested at 18:19 UTC).  Run 1 at -o 4g from 13:29:08 UTC, ended 18:08:19
  UTC, peak RSS 1036532 kB.  Checkpoint rebuilt here from A's 27 B lines with their E lines: 55 lines, 677 bytes,
  `44df878e7a43408c` as at A (`p9a_hold/a_ckpt_42159.txt`); "H 27 84073", 0 systems in all 27, setup 298921 ms, the
  B times add up to 16361608 ms.  Log rebuilt from A's message: 34 lines, 1974 bytes, `4d95f36c1b761625` as at A
  (`p9a_hold/a_log_42159.txt`).
- **p9.131054, parts e1-e4** (`validation/borel_split/p9_131054/launch_e.sh`, cache `cands_cache.g` with sha256-16
  `d1a5cba5bef11acd`, published in PR 596 at 7e37f81b):
  - e1 here from 17:52:08 UTC;
  - e2 at helper A from 18:14:45 UTC (`/home/user/fsp9e`, a git archive of 7e37f81b);
  - e3 at helper B from 18:14:30 UTC (worktree `/home/user/fse` at 7e37f81b);
  - e4 at helper C, started by a waiter when p9.131082 ends (about 20:15 UTC).
  The helpers checked the sha256-16 of e7gen.g, e7hook.g, launch_e.sh, run_part.g and the cache before the start.
- **p9.133077** (helper C, message of 18:22 UTC): `p9.133077;0;830493;` (20 bytes, `dddbb3d9f544bb01`, checked;
  `p9h_hold/c_results_1822.txt`, ingested at 18:41 UTC): 16 Borel subgroups, 0 systems, setup 752 s, VmHWM 860 MB
  (its batch process had reached its 3600 s limit in the setup at about 15:10 UTC).  133156 joined C's queue as a
  memory case (its batch reached the 3600 s limit in the setup at about 18:06 UTC).  C's waiter for part e4 of
  p9.131054 is armed since 18:21:18 UTC (worktree `/home/user/fse4` at 7e37f81b, the five sha256-16 checked).
- **p9.131054, setups of e2 and e3** (A at 18:35 UTC, B at 18:32 UTC): both "H 1816 642961271", the counts 3, 467 and
  311, key file 62486 bytes `6582fb2445ce64df` (the same as e1, and for A also as its stopped part w3), RSS after the
  setup 5470784 kB (e2) and 5478048 kB (e3); setups 1185232 ms (e2) and 1009788 ms (e3).  A's list of |Out_F(S)|
  over the 1816 Borel subgroups: 1 once, 2 17 times, 4 87, 8 238, 16 420, 32 472, 64 370, 128 179, 256 31, 512 once.
- **p9.131081** (helper C, message of 19:28 UTC): `p9.131081;0;5914365;` (21 bytes, `ec8fb56bcfb42949`, checked;
  `p9h_hold/c_results_1928.txt`, ingested at 20:05 UTC): 16 Borel subgroups, 0 systems; the queue run from its 13 E
  lines (setup 855 s, VmHWM 4161 MB in a fresh process; Borel 14 took 2162 s, 16 took 929 s).  170 results of the range
  at C.  C's queue run of 131084 started at 19:27 UTC from its 5 E lines ("H 8 6190").  C's batch: 133292, 133312,
  133314 and 133316 were stopped by C's memory guard (for 131081/131082) in their setups at about 1.65-1.72 GB; all
  four have the candidates [ 6561, 729, 729, 729 ] after e34, like 133291 and 133293, and are held for C's queue as
  memory cases.  Stage 1b at C: 531 of 538 (left: 133367 in its setup, 133369, 133371, 135395, 135409, 135411,
  135422, 135430).  C's Borels 1-90 of p9.42162: E 1-60 done at 19:37 UTC, 0 systems (mean 1005 s for 41-60; stop at
  E 90 expected about 02:00-04:00 UTC 26 December).
- **p9.42162, parts y4 and y5** (helper B, messages of 19:34 and 18:54 UTC): both complete, 10 Borel subgroups each,
  0 systems ("#PART p9.42162 part y4: 0 systems in its Borel subgroups, incomplete false, 19910243 ms"; y5 15827477
  ms).  Checkpoints decoded and checked: `stage2_p9.42162_party4_ckpt.txt` 332 bytes `ce863f704591c88b`,
  `party5_ckpt.txt` 334 bytes `b17ab90f1f821794` (in `validation/borel_split/p9_42162/`); key file 7d7a8281d493b313
  as before.  So y1-y5 are complete; y6 runs here and C's 1-90 at C.
- **p9.131075, part v1** (helper B, messages of 19:03 and 19:45 UTC): the setup stopped at the memory limit in the
  U-test attempt (the whole setup with the U-test hook), at -o 3500m (19:01 UTC) and at -o 4g (19:41 UTC), in the
  flag closures of the class of order 6561; no header, no key file.  B measured two waves of memory in that setup
  (the first to about 1.78 million kB, as in u4 of p9.131080, then a second past 3.5 million kB) and looks for its
  step with the progress lines of `scripts/flag_closures.g`.  No v part runs until then.  B's test with
  FS39_FLAG_CLASS_MAXBYTES = 300000000 stopped at the same step (withdrawn, message of 19:58 UTC).
- **p9.131080, part u4 cut** (reply of 20:06 UTC to B's offer of 19:03/19:58 UTC): u4 runs up to Borel 161; new
  parts u4b (165-201) and u4c (205-237) at B with -o 3500m (header H 238 9152939, key file 3a4d27b647c1101e to be
  checked).  u4 at 19:42 UTC: 24 of 53 done, 0 systems.
- **Block 12 and 11 results** (helper C, message of 20:19 UTC, read here at 20:39 UTC): Stage 1b block 12 (14 lines,
  IDs 133158-135430, all survive; 2262 bytes, sha256-16 `4441092d77d5d874`, checked after decoding; all among the 538
  of `mk_p9h.py` (unit file `9ef4492f7672c159`) and new; copy `p9h_hold/c_stage1b_2019.txt`): lines 525-538 of
  `data/stage1b/p9.txt`.  **Stage 1b of the 538 p9h groups is complete** (203 survivors at C, 0 errors).  Results (11
  lines, 218 bytes, `c2dbf78acf0bb910`, `p9h_hold/c_results_2019.txt`), ingested, all k = 0, none INCOMPLETE:
  131082 (27 Borel subgroups, -o 10g, setup 868 s, peak RSS 4208 MB; ended 20:18:09 UTC), 133158, 133290, 133367,
  133369, 133371, 135395, 135409, 135411, 135422, 135430 (181 results of the range at C).  Checkpoint of 131082
  ("H 27 84073", 27 B lines, 0 systems): 55 lines, 662 bytes, `1cf660eedec53254` (`p9h_hold/c_ckpt_131082_2019.txt`).
  `scripts/open_stage2.py p9` at 20:40 UTC: 24 groups without a Stage 2 result (42153 at A; 42162 split; 131054,
  131075, 131080 split; 131084 and a queue of 18 at C: 131079 131076 131078 128146 131056 131055 131057 131077 133155
  133291 133293 133366 132899 133156 133292 133312 133314 133316).
- **p9.131054, part e4** (helper C, message of 20:37 UTC): started 20:18:09 UTC (worktree at 7e37f81b, -o 6g),
  "#PART H 1816 642961271", the counts 3, 467 and 311 (e7gen.g 21853 ms), key file 62486 bytes `6582fb2445ce64df`
  (1817 lines, byte for byte w1's), VmHWM after the setup 5474956 kB, setup 1020318 ms.
- **small_complements.g** (helper B, messages of 20:42 and 20:54 UTC): the memory of the e and v setups, about
  2.0-2.1 million kB instead of 5.5 (validation/small_complements/notes.md).  Also from B: p9.131080 u4 26 of 53, u4b
  5 of 10 (header H 238 9152939, keys 3a4d27b647c1101e, RSS 1829556 kB), u4c 1 of 9 (same header and keys; paused
  20:31:59-20:53:20 UTC for B's test), and e3 of p9.131054 32 of 227; all B lines with 0 systems.
- **Helper A** (message of 20:59 UTC): p9.42153 ended its first 6-h run at 20:58:00 UTC with E 0-59 (peak RSS 2725608
  kB, -o 4g) and was restarted by hand from its checkpoint at 20:58:18 UTC (until 02:58:18 UTC on 26 Dec at the
  latest); left: B 60-67.  e2 of p9.131054 24 of 227 (B 10 took 2392292 ms); u2 and u3 of p9.131080 30 and 26 of 53;
  all with 0 systems.
- **Helper C** (message of 20:43 UTC): no Out(P) of degree above 6558 in C's runs since the morning (degrees 3240,
  2916, 972 and 731 after outdata_smaller.g), so small_complements.g does not act there.  p9.131076 runs at C
  (setup done 20:39:00 UTC, 67 Borel subgroups, VmHWM 1822 MB); p9.131079 waits for about 6 GB of free memory.
- **p9.131084** (helper C, message of 21:17 UTC): 0 systems, complete (queue run without a time limit, ended 21:16:49
  UTC; setup 3708826 ms; Borel subgroups 6, 7, 8 took 1601509, 602938 and 618347 ms; peak RSS 1821 MB).  Line
  "p9.131084;0;6551469;" (21 bytes, `8ddf4f70d7ec902a`, `p9h_hold/c_results_2117.txt`), ingested; checkpoint
  "H 8 6190", 8 B lines with 0 systems (186 bytes, `1a026bbe2b96b653`, `p9h_hold/c_ckpt_131084_2117.txt`).  182 results
  of the range at C.  `open_stage2.py p9` at 21:38 UTC: 23 groups open.  C's runner then took p9.131078 (H 67 609069,
  26 E lines); p9.131079 (about 4.4 GB) waits for the room that the restart of e4 with small_complements.g frees.
- **Restarts with small_complements.g** (A at 21:22, C at 21:17 UTC): A and C each run a script that stops e2 or e4
  right after its next E line (SIGSTOP, check of the last line, SIGKILL).  It then starts launch_ec.sh in the same
  tree (files of c4831468 checked: e7b8ccc0c5820409, 5005261c5b0d8bdf, 8beb113dbeccd370).  A's scripts then start e7
  after p9.42153 and v2/v3 after u2/u3, each with at least 3 GiB headroom.  At 21:21 UTC: 42153 E 59 of 67; u2 31 and
  u3 29 of 53; e2 24 of 227; all 0 systems.
- **Memory of p9.131078** (helper C, 21:38 UTC): its queue run (Stage 1a orders [ 6561, 729, 729, 729 ], H 67 609069)
  reached VmHWM 5674 MB in the setup (RSS from 1.1 to 5.4 GB between 21:22:22 and 21:25:23 UTC, as in the first
  setup of e4), while p9.131076 with the same header needed 1822 MB.  C's queue tree (682ef1cf) does not read
  small_complements.g.
- **Helper B, 22:16 UTC**: the time of the slow Borel subgroups (99.5 percent of B's Borel time in p9.131080 and e3)
  lies in FS_BorelCompatibleCandidates for the classes of order 729 (311 candidates, not maxenough): about 9000
  conjugacy tests per class and Borel subgroup, nearly all negative.  B's proposal `validation/q425_trivial_borel/
  wquot6.g` (8aacfafc208340b5, from wquot5.g by make_wquot6.py) adds two steps: a necessary condition of
  FS_CoreCompatible on the largest Inn(S)- and Aut_F(S)-invariant subgroup X0 of Core_S(P), and a membership test in
  the orbit of the image of Aut_B(P) in W/O_p(W).  B's full test t6u of p9.131080 (small_complements.g and wquot6.g,
  -o 2500m) took 777 s for all 238 Borel subgroups, with the header "H 238 9152939", the key file 3a4d27b647c1101e, 0
  systems, not INCOMPLETE; all 100 of its B lines with a reference (C 1-25, u1, u4, u4b, u4c) agree except for the
  times.  Full tests of p9.131075 (t6v) and p9.131054 (t6e) run at B.  Under review here; not used yet.
  e3 resumed with launch_ec.sh at B: stopped at 21:21:18 UTC after E 267, started at 21:21:32 UTC, "(34 already in
  its checkpoint)", key file 6582fb2445ce64df, RSS 2003636 kB.  New B lines (0 systems): u4 133; u4b 185; u4c 209;
  e3 259, 267, 275.

### 25 December, 23:00-23:50 UTC: p9.42153 and p9.131076 done; wquot6.g accepted

* Helper A (23:05): **p9.42153: 0 systems** (`p9.42153;0;28393830;`, result log 21 bytes, `77201fb4ced96805`).
  * The hand run at -o 4g started 20:58:18 from run 1's checkpoint (E 0-59), with RSS 2853368 kB at 22:25.
  * The checkpoint here was rebuilt from A's 67 B lines: 1705 bytes, `7b1e4d78389fd377` as at A
    (`p9h_hold/a_ckpt_42153_2305.txt`).  Its B ms add up to 27906030; with the setup of run 2 (487800 ms) that is
    the time of the result line.
  * Ingested from `p9h_hold/a_results_2305.txt`.  All 8 groups held by A are done, all with 0 systems.
* Helper A (23:20): part e7 of p9.131054 started 23:03:38 (Borel subgroups 7, 15, ..., 1815).
  * Setup check: "H 1816 642961271", key file `6582fb2445ce64df`, 3/467/311 classes, small_complements.g line, setup
    895041 ms, VmHWM 2000460 kB.
  * New lines, all 0 systems: u2 151-175, u3 144-184, e2 210-266, e7 7, 15, 23.
* Helper C (23:12): **p9.131076: 0 systems** (`p9.131076;0;12139260;`, 22 bytes, `cf41677426d5348b`; old runner, peak
  RSS 1822 MB).
  * Checkpoint: 1644 bytes, `625867dff4a03a10`, in `p9h_hold/c_ckpt_131076_2312.txt`.
  * Ingested from `p9h_hold/c_results_2312.txt`.
  * C's runner r3sc (with small_complements.g) started p9.131079 at 23:12:05 (8 E lines in its checkpoint).
  * 131078 at E 60 of 67, e4 at 21 E lines, 42162 at 79 E lines.
* Helper B (22:59, 23:02): t6v (p9.131075, all 746 Borel subgroups with wquot6.g) complete with 0 systems.
  * Checkpoint 21143 bytes, `16f7816ef7bca8fb` (one character of the base64 text corrected as B said), in
    `wq6_hold/b_t6v_ckpt_131075.txt`.
  * t6e at 901 of 1816; the nine groups of test_wq5.g as recorded; test_wq6m.g running (validation/wquot6/notes.md).
  * Old parts at B: e3 stopped 22:47:29 after E 283, u4b 22:54:02 after E 189, u4 after its next E line.  u4c was
    ended at 22:41:23 by B's memory guard; its checkpoint still ends with E 209.
  * New lines, all 0 systems: `B 137 16 2,2,2 0 0` (u4), `B 189 32 2,2,2,2 0 0` (u4b), `B 283 8 2,2 0 0` (e3).
* Here (23:49): the parts u1 (p9.131080), e1, e5 and e6 (p9.131054) stop after their next E lines (stop_after_e.sh).
  * u1's core then runs the final run of p9.131080, e5's the final run of p9.131075 (final_x.sh, joined checkpoints of
    validation/wquot6).
  * e1's and e6's cores run p9.133155 and p9.133292 with validation/wquot6/run_whole.sh.
  * The chain that would have started part v1 of p9.131075 after u1 was stopped at 23:48.

### 26 December, 00:00-01:15 UTC: 13 more groups with 0 systems; the old parts are stopped

* Results (all complete, 0 systems):
  * Here, with `validation/wquot6/run_whole.sh` (`wquot6.g` and `small_complements.g`): p9.133155, p9.133292,
    p9.133293, p9.133312, p9.133314, p9.133316, p9.133366, p9.133291 and p9.133156.  Final runs here (joined
    checkpoints, `final_x.sh`): p9.131075 (746 of 746 in the checkpoint) and p9.131080 (238 of 238).
  * Helper C: **p9.131078** (`p9.131078;0;12237168;`, `b547206e4c0d5d54`; old runner; checkpoint 1650 bytes,
    `bdf44307f7199a70`, `p9h_hold/c_ckpt_131078_0014.txt`) and **p9.132899** (`p9.132899;0;656657;`,
    `3169f18786d7228b`; checkpoint `wq6_hold/c_ckpt_132899.txt`, `be7fde4a51df2fd3`).  Ingested from
    `p9h_hold/c_results_0014.txt` and `p9h_hold/c_results_0036.txt`.
* Groups run twice because messages crossed: p9.133291 (A and here), p9.133156, p9.133312 and p9.133316 (C and
  here).  In each pair the two checkpoints have the same H, B and E lines apart from the times
  (`wq6_hold/a_ckpt_133291.txt` `c766d21098385bf0`, `c_ckpt_133156.txt` `ecc1fb27a63d0749`, `c_ckpt_133312.txt`
  `08f0f8efbf58fe09`, `c_ckpt_133316.txt` `4985a79a340d14d6`); the result logs are those of the runs here.
* p9.131055: helper B's run (from 00:30:52 UTC) gives the result; the run started here at 01:03:19 was stopped in its
  setup at 01:08:53 (no checkpoint).
* Old parts, all stopped right after an E line, all blocks 0 systems (`wq6_hold/`):
  * p9.131054: e2 (A, `a_ckpt_131054_e2.txt`, 40 blocks, `e536bf733456a010`), e3 (B, `b_ckpt_131054_e3.txt`, 36
    blocks, `fd11e3585009e870`), e4 (C, `c_ckpt_131054_e4.txt`, 27 blocks, `516b88a51250f476`), e7 (A,
    `a_ckpt_131054_e7.txt`, 16 blocks, `0de87fd0587d41a9`); e1, e5 and e6 here.
  * p9.131080: u2 (A, `a_ckpt_131080_u2.txt`, 40 blocks, `057fceabe7cc8c07`) and u3 (A, `a_ckpt_131080_u3.txt`, 41
    blocks, `98d31769c659b07b`); A checked all 81 B lines against B's whole run t6u: equal.
* p9.42162: helper C's normal run stopped after E 90 (checkpoint 2296 bytes, `398d5e36df831fde`,
  `wq6_hold/c_ckpt_42162_1to90.txt`; Borel subgroups 1-90, 0 systems).  Joined with the parts y1-y6:
  `validation/borel_split/p9_42162/joined.txt` (149 of 149 blocks, 0 systems, `294aa3cfd4ad66cd`); final run here
  from 01:10:32 UTC.

### 26 December, 01:15-01:45 UTC: splits of p9.128146 and p9.131057; setups of p9.131077 and p9.131079

* Helper B (01:12): p9.128146 (whole run since 23:53:53, setup 133394 ms, 67 Borel subgroups): B 1-19 all 0 systems
  (Borel 8 took 1087 s, 15 took 791 s); Borel 20 (|Out_F(S)| = 4, 2 B-classes [ 6561, 2187 ]) since 00:45:04.
* Helper A (01:15, 01:34): p9.131057 (whole run since 23:55:53; setup 2038141 ms, of which FS39_FlagClosures
  1342895 ms; H 34 151384; VmHWM 2438640 kB): B 1-10 all 0 systems (Borel 8 took 1663184 ms, Borel 9 1925097 ms).
  Parts a1 and a2 started at 01:28:52 and 01:28:57 UTC (`launch_part.sh` checked by A, a95dffce906c8ed1); the main
  run stops right after E 17.
* Helper A (01:34): **p9.131077**: setup 4209330 ms (FS39_FlagClosures 3585991 ms: 3 closures of Out(P)/O_3 of orders
  [ 3, 24, 120 ], 2 closures of Out(P)); 16 Borel subgroups, H 16 29118; B 1-8 all 0 systems; Borel 9 since 01:22:21.
* Helper C (01:41): **p9.131079** restarted at 00:34:23 (small_complements.g and wquot6.g, from its 8 E lines): setup
  3300675 ms (FS39_FlagClosures 2986825 ms); "16 Borel subgroups, 8 of them in the checkpoint" (H 16 29118); Borel 9
  since 01:29:24.  C's timing of the slow step: in FS_DedupConjugates, 47 RepresentativeAction calls (the 48 lifts of
  one closure, all conjugate) under C_Out(P)(t), a permutation group on 58320 points, at 3.5-345 s each (mean 60 s).
  small_complements.g does not change this.
* Neither p9.131077 nor p9.131079 is split: a part would repeat the setup of 55-70 minutes.

### 26 December, 01:45-02:05 UTC: t6e received; final run of p9.131054; split of p9.131055

* Helper B (01:46): **t6e** (the whole run of p9.131054 with wquot6.g) ended at its -o 6g limit in the last Borel
  subgroup (1816, |Out_F(S)| = 512).  VmHWM was 6246656 kB; the memory grew from 2.8 GB after the setup over the
  Borel loop.
  * Checkpoint: 54884 bytes, sha256-16 `b810b4a59813d121`, in `wq6_hold/b_t6e_ckpt_131054.txt`.  H 1816 642961271,
    1815 blocks (1-1815), 0 systems, none incomplete.
  * `merge_ckpt.py` (t6e first, then the old parts e1, e5, e6, e2, e7, e4, e3; key files of e1, e5, e6) gives 1815 of
    1816, missing 1816.  The 202 blocks of the old parts are all in t6e with the same result.  The joined file
    `validation/wquot6/p9_131054/joined.txt` is identical to t6e.
  * The final run (`final_x.sh`, MEM 7g, EXTRA e7hook.g, small_complements.g and wquot6.g) started here at 02:04:50.
* Helper A (01:51): the whole run of p9.131057 stopped right after E 17 at 01:44:20 (a poller stopped the process
  and checked the file).  Checkpoint 400 bytes, sha256-16 `40f4f4487bfd3491`, `wq6_hold/a_ckpt_131057_main1to17.txt`
  (H 34 151384, E 1-17, all 0 systems).  New lines: Borel 11 took 127 s, 15 took 135 s and 16 took 556 s; the others
  under 1 s.  p9.131077: B 9 (1518 s), B 10 and B 11 (under 1 s); Borel 12 since 01:47:50.
* Helper C (01:43, 01:50): C's container restarted at about 01:41 and C read the messages of 00:10-01:26 only then.
  * p9.131079 started again at 01:43:07 from its 8 E lines; its setup runs until about 02:38.
  * Parts k1 and k2 of p9.128146 started at 01:46:47 and 01:46:49, both with "#PART H 67 609069".  Part a3 of
    p9.131057 started at 01:46:51.
* Helper B (01:56): B's whole run of p9.128146 had passed E 20 before the plan of 01:26.
  * At 01:43:39 it had E 1-53, all 0 systems (Borel 20 took 2257 s, Borel 23 912 s), and Borel 54 was running.
  * So k1, k2 and k4 repeat Borel subgroups 21-53, which gives a cross-check.  B started only the new Borel
    subgroups of k3, as k3b = 55, 59, 63, 67 (01:54:30).  B's whole run stops after E 54.
  * Borel subgroups 55-67 are covered by k1 (57, 61, 65), k2 (58, 62, 66), k3b and k4 (56, 60, 64).
* p9.131055 (helper B; 118 Borel subgroups, setup 688312 ms, VmHWM 1096148 kB, H 118 2026498): B 1-46 all 0
  systems (Borel subgroups 23 and 25 took 1518 s and 1487 s); Borel 47 since 01:36:08.  Split at 02:05:
  * B's whole run does 47-59 and stops after E 59.
  * Parts: m1 = 60, 63, ..., 117 (helper A), m2 = 61, 64, ..., 118 (helper B), m3 = 62, 65, ..., 116 (here, after
    k4).
* 02:00-02:11 UTC:
  * Helper B's whole run of p9.128146 stopped as planned right after E 54 (TERM at 01:58:40; Borel 54 took 897 s).
    Checkpoint 1331 bytes, sha256-16 `d2c793db0f353c9b`, `wq6_hold/b_ckpt_128146_main1to54.txt` (H 67 609069,
    E 1-54, 0 systems, none incomplete).  Its 7 blocks shared with part k4 here (24, 28, ..., 48) agree.
  * Part k4 here then spent 16 minutes in Borel 52, which B had done in 21 s.  The times of a Borel subgroup vary a
    lot between runs (Borel 24: 20 s at B, 1160 s in k4).  So k4 was stopped at 02:11:17 and part k4b
    (56, 60, 64) started here at 02:11:03.
  * Part m3 of p9.131055 now starts here when the seed-2 run of p3.20218 ends.
  * Helper A: parts a1 and a2 of p9.131057 have "#PART H 34 151384" (setups 2065 s and 2069 s, VmHWM 2.35 GB).
    Their key files are identical (5ee8a3a6c71bb45c).  Part m1 of p9.131055 started at A at 02:06:14.
  * Helper B: part m2 of p9.131055 started at 02:06:13.  B's whole run of p9.131055 stops after E 59.

### 26 December, 02:13-02:23 UTC: p9.131077 with 0 systems; part a2 of p9.131057 done; parts moved

* Helper A: **p9.131077** done (whole run with `run_whole.sh` and wquot6.g, 00:11:02 to 02:15:24):
  `p9.131077;0;7425135;` (`8bbdd0d04a042ade`; `p9h_hold/a_results_0217.txt`, copied to
  `logs/stage2_p9.131077_result.log`).
  * Setup 4209330 ms (FS39_FlagClosures 3585991 ms).  16 Borel subgroups, all 0 systems; Borel 9 took 1518 s, 12
    took 1498 s and 16 took 143 s.  VmHWM 1116636 kB.
  * Checkpoint 377 bytes, `2f16991854e9f513` (H 16 29118, E 1-16), `wq6_hold/a_ckpt_131077.txt`.
  * #WQ6 rec( calls := 1866, checked := 0, core := 6, corechecked := 0, corefail := 6, coreskipped := 0,
    coretests := 0, fallback := 0, kept := 957, listed := 909, ms := 299069, orbits := 5, skipped := 957 ).
* Helper A: part a2 of p9.131057 (Borel subgroups 19, 22, 25, 28, 31, 34) done at 02:19:08, all 0 systems.
  * Checkpoint 183 bytes, `ee9bf41817eb2299`, in `wq6_hold/a_ckpt_131057_a2.txt`.
  * Key file `wq6_hold/a_keys_131057_a2.txt`, 1009 bytes, `5ee8a3a6c71bb45c`; a1's key file is the same.
* Helper C: part a3 of p9.131057 has "#PART H 34 151384" (02:18:16; setup 31 min, RSS 2318 MB).
* Helper A: part m1 of p9.131055 has "#PART H 118 2026498" (02:18:08; setup 694 s, VmHWM 1106232 kB).  Its key
  file is 3178fec3c409091e.
* Parts moved at 02:22-02:23:
  * C's parts k1 and k2 of p9.128146 repeat Borel subgroups that helper B's whole run has done (B covers 1-54), so C
    is asked to stop them.  The missing 57, 61, 65 and 58, 62, 66 run at helper A as k1b and k2b.
  * Part m3 of p9.131055 is split in two: m3a = 62, 68, ..., 116 (helper A, when a1 ends) and m3b = 65, 71, ...,
    113 (helper C).  The chain that would have started m3 here after the seed-2 run was stopped.
* 02:37 UTC: **p9.131054 has 0 systems** (final run here from helper B's t6e and the old parts;
  validation/borel_split/notes.md).
* 02:20-02:40 UTC:
  * Part a1 of p9.131057 (A) done at 02:20:09: 18, 21, 24, 27, 30, 33, all 0 systems.  Checkpoint 166 bytes,
    `f2eec981644642e0`, in `wq6_hold/a_ckpt_131057_a1.txt`.
  * Part a3 of p9.131057 (C) done at 02:26:16: 20, 23, 26, 29, 32, all 0 systems.  Setup 1870848 ms.  Checkpoint
    148 bytes, `ac05cf32c837433e`, in `wq6_hold/c_ckpt_131057_a3.txt`.  Key file 5ee8a3a6c71bb45c.
  * p9.131057 joined (A's 1-17, a1, a2, a3): 34 of 34, 0 systems, `validation/wquot6/p9_131057/joined.txt`
    (`39733469a4826970`).  Its final run (`final_x.sh`, MEM 4g, small_complements.g and wquot6.g) started here at
    02:40:25.
  * Helper C stopped k1 and k2 of p9.128146 at 02:22:52.
    * k1: `wq6_hold/c_ckpt_128146_k1.txt`, `ae8223cc2cf4cd42`, B 21.
    * k2: `c_ckpt_128146_k2.txt`, `360f18bcbea1010a`, B 22, 26 and 30.
    * Both all 0 systems; their key file is 4c80ed4c85a12800, as for k4 here.
    * At A, k1b and k2b have "#PART H 67 609069" (02:25:40 and 02:25:30).
  * Helper B's whole run of p9.131055 stopped right after E 59 (TERM at 02:33:38).
    * Checkpoint 1398 bytes, `dce4ba41aead37fa`, in `wq6_hold/b_ckpt_131055_main1to59.txt`: E 1-59, 0 systems.
    * Borel 55 took 1493 s.
    * Parts m3a (A, 02:36:35) and m3b (C, 02:34:35) have "#PART H 118 2026498".
* 02:45-02:53 UTC:
  * Part m1 of p9.131055 (A) done at 02:45:25: 20 Borel subgroups (60, 63, ..., 117), all 0 systems.  Checkpoint
    577 bytes, `c524370a372ca76f`, `wq6_hold/a_ckpt_131055_m1.txt`.  Key file 3178fec3c409091e.
  * Part m3b of p9.131055 (C) done at 02:47:35: 65, 71, ..., 113, all 0 systems.  Checkpoint 270 bytes,
    `eb2edf061eba5c6a`, `wq6_hold/c_ckpt_131055_m3b.txt`.
  * p9.131055 then has 88 of 118 (B's 1-59, m1, m3b); m2 (B) and m3a (A) run.
  * p9.131079 (C) finished its setup again at 02:38:44 (3300956 ms, as before the restart); 8 of its 16 Borel
    subgroups are in the checkpoint.
  * Helper B's q425 share started at 02:43:04, helper C's at 02:43:01.
  * p9.128146: k4b here has been in Borel 56 since 02:14:52, and k3b at B in Borel 59 (Borel 55 took 2229 s).  So
    the later Borel subgroups of both run once more on the free cores: k4c = 60, 64 (A) and k3c = 63, 67 (C).

### 26 December, 02:58-03:17 UTC: p9.131079 with 0 systems; p9.131055 joined; p9.131056 split

* Part m3a of p9.131055 (A) done at 02:58:25: 62, 68, ..., 116, all 0 systems.  Checkpoint 301 bytes,
  `ff6ced26f0ee5d9b`, `wq6_hold/a_ckpt_131055_m3a.txt`.
* Part k3b of p9.128146 (B) done at 03:02:35: 55, 59, 63, 67, all 0 systems.  Borel 55 took 2228980 ms; Borel 59
  took 887377 ms.  Checkpoint 130 bytes, `b2d2466250637e0b`, `wq6_hold/b_ckpt_128146_k3b.txt`.  Key file
  4c80ed4c85a12800.  This makes C's part k3c (63, 67, started 02:52:59) redundant, and C stops it.
* Part m2 of p9.131055 (B) done at 03:06:16: 61, 64, ..., 118, all 0 systems.  Checkpoint 588 bytes,
  `8346c0dbaf2b8255`, `wq6_hold/b_ckpt_131055_m2.txt`.  Key file 3178fec3c409091e.
* **p9.131079 (C, whole run): 0 systems.**
  * The run ended at 03:10:17, after a restart from 8 E lines with SC and W6.  Setup 3300956 ms; Borel 9
    took 1605784 ms.
  * Result line `p9.131079;0;5218220;`, `95f210efc939d6d5`, in `p9h_hold/c_results_0310.txt` and
    `logs/stage2_p9.131079_result.log`.
  * Checkpoint E 1-16 (H 16 29118), 375 bytes, `b3346ff356bb2689`, in `wq6_hold/c_ckpt_131079.txt` and
    `logs/stage2_p9.131079_ckpt.txt`.
* p9.131055 joined: B's 1-59, m1, m2, m3a, m3b.
  * 118 of 118, 0 systems.  `validation/wquot6/p9_131055/joined.txt`, 3078 bytes, `a06c48b274b5283d`.
  * Key file of the helpers: `keys_helpers.txt`, 3178fec3c409091e.
  * Final run here (`final_x.sh`, MEM 3g, small_complements.g and wquot6.g) from 03:16:19.
* p9.131056: the whole run here (from 00:48:09) took 2 h for its setup (C's old run: 2002 s).  It has E 1-10, and
  Borel 11 has run since 02:48; it took 107 ms in C's old run.
  * C's snapshot of 12:55 UTC (`p9h_hold/c_ckpts_1255.txt`) has E 1-15 under the same header, H 78 860394.
  * So Borel subgroups 16-78 go to five parts with step 5: n1 = 16, 21, ..., 76 (A); n2 = 17, ..., 77 and
    n3 = 18, ..., 78 (B); n4 = 19, ..., 74 and n5 = 20, ..., 75 (C).
  * The run here goes on.  When the union is complete, a final run reads the joined checkpoint (or the run here
    ends first).
* Part k4b here (56, 60, 64): 56 done (0 systems).  Its GAP process runs at nice 19 from 03:16, because A's k4c
  (60, 64) started 60 at 02:55:51, earlier than k4b.
* 03:31 and 03:33 UTC: **p9.131057 and p9.131055 have 0 systems** (final runs here, from the joined checkpoints;
  `validation/borel_split/notes.md`, section of 03:37 UTC).
* 03:35-03:40 UTC:
  * Part k4b of p9.128146 here ended at 03:35:08: 56, 60 (795813 ms), 64 (8476 ms), all 0 systems.  It ran at full
    speed after the two final runs ended.  A's k4c (60, 64) is no longer needed, and A stops it.
    * p9.128146 then has 61 of 67 in checkpoints here: B's 1-54, k3b and k4b.
    * k1b (57, 61, 65) and k2b (58, 62, 66) at A have done 57, 61, 58 and 62, and are in 65 and 66.
  * The Stage 1b redo of q453 finished here (03:26:29), and so did the p9 share here (03:38:24, 1969 lines).
  * Two more parts of p9.131056 here, on the free cores, from 03:40: t1 = 61, 63, ..., 77 and t2 = 62, 64, ..., 78.
    They are the last Borel subgroups of the helpers' parts n1-n5, so the end of the Borel list is computed twice.
* 03:44-03:56 UTC: **p9.128146 has 0 systems.**
  * A's parts ended: k1b at 03:13:29 (57, 61, 65; `a_ckpt_128146_k1b.txt`, ebc17cdc4a18337b), k4c at 03:17:19 (60, 64;
    5aac11b53193b04d) and k2b at 03:43:58 (58, 62, 66; de58bced2f732f34).  C's stopped k3c gave 63
    (a78d2ef29957fd43).  All 0 systems; all key files 4c80ed4c85a12800.
  * Joined: 67 of 67, `validation/wquot6/p9_128146/joined.txt`, ff6572b6a781f94b.  Final run here 03:52:09-03:54:31:
    "# 67 Borel subgroups, 67 of them in the checkpoint", result `p9.128146;0;22209165;` (6b5b5ede8792ce3a).
  * p9.131056 is the last open p9 group.  More parts for it: t3 = 36, ..., 45 here (from 03:55:49), and A is asked
    for m1 = 46, 49, ..., 58, 71, 74, 77; m2 = 47, 50, ..., 59, 72, 75, 78; m3 = 48, 51, ..., 60, 73, 76.  The whole
    run here has E 1-18 (Borel 11: 1540192 ms, Borel 17: 135756 ms); Borel 19 since about 03:31.
  * Stage 1b redo: B's q425 share b finished (1300 lines, all rejects, 869945efaa444e2a,
    `validation/lost15dec/q425_stage1b_redo_b.txt`).  C's p9 share c had 1358 of 2048 lines at 03:31 (all rejects).

### 26 December, 06:38 UTC: p9.131056 has 0 systems; no p9 group is left open

* **p9.131056: 0 systems, complete.**  The final run here (final_x.sh, PID 23674, from 05:09:50) ended its setup at
  06:38:01 and read the joined checkpoint (`validation/wquot6/p9_131056/joined.txt` = `logs/stage2_p9.131056_ckpt.txt`,
  78 blocks, `5ae91f5aaee407d6`): "# 78 Borel subgroups, 78 of them in the checkpoint (setup 5273585 ms)", "# 0 fusion
  systems (17580597 ms); systems rejected only by the complete saturation test in this run: 0".
  * Result line `p9.131056;0;17580597;` (`logs/stage2_p9.131056_result.log`, `71d7302a0912e9fc`); log
    `7582584c1391edaf`; output `validation/wquot6/p9_131056/run_final.out` (`363909c17d8443e2`).
  * The 78 Borel subgroups came from the whole run here (1-31), helper A's parts n1, m1-m3, helper B's n2, n3, helper
    C's n4, n5 and the parts t1-t3 here; 59 of them (16-31, 36-78) were computed at least twice with the same result
    (`validation/borel_split/notes.md`).
  * The parts used wquot6.g; its acceptance (suspended from 04:49 to the end of helper B's order-insensitive test)
    is recorded in `validation/wquot6/notes.md`.
* With this, every p9 group (the residual of the r5c3 parents of order 3^7 through c3gen) has a complete Stage 2
  result.
