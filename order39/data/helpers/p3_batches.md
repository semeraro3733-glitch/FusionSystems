# p3 groups of this session's units computed by helpers (raw lines)

These groups are Stage 1a survivors of units of this session, not of helper units. The local p3 loop could not reach them in time, so they were sent to a helper for Stage 1b and Stage 2. The helper ran them in a separate worktree, with an empty p3 state apart from the given groups, and sent back its Stage 1b file and its result lines as raw lines. They are in no FS39-REPORT. The Stage 1b lines were written here unchanged into `data/stage1b/p3_part101of101.txt`, which the next pass of the local loop merges into `data/stage1b/p3.txt`. The result lines were written unchanged into `logs/stage2_p3.<index>_result.log`.

## Helper B: 730 groups of u2200–u2396 (IDs 22461–25484), 14 December 2026

- **Groups:** the 730 Stage 1a survivors of family p3 with ID 22461 or more (units u2200–u2396). None had a Stage 1b line or a Stage 2 result here.
- **Setup:** a worktree of d5658dd9 (default branch), with the scripts unchanged.
  - The input files were built from the committed Stage 1a files and codes. B checked their sha256 prefixes: Stage 1a lines `e3ca68e2887c03b2`, codes `e5e3dbc322edee99`.
  - B's loop `scripts/helper_follow.sh p3` ran from 16:17 UTC with W1B=3, from 18:23 UTC with W1B=2 W2=3, and from 19:06 UTC with BATCH=0 W1B=2 W2=1 TLIMIT=21600 MEM2=4g (Stage 2 of single groups, with checkpoints).
  - GL tables: B's run reads `order38/scripts/reduce.g` from B's live clone, which is the version without the A6 candidates of `validation/gl_a6/README.md`. This does not matter here: `validation/gl_a6/scan1a.py` over all p3 Stage 1a unit files (`data/stage1a/p3/u*.txt.gz`, run again at 19:14 UTC on 14 December) finds no survivor with an elementary abelian candidate of rank 5 or 6 and Aut_S(E) of type 3^2.
- **Returned:**
  - (a) B's `data/stage1b/p3.txt`: 730 lines, 203474 bytes, sha256 `2c85ee2118ed9e4e…`, sent in 6 parts cut at line boundaries (each part checked by its own sha256). 713 groups are rejected and 17 survive: 23854–23864, 23866, 23883, 23902, 23903, 23907 and 24799.
  - (b) The result lines of 16 of the 17 survivors: 296 bytes, sha256 `3f4080ac675d2ce1…`. k is 0 for all 16. None is INCOMPLETE.
  - (c) p3.23883 is still in Stage 2 at B (10 candidates; pattern32 leaves 5 and e34 leaves 2). Its line in `logs/stage2_unfinished.txt` keeps the local loop off it until B's result comes.
- **Ingested** at 19:14 UTC on 14 December, after checking the checksums and that every ID is a Stage 1a survivor here with no Stage 1b line.
- **p3.23883** (the 17th survivor): `p3.23883;0;7707189;` (1 line, 20 bytes, sha256 `ab3dafd0e75b9a0b…`), sent at
  22:56 UTC.  It came from B's p3h loop of 20:42:32 UTC (BATCH=0 W2=1 TLIMIT=21600 MEM2=4g).  The setup spent about
  2 h in FS38_LayerClosures (layer action not the full product GL(2,3) x GL(4,3)); then the U-test of
  `scripts/utest.g` decided the group (classes [6561, 1, 0] and [2187, 1, 1]: log_3 |Z(S)| = 2 exceeds the sum 1 of
  the bounds), so no Borel subgroups were enumerated.  B's Stage 2 log (876 bytes, sha256 `9f764ad463033aaa…`) ends
  with `# 0 fusion systems (7707189 ms)` and DONE.  Recorded here at 23:28 UTC with
  `scripts/ingest_raw_results.py`.  So all 17 survivors of B's 730 groups have k = 0, and B's p3h job is finished
  (its loop stopped at 22:55 UTC).

## Helper B: five groups of the p3 Stage 2 queue (`validation/p3_stage2`), 14 December 2026

- **Groups:** p3.21759 and p3.21840 (`list_b1.txt`, with `run_wq_nou.g`, no U-test), p3.6010, p3.20231 and
  p3.21452 (`list_b2.txt`, with `run_wq.g`).  Their Stage 2 had stopped in the setup inside the local loop's batches,
  so they had no checkpoint here.  Their lock directories were made here by hand at 21:17 UTC, so that the local
  queue skips them.
- **Setup:** a worktree of 8fc56718 (the merge of
  [PR 515](https://github.com/semeraro3733-glitch/fusionsystems/pull/515)).  B checked the sha256 prefixes of
  `queue2.sh` (`e6ebaa0404e0fd0e`) and `run_wq_nou.g` (`f4533fe55cf8d4de`), and that `scripts/stage2.g`, `common.g`
  and `gap/` equal those of d5658dd9.  Two lanes from 21:20:51 UTC (b1) and 21:20:53 UTC (b2), `MEM=5g TL=21600`.
- **Returned:**
  - p3.6010 (lane b2, 21:20:53-21:25:54 UTC, 67 Borel subgroups): `p3.6010;0;290064;` (1 line, 18 bytes, sha256
    `09d2160cd164e7f0…`).  The Stage 2 log ends with Borel 67/67, 0 fusion systems and DONE.  Recorded here at
    21:37 UTC as `logs/stage2_p3.6010_result.log` after checking the checksum.
  - p3.20231 (lane b2, 21:25:54-21:45:53 UTC, 130 Borel subgroups): `p3.20231;0;1167201;` (1 line, 20 bytes,
    sha256 `6941102e5664075b…`).  The Stage 2 log ends with Borel 130/130, 0 fusion systems and DONE.  Recorded
    here at 21:47 UTC as `logs/stage2_p3.20231_result.log` with `scripts/ingest_raw_results.py`.
  - p3.21759 (lane b1, 21:20:51-21:40:27 UTC, without the U-test): no result.  The setup stopped with `Error,
    reached the pre-set memory limit` at `-o 5g`, while Out(P) was computed for a proto-essential subgroup of
    order 2187 with |Out(P)| = 2^10 3^24 13 (`outdata_smaller.g`, a representation of degree 2187); no checkpoint.
    To be run again with more memory.
  - p3.21452 (lane b2, 21:45:53-23:33:00 UTC): `p3.21452;0;6257825;` (recorded here at 23:37 UTC as
    `logs/stage2_p3.21452_result.log`).  The U-test decided it after the long LayerClosures step, so it has no
    checkpoint.
- **Later (15 December):**
  - p3.5997 (lane b4, `list_b4.txt`, `run_wq.g`, `-o 6g`, TL 21600; from scratch at 23:32:48 UTC on 14 December, ended
    00:31:24 UTC, rc 0): `p3.5997;0;3355757;` (1 line, 19 bytes, sha256 `c615e63998adf8df…`).  B's checkpoint has 374
    E lines and no F: line (sha256 `8c2406444d329b31…`); its Stage 2 log has 374 `# Borel` lines and ends with
    `# 0 fusion systems (3355757 ms)` and DONE.  Recorded here at 00:52 UTC as `logs/stage2_p3.5997_result.log`
    with `scripts/ingest_raw_results.py` (the checksum matched).
  - p3.21759, second attempt (lane b3, `list_b3.txt`, `run_wq_nou.g`, `-o 12g`, 00:12:06-00:32:34 UTC): no result.
    The kernel killed GAP (rc 137, `Memory cgroup out of memory`) in the setup, at the automizer candidates of the
    second proto-essential subgroup of order 6561: every process of B's session is in one memory cgroup with a
    limit of 13.35 GiB, and GAP had 10.30 GiB of anonymous memory beside B's other runs.  Not run again at B.
- p3.21840 (helper B, 25 December 2026): `run_wq_nou_maxc.g`, then `scripts/flaglift_class.g` (the lift through the
  class of t under R, `validation/flag_closures/classroute_notes.md`), with FS39_OUTDATA_SMALLER2 := true, -o 1800m,
  from scratch, 09:35:15-09:53:05 UTC: `p3.21840;0;1064710;` (0 systems, complete, 67 Borel subgroups).  B sent the
  files compressed; their sha256-16 were checked here (checkpoint `ee5ccf6326f18be4`, log `c59ec217f569941f`, run output
  `74615ffae1cf2705`, result line `35e6d8d7013e61ae`; `validation/p3_stage2/b21840/`).  Recorded at 10:48 UTC as
  `logs/stage2_p3.21840_result.log` (with the log and checkpoint), after the checks of the switch passed
  (`validation/outdata_smaller2/notes.md`).
