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
