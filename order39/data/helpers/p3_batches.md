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
