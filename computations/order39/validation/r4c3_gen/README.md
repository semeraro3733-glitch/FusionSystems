# The generation of the r4c3 parents of order 3^8: a slow path in AutPGrp (2 December 2026)

A test of the last unit of r4c3 (`data/stage1a/r4c3_units.txt`, the parents of order 3^8) failed at the memory limit
(3 GB) while generating the single descendant of the parent 6561#284965. The cause is not the parent but
AutomorphismGroupPGroup of AutPGrp, which anupq calls to obtain the automorphism group of the parent. It is
randomised, and for some parents and random states it takes a slow path.

## What happens
* `seeds.g`, `seeds.out`: PqDescendants of 6561#284965 and 6561#285046 (one descendant each) after resetting the
  random sources with seeds 1 to 6. Three runs of six give no result within 100 s. The others take about 0.5 s and
  give the same code.
* `aut_init.g`, `aut_init.out`: AutomorphismGroupPGroup alone, with each of the three initialisations of AutPGrp
  ("default", which is "Over" for these groups; "Char"; "Full"). Each initialisation hangs for some seeds and finishes
  in under 0.4 s for others. All finished runs give the same group order (3^16 for 6561#284965).
* `aut_trace.g`, `aut_trace.out`: the InfoAutGrp trace of a slow run (seed 1) and a fast run (seed 3) of
  6561#284965. Both runs start from the same initial group (PGL(4,3) on the 40 points, no soluble normal subgroup).
  In step 2 the fast run has an ag-orbit of length 1 and a GL-orbit of length 2106. The slow run has an ag-orbit of
  length 2, and then BlockOrbitStabilizer runs without end. A count of the calls of its action function
  (`scratchpad` test, reproduced by the cap below) gives 2543 + 6678 calls in the fast run. The slow runs reach
  400 000 calls in 19 s and keep going, with growing memory.
* anupq calls AutomorphismGroupPGroup twice per parent, on the same group object (PQ_DESCENDANTS, then PQ_AUT_INPUT
  for "supply automorphism data"), so each parent is exposed twice.
* `nocap_att0_tail.out`, `nocap_att1_tail.out`, `nocap_att2_tail.out`: surveys of the first tail parents
  (`list_tail.txt`, the parents of order 3^8 with at most 4 descendants in units 669 and 670) with one computation per
  parent (the cache below) and a 60 s timeout per parent. Each initialisation hangs on about 6-11% of these parents
  (3 of 29, 3 of 46 and 3 of 27).
  `char_nocache.out` is the first attempt, "Char" without the cache: 3 of 28.

## The descendants do not depend on the random state
pq takes the least element of each orbit of allowable subspaces as its representative, so the list of descendants
should not depend on the generators of the automorphism group:
* `desc_init.g`, `order.out`: for 6561#263799 (324 descendants) and 6561#263756 (1512 descendants), two seeds of the
  default initialisation, two of "Char" and one of "Full" give the same list of codes in the same order.
* `regress.g`, `regress_list.txt`: 45 Stage 1a survivors of r4c4 (30) and r3c4 (15), whose parents have at most 3000
  descendants and which were generated in many units under arbitrary random states. Regenerating each parent gives the
  recorded code at the recorded age in all 45 cases: `regress_char.out` with the first version (initialisation "Char"),
  `regress_final.out` with the final version.

## The fix (`scripts/unit1a.g`, FS39_PqDescendantsSeeded)
During the generation of the descendants of a parent:
* the automorphism group of the parent is computed once, through a one-place cache for the two calls;
* BlockOrbitStabilizer is wrapped so that it counts the calls of its action function and raises an error above
  FS39_BOS_CAP = 20 000 (60 000 in the first version). The largest count in the successful runs of all the tests below
  (about 900 parents) was 6678; on the slow path 20 000 calls take about 0.6 s, 60 000 about 2 s;
* the wrapper of AutomorphismGroupPGroup catches the error and repeats the computation with another seed and the next
  initialisation ("default", "Char", "Full", ...). It tries at most FS39_AUT_TRIES = 30 times (6 in the first
  version, see below), the last time without the cap, so no automorphism group is ever refused. A failed try only
  costs time;
* the random sources are reset with a seed fixed by the parent and FS39_GenAttempt, so every run can be repeated;
* an error caught by CALL_WITH_CATCH empties the options stack of GAP (OnQuit in lib/error.g), so PqDescendants lost its
  option StepSize after a failed try: in the first test of unit 670, 6561#285007 got 5 descendants (all step sizes)
  instead of the 4 of step size 1. The options stack is now saved before each try and restored after a failed one, and
  around the call of PqDescendants.

The wrappers are installed only for the generation and removed afterwards, so Stage 1a is unchanged. As a fallback,
the runners `scripts/run_units.sh` and `scripts/run_units_helper.sh` now restart a unit whose generation stalls or
fails, up to GMAX = 6 times. Before, they gave the unit up. A stall means the cur file reads "G <first index>
<number of descendants>" for more than GBASE + n/GRATE seconds (default 600 + n/10, at most STALL). Each restart
raises FS39_GenAttempt, which changes the seed and the first initialisation. When the runners stop a GAP process, they
now also stop its children (the pq process of anupq would otherwise go on computing; an orphaned pq left by a test
here ran for 15 minutes).

## Tests of the fix
* `cap300k_tail.out`, `cap300k_spread.out`: the surveys with a first cap of 300 000 calls, which costs about 12 s per
  failed try. `list_spread.txt` holds every 40th parent of order 3^8 of r4c3 (430 parents, 47 176 descendants). 413 of
  its parents needed 10 retries in all, and the first 58 tail parents needed 19. No parent hung, and no normal run
  needed more than 6678 calls. The tail parents 6561#2844xx need up to 4 retries each.
* `unit_test.g`, `unit670.log`: the last unit of r4c3 (55 groups of 49 parents) through FS39_RunUnit: 70 s, 25 failed
  tries in all, every group rejected by Stage 1a, no survivor.
* `unit669.log`: the unit before it (3000 groups of 346 parents). The version with 6 tries did the first 2685 groups and
  then stopped at 6561#284512 (parent 17146, one descendant): all five capped tries took the slow path, and the
  sixth, uncapped one grew to 1.4 GB in 5 minutes (stopped by hand; `retrycheck.g` reached the memory limit of 3 GB on
  the same parent, since it uses the same seeds). Alone, 6561#284512 takes the slow path in 20 of 60 tries (seeds
  1-20, three initialisations; `tries.g`, `tries_284512.out`), so five slow tries in a row are bad luck, of
  probability about 1/243 for such a parent. With FS39_AUT_TRIES = 20 the unit was resumed and finished: the remaining
  315 groups of 285 parents in 391 s with 151 failed tries, at most 6678 calls of the action function in a successful
  try; all 3000 groups rejected by Stage 1a, no survivor.
* `retrycheck.g`, `list_tail60.txt`, `retrycheck.out` and `list_tail_b.txt`, `retrycheck_b.out`: for the tail
  parents, the descendants with FS39_GenAttempt = 0 and = 1 (other seeds and first initialisation, so other histories
  of failed tries) and the counts of the metadata. The first run (FS39_AUT_TRIES = 6) stopped at 6561#284512 as above
  after 58 parents; the second run covers the other 334 tail parents (17146-17479). All 392 parents: the same codes
  in the same order under both attempts, and the count of the metadata. Failed tries in the second run: 176 with
  FS39_GenAttempt = 0 and 220 with 1, that is about 37% of all tries; per parent 0 to 9 (attempt 0: 252 parents
  without, 43 with one, 14 with two, ..., one with 9, 6561#284789).
* `tries_284789_cap20k.out`: 6561#284789 is not a hard case either: with the cap 20 000, 46 of 120 tries (seeds 1-40,
  three initialisations) take the slow path, 0.59 s each; the successful ones need at most 6678 calls.
  So the final constants are FS39_BOS_CAP = 20 000 and FS39_AUT_TRIES = 30: at a failure rate of 0.4 per try (0.6),
  29 capped tries all fail with probability about 3 x 10^-12 (4 x 10^-7) per parent, and a hopeless parent costs
  about 20 s before the uncapped try. The restart of the unit by the runners with another FS39_GenAttempt stays as
  the last resort.
* `unit670_cap20k.log`: unit 670 with the final constants: the same lines as before, the same 25 failed tries (the
  seeds are the same), 40 s instead of 70 s.
