# Working notes of the campaign (state for a restart of the session)

Environment: 2 cores, 7 GB.  Background jobs are stopped whenever a turn of
the session ends (the machine is suspended), so the jobs only advance while
a turn is kept alive; `sh scripts/resume.sh` restarts whatever is not
running and is safe to call at any time.  GAP: see "Setting up" in
`../order38/README.md` (the wheel passagemath-gap 10.8.13 in /opt/gapenv,
wrapper /usr/local/bin/gap).

## State (update at every milestone)

* 17 Nov 21:04 UTC: Stage 1a pass 1 started (`data/stage1a_pass1/part_{1,2}.txt`,
  all 34297 groups, resumable).  From 21:46 with `tests5.g` (N1, N2) and the
  table `gl4_5x5`.  Pass 1 is a mixture of code versions, all sound; the
  survivors are recomputed with the final tables in pass 2.
* Tables: `gl2_c5`, `gl3_c5`, `gl4_5x5` done; `gl4_c5` (t-closures of
  GL_4(5)) and `gl5_5x5` running.

## To do

1. `gl5_c5` (matrix method of `../order76/scripts/closure_tables_matrix.g`),
   `gl6_c5` only if a survivor needs it (elementary abelian candidate of
   order 5^6).
2. Validation on 5^3 .. 5^6 against Parker-Semeraro
   (`../order76/validation/ps/All5to{3,4,5}.g`; 5^6: the files
   `AllFusionSystemsFound/All5to6/F15625-*` of github.com/chris1961parker/fusion-systems
   must be converted with `../order76/scripts/ps_to_gap.py`).
3. Stage 1a pass 2 on the survivors, Stage 1b, Stage 2, README/RESULTS.
