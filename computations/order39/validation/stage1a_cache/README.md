# Stage 1a: work shared by the descendants of one parent (29 November 2026)

`scripts/stage1a_cache.g` saves work in Stage 1a (FS38_Cheap) that repeats among the
descendants of one parent. The units (`scripts/unit1a.g`) treat these descendants one after the
other. The outcome of FS38_Cheap is unchanged. There are two items, each with its own switch.

## The profile

Helper B's ascending r4c4 range is the slowest part of the remaining Stage 1a work (about 1.1 s
per group in production). A timer profile of FS38_Cheap on 120 descendants of parent 1083 of r4c4
(6561#290127, in B's range; `profile` below) gave 777 ms per group, split as follows:

| step | ms per group |
|---|---:|
| candidates | 225 |
| Aut(E) | 219 |
| chain | 193 |
| type of N_S(E)/E | 85 |
| Frattini | 40 |

* **Candidates.** The conjugacy classes and centralizers of the quotients S/ser[i] (refined lower
  central series) took 201 ms per group. Of these, 134 ms were for the proper quotients. For all 40
  descendants sampled, each proper quotient had one and the same presentation (one CodePcgs per i).
* **Type.** The normalizers of the candidates from the proper quotients took 63 of the 85 ms.
* **Aut(E).** One candidate of order 3^8 per group reached Aut(E) (autpgrp, about 150 ms):
  * Aut(E) was a 3-group 87 times;
  * otherwise its 3'-part was 2, and the radical test rejected E (33 of 35).
* **Chain.** The candidates of order 3^7 (type 3^2, 9 per group) were all rejected by the order
  test through FS38_CharList (about 10 ms each, early test included). The early test through
  cheap characteristic subgroups never rejected them.
* **Repetitions.** At the order tests, the candidates had few presentations (canonical pcgs relative
  to the family pcgs of S):

  | parent (80 descendants) | order 3^7 | order 3^8 |
  |---|---|---|
  | r4c4 1083 | 78 in 720 | 306 in 560 |
  | r4c4 27277 | 18 in 160 | 54 in 160 |

  Of the 80 candidates of order 3^8 that reached Aut(E), 54 (1083) and 27 (27277) presentations
  were distinct.
* A quotient E/K of order at most 3^6 never showed that Aut(E) is a 3-group (27 cases), so that
  idea was dropped.

## Item 1: the candidates of the proper quotients (FS39_CAND_CACHE)

For each presentation of a quotient Q = S/ser[i], i < n (key: |Q| and CodePcgs( Pcgs( Q ) )), the
file keeps:

* the list of the distinct centralizers C_Q(x), computed as in FS38_Candidates;
* their normalizers in Q;

both as exponent vectors. For a new S the candidates are built from this list (the same
subgroups, in the same order), and N_S(C) is stored with C as NormalizerInParent. FS38_Cheap then
reads it with Normalizer( S, C ). The last term (Q = S) is computed as before.

* Unit test (`cc_unit` in the notes below), 100 groups of r4c4 (parents 1083, 27277) and r3c4
  (parents 100, 2000): the same candidates in the same order, and 2725 stored normalizers equal
  to the computed ones. FS38_Candidates went from 175 to 91 ms per group (r4c4) and from 104 to
  46 ms (r3c4).

## Item 2: the order tests, the stability kernel and Aut(E) (FS39_CHAIN_CACHE)

After the class step, a candidate E of order > 3^6 that is not elementary abelian goes through two
parts:

* **(a) the order tests.** These depend on E and the type of N/E only.
* **(b) the stability kernel, the further radical test and the automorphism step.** These depend on
  the pair (E, Aut_N(E)) and the type.

E is centric, since it passed the faithful test. So an element of N lies outside E if and only if
it induces an automorphism of E that is not inner.

The keys are:

* key1 = (|E|, type, CodePcgs( c )), where c is the canonical pcgs of E;
* key2 = key1 and the action of the elements of the canonical pcgs of N outside E on c.

Equal keys give an isomorphism c -> c' which carries one action to the other. The wrapper of
FS38_ExtraEarlyOrderTest:

* for a new key, makes (a) and (b) as FS38_Cheap does and records whether they reject E;
* for a known key, answers from the record.

A kept candidate is computed again by FS38_Cheap. CharList and Aut(E) come from one-place memories,
so they are not computed twice.

* **Verification** (`verify_chain.g`, `verify_chain.txt`): 250 groups (r4c4 parents 1083, 27277,
  10, 28972; r3c4 parents 100, 2000), run with FS39_EC_VERIFY. Every decision taken from the
  records is computed again without them. 1787 decisions were checked, with no difference.

## A/B tests

Stage 1a with the (R3a) wrapper and all earlier shortcuts, on 580 groups: the picks of
`../stage1a_shortcuts/ab_picks6_on.g` and four more parents.

* `ab_picks_off.g` / `ab_picks_on.g`: FS39_CAND_CACHE off / on.
* `ab2_picks_off.g` / `ab2_picks_on.g`: FS39_CAND_CACHE on in both, FS39_CHAIN_CACHE off / on.

### Results (29 November 2026, 07:55-09:45 UTC, under a load of 8-15 on four cores)

* **Item 1** (`ab_off.txt`, `ab_on.txt`, `ab_summary1.txt`): 580 groups, 70 of them survivors,
  **0 lines different**. Time -11% overall, -8% to -26% on the parents. The separate survivors
  (`known`, `r3c5surv`) are +5% and +7%: no parent shares their quotients, so they get only the
  overhead.
* **Item 2** on top of item 1 (`ab2_off.txt`, `ab2_on.txt`, `ab_summary2.txt`): 580 groups,
  **0 lines different**. Time -10% overall, -14% to -52% on most parents.
  * `known` is +24%: their candidates are kept, and for a new key the wrapper makes the order tests,
    the stability kernel and the radical tests which FS38_Cheap then makes again.
  * r4c4 parents 108 and 28597 are +6% and +8%.
* **Both items** against neither (`ab_summary_both.txt`, two runs at different times):

| pick | off (s per group) | on (s per group) | change |
|---|---:|---:|---:|
| r4c4 1083 (B's range) | 0.84 | 0.50 | -41% |
| r4c4 27277 (C's range) | 0.40 | 0.26 | -36% |
| r3c4 100, 2000 | 0.49, 0.73 | 0.20, 0.32 | -58%, -56% |
| r3c4 14392, 14363 | 0.55, 1.07 | 0.28, 0.58 | -49%, -46% |
| r4c4 1, 10, 14, 15 | 1.33, 0.87, 0.72, 0.80 | 1.03, 0.67, 0.44, 0.52 | -22% to -39% |
| r4c4 1772, 17845, 28972 | 0.60, 2.26, 1.34 | 0.31, 1.22, 1.05 | -49%, -46%, -21% |
| r4c4 108, 28597 | 2.49, 1.00 | 2.40, 0.86 | -4%, -14% |
| known (6 survivors) | 18.35 | 20.69 | +13% |
| r4c5 groups with systems (23) | 2.57 | 1.85 | -28% |
| r3c5 survivors (41) | 1.40 | 1.44 | +3% |
| all 580 | 1.28 | 1.00 | -22% |

In production a unit runs through all descendants of its parents (often thousands), so the hit rates
are higher than in these samples of 30 to 80 descendants.

### A bug found by the A/B test

The first version of item 2 used the keys themselves as record names. For the candidates of the
`known` groups the key has more than 1023 characters, which GAP refuses ("Record names must consist
of at most 1023 characters"): the "on" run stopped at `known.1`.

The stores now use short hashes as record names:
* key1 gives |E|, the type and CodePcgs mod a prime;
* key2 adds a hash of the action.

Each record holds the pairs [key, decision] with that hash, and a lookup compares the full keys.

The verification and the A/B test of item 2 were repeated with this version:
* `verify_chain2.g`, `verify_chain2.txt`: 320 groups, including `known`, the r4c5 groups with systems
  and 41 r3c5 survivors; 3731 calls, 2124 decisions computed again without the cache, no difference;
* `ab2_on.txt`: the run above.

## Deployment

On in `scripts/stage1a.g` from 29 November 2026, about 09:55 UTC (`stage1a_cache.g` is read after
`r3a_rule.g`, and both switches default to true). New units here use it; the helpers were offered the
two files.

## At the helpers

* Helper B (r4c4) installed `stage1a_cache.g` and `stage1a.g` of 1eb079b6 at 10:12:33 UTC on
  29 November (git show and rename, runner shells paused for under a second). Units u113-u116
  finished on the old code; u117 (from 10:14:44 UTC) is the first on the new code.
  * B's own check before installing: 120 groups of its next parents (1193, 1194, 1201), all
    rejected; old code, new code with both switches off, new code with the defaults: **0 lines
    different**. Stage 1a CPU 141.1 s, 140.3 s, 80.3 s (-43%).
  * A fourth run with FS39_EC_VERIFY: the same 120 lines, 964 decisions computed again, no error.
  * In production, on the same parent 1192: 988 ms per group (old code, u116) against 447 ms (new
    code, u117), about -55%. B's units u98-u112 had means of 943-1307 ms.
* This session: unit u2332 (parents 17825-17826, from 09:55 UTC) averaged 816 ms per group over its
  first 547 groups, against 1635 ms for u2333 (parents 17826-17828, old code), under a load of 9-15.

* Round 17 (reports of 14:55-14:58 UTC on 29 November):
  * B (r4c4): units u117-u152 on the new code 350-1193 ms per group (mean 502 ms over 108000 groups;
    u146 with 66 Stage 1a survivors 1193 ms, the others 350-720 ms), against 943-1307 ms (mean 1096 ms)
    for u102-u116 on the old code; parent 1192: 1046 -> 431 ms. About 9.4 units per hour, before 4.5.
  * A (r3c4): installed at 10:07:20 UTC after its own A/B (240 groups, 0 lines different, -41%; caches
    on/off on 105 groups of u570, 0 lines different, -24%); u573 (from 10:09:14 UTC) is the first unit on
    the new code. New-code units u538-u573: 0.440 s per group (36 units), against 0.612 s for u574-u598
    (old code). Its throughput fell to about 4 units per hour from 14:00 UTC while its follow loop ran
    Stage 1b/2 of survivor-rich units on the same cores.
  * C (r4c4): installed at 10:06:16 UTC after its own A/B (120 groups, 4 variants, 0 lines different,
    507 decisions verified, CPU -52%); u4266 (from 10:18:25 UTC) is the first unit on the new code.
    New-code units u4184-u4266: 0.232 s per group (83 units), against 0.540 s for u4267-u4294 (old
    code), -57%. About 19 units per hour, before 9.

* Round 18 (reports from 00:38 UTC on 30 November), item 3 (`scripts/stage1a_keep.g`):
  * B (r4c4): installed at 15:17:21 UTC on 29 November; u158 is the first unit on it (u154-u157 finished on the
    caches of items 1 and 2). Units u158-u238: 260-624 ms per group, mean 458 ms over 243000 groups, against a
    mean of 502 ms for u117-u157 (485 ms without u146). The parents differ, so the comparison is rough. About
    8.8 units per hour (u152-u238, 14:47-00:35 UTC).
  * A (r3c4): installed at 15:06:19 UTC on 29 November after its own A/B (240 groups, 0 lines different,
    identical codes, -4%; keep cache off/on on 105 groups of u570, 0 lines different, -2%); u533 (from 15:20:41
    UTC) is the first unit on it. The 99 units of report 18: 0.249 s per group (36 with Stage 1a survivors
    0.285 s, 63 without 0.229 s), against 0.444 s for u534-u573 just before; most of that difference is the mix of
    units, as the A/B on the same groups gave -4%. About 12.9 units per hour (125 units, 15:20-00:38 UTC).

* Round 19 (reports of 09:03-10:21 UTC on 30 November), code unchanged at all three helpers:
  * B (r4c4): u239-u314 (76 units) 345-996 ms per group, mean 467 ms (460 ms without u295, which has 134 survivors and
    996 ms); about 9.0 units per hour.
  * C (r4c4): u3897-u4005 (no survivors) 19.9 units per hour, Stage 1a 0.215 s per group; the survivor block u3857-u3896
    14.0 units per hour, 0.264 s per group (survivors 1.04 s, the others 0.244 s).
  * A (r3c4): 147 units (u263-u264, u267-u411, 00:50-10:21 UTC, 15.5 per hour), 0.252 s per group (35 units with
    survivors 0.325 s, 112 without 0.229 s).

* Round 20 (reports of 19:05 UTC on 30 November), code unchanged at all three helpers:
  * B (r4c4): u315-u405 (90 units) 300-877 ms per group, mean 488 ms (units with survivors 447 ms, without 499 ms); about
    9 units per hour.
  * C (r4c4): the rest of the survivor block, u3818-u3854, 12.7 units per hour, 0.272 s per group (survivors 1.06 s, the
    others 0.249 s); after it, u3689-u3817 (no survivors), 18.5 units per hour, 0.231 s per group.
  * A (r3c4): 125 units (u140-u262, u265, u266; 10:26-18:59 UTC, about 14.5 per hour), 0.271 s per group (32 units with
    survivors 0.376 s, 93 without 0.235 s).

* Round 21 (reports from 06:08 UTC on 1 December), code unchanged:
  * A (r3c4): the last 139 units (u1-u139; 19:05 UTC on 30 November to 05:54 UTC on 1 December), mean 0.308 s per
    group (unit means 0.122 s for u56 to 1.248 s for u63). r3c4 Stage 1a complete: 928 units.
  * B (r4c4): u403 and u406-u524 (120 units, 19:03 UTC on 30 November to 06:52 UTC, with a container restart at
    about 01:55 UTC), unit means 264-783 ms per group, mean 406 ms (report 20: u315-u405, mean 488 ms); about 10
    units per hour, 13 in the cheap stretch since 03:00 UTC.
  * C (r4c4): u3453-u3688 (236 units, 19:05 UTC on 30 November to 06:47 UTC, with a container restart at about
    01:38 UTC), mean 0.216 s per group (max 1.76 s), 20.2 units per hour; no Stage 1a survivor since u3818.
* Round 22 (reports from 15:31 UTC on 1 December), code unchanged:
  * A (r4c4, its first two reports): u1828-u1996 in report 2 (169 units; u1997-u2000 in report 1), mean 0.241 s per
    group (unit means 0.185-0.312 s), 18.2 units per hour on 4 cores (173 units from 05:59 to 15:29 UTC); no Stage 1a
    survivor.
  * B (r4c4): u525-u604 (80 units), unit means 375-553 ms per group, mean 465 ms; about 9.5 units per hour; 256 Stage
    1a survivors in 15 units, 87 Stage 1b survivors, all k = 0.
  * C (r4c4): u3287-u3452 (166 units, 06:51-15:28 UTC), mean 0.223 s per group (max 2.40 s, u3312), 19.1 units per
    hour; the first Stage 1a survivors since u3818 (414 groups in u3307-u3310, children of 6561#608697-608816), all
    rejected in Stage 1b by (R5) (2.57 s per group).
* Round 23 (reports from 23:31 UTC on 1 December), code unchanged:
  * A (r4c4): u1666-u1827 (162 units, report 3), mean 0.216 s per group (unit means 0.180-0.278 s), 20.1 units per hour
    on 4 cores (15:28-23:32 UTC, including the drained restart for the range extension to u1001); no Stage 1a survivor.
  * B (r4c4): u605-u678, u680-u682 (77 units), unit means 351-1601 ms per group, mean 464 ms (u605 1601 ms, with 148
    (R3a) rejections; without it mean 449 ms); about 9.5 units per hour; 167 Stage 1a survivors in 8 units, 56 Stage 1b
    survivors, all k = 0 (Stage 2 2.3-22.9 s).
  * C (r4c4): u3125-u3286 (162 units, 15:34-23:30 UTC), mean 0.204 s per group (max 2.10 s, u3247), 20.2 units per
    hour; 1604 Stage 1a survivors in 10 units (u3247-u3262, children of 6561#603591-604317), 1586 rejected in Stage 1b
    by (R5), 18 to Stage 2, all k = 0 by the U-test (2.7-4.8 s).
* Round 24 (reports from 07:47 UTC on 2 December), code unchanged:
  * A (r4c4): u1471-u1665 (195 units, report 4), mean 0.188 s per group (unit means 0.137-0.254 s), 23.5 units per hour
    on 4 cores (23:32-07:50 UTC, with a container restart at about 00:57 UTC); no Stage 1a survivor.
  * B (r4c4): u679, u683-u723 (42 units), unit means 152-1293 ms per group, mean 413 ms (u679 1293 ms: 4 groups at
    422-732 s each; without it mean 391 ms); about 10.5 units per hour (6-7 while Stage 1b/2 used two cores, 17-18 in
    the fast stretch from u725); 2318 Stage 1a survivors in 29 units, 1169 Stage 1b survivors, all k = 0 (Stage 2
    2.3-435.4 s; r4c4.2088408 by the main session).
  * C (r4c4): u2958-u3124 (167 units, 23:33-07:42 UTC), mean 0.208 s per group (max 1.98 s, u2995), 20.4 units per
    hour with a container restart at about 01:47 UTC; 1556 Stage 1a survivors in 11 units (u3068-u3083, children of
    6561#588120-588846), all rejected in Stage 1b by (R5) (2.13 s per group); no Stage 2.
* Round 25 (reports from 15:38 UTC on 2 December), code unchanged:
  * A (r4c4): u1385-u1470 (86 units, report 5), 0.319 s per group (unit means 0.167-0.710 s; 0.228 s in the 58 units
    without Stage 1a survivors, 0.506 s in the 28 with), 11.1 units per hour (07:50-15:33 UTC; about 7 per hour in the
    two survivor clusters u1414-u1439 and u1385-u1394, 14-16 between them); 1305 Stage 1a survivors, 848 of the 854
    Stage 1b runs survive (6 rejected by (R6)), Stage 2 on one core (about 50 s per group), all k = 0.
  * B (r4c4): u724-u826 (103 units, report 25), unit means 136-603 ms per group, mean 209 ms (u725-u820: mean 191 ms,
    96.3% of the groups without a candidate essential subgroup); about 21 units per hour in the fast stretch
    (07:47-10:20 UTC) and 5.2 per hour since the survivors returned at u821 (Stage 2 on two cores); Stage 2 since
    report 24: 1192 results, 2.7-72.1 s (mean 18.6 s), all k = 0.
  * C (r4c4): u2836-u2957 (122 units, 07:49-15:36 UTC), mean 0.251 s per group (0.293 s in the 28 units with
    survivors, 0.239 s in the others), 15.4 units per hour (18.1 before the survivor block u2837-u2889, 13.0 in it);
    4631 Stage 1a survivors, the 3279 of 19 units all rejected in Stage 1b by (R5) (2.67 s per group).
* Round 26 (reports from 10:59-11:19 UTC on 7 December, after the outage of 2-7 December), code unchanged on the
  helpers (the class-based Omega_1 of `scripts/stage1a_omega.g` is used here from 7 December about 11:25 UTC, see
  `../r4c3_prof/README.md`):
  * A (r4c4): u1367-u1384 (18 units, report 6), 0.566 s per group (unit means 0.249-0.743 s; 0.584 s in the 17 units
    with Stage 1a survivors, 0.249 s in u1371), about 6 units per hour in the second survivor cluster (929 Stage 1a
    survivors in these 18 units); Stage 2 on one core, 51.8 s of CPU per group, all k = 0.
  * B (r4c4): u827-u855 and u857 (30 units, report 26), unit means 179-776 ms per group, mean 465 ms (518 ms in the 25
    units with survivors, 203 ms in the 5 without); about 5.8 units per hour on 2 December (Stage 2 on two cores);
    Stage 2 since report 25: 148 results, 3.5-79.8 s, all k = 0.
  * C (r4c4): u2809-u2835 (27 units, report 27, done 15:39-17:20 UTC on 2 December), 0.265 s per group, 15.6 units
    per hour, no Stage 1a survivor; the block u2837-u2889 is complete: all 4631 Stage 1a survivors rejected in
    Stage 1b by (R5), 2.69 s per group.
* Round 29 (reports from 15:30-15:57 UTC on 8 December):
  * C (r4c4, report 30): u2558-u2400 without u2401 (158 units, 474 000 groups, 2 232 Stage 1a survivors in 29
    units).  Stage 1a about 0.2 s per group in u2445-u2460 and 0.3-0.7 s in u2400-u2426; 22.5 units per hour until
    12 UTC, 10.5 after, 17.8 overall.  Stage 1b: 1 986 (R5) rejects (1.3-4.3 s, median 2.0 s), 71 (R6) rejects
    (3.6-7.2 s, median 5.0 s), 66 rejected by the e34.g pre-filter (1.2-3.5 s), 109 survivors (1.3-7.2 s, median
    4.0 s).  Stage 2: 109 results, all k = 0 and decided by the U-test, 0.9-20.1 s per group (median 9.2 s).
  * A (r4c3, report 1): all 97 units of 729#416 and #419 (u671-u767, 287 791 groups, from the stored descendants):
    312.4 ms per group for #416 (15 units, 237-379 ms) and 309.4 ms for #419 (82 units, 245-557 ms), 14.6 units
    per hour, no survivor.  The anupq units u423 and u427-u447: 436.7 ms per group (199-659 ms), about 9 units per
    hour, 2 696 Stage 1a survivors in 20 units.  Stage 1b of 17 of these units (2 267 lines): all rejected by the
    pre-filters (pattern32.g 1 463, e34.g 804).  Production u447 agrees line for line with A's Test J (639.9 s
    against 753.1 s of CPU).
  * B (r4c3, report 1): u1-u71 done, 155-1 638 ms per group (mean of the unit means 499 ms: 519 ms in the 66 units
    with survivors, 237 ms in the 5 without), 6.85 units per hour over 10.5 h (3.9 in 13:20-15:54 UTC), 16 510
    Stage 1a survivors.  u1-u11 (the units of the report): 381-1 155 ms per group (mean 571 ms).  Batch runner on
    u1-u11: Stage 1b 2 694 lines, 2 661 rejected by the pre-filters (e34.g 62.7%, pattern32.g 36.1%) and 2 by (R5),
    31 survive, 1.34 s per group (median 0.98 s); Stage 2 31 results, all k = 0 (29 complete, 2 INCOMPLETE),
    0.8-290 s per group (mean 85 s).
* Round 28 (reports from 06:37-06:57 UTC on 8 December):
  * B (r4c4, report 28): u910-u1055 (146 units), 142-370 ms per group (mean 218 ms: 257 ms in the 17 units with Stage 1a
    survivors, 213 ms in the 129 without); all of u910-u1100 (191 units) 217 ms, 6519 Stage 1a survivors, about 18.5
    units per hour with 4 workers. Batch runner: Stage 1b 6519 lines, 82 survive (6 rejected by the pre-filter),
    mean 1.71 s; Stage 2 82 results, all k = 0, mean 1.43 s.
  * C (r4c4, report 29): u2559-u2687 (129 units, 5701 Stage 1a survivors). In the survivor block u2709-u2632 (7704
    survivors): Stage 1b 1.3-5.0 s per (R5) reject (median 2.2 s), 409 survivors (1.7-9.9 s); Stage 2 0.9-9.9 s per
    group (366 by the U-test, 43 by the setup and the Borel loop). Stage 1a: 11.5 units per hour in the block, 24.7
    after it, 15.2 overall.
  * B (r4c3, first units): u1-u7 with 74-410 Stage 1a survivors per unit (1489 in all). Stage 1b of u1-u4 (633 groups):
    615 rejected (378 by the e34.g pre-filter, 236 by pattern32.g, 1 by (R5)), mean 1.4 s; Stage 2 of the other 18:
    8.6-289.8 s per group (mean 108 s), all k = 0. 30-47 minutes per unit, about 6-7 units per hour, the follow loop
    taking about as much CPU as Stage 1a.
  * Here: Stage 1a of the first 30 descendants of 729#416 (r4c3 u671) and of 729#419 (u686), from the stored
    descendants: all rejected, 1.0 s (#416) and 1.2 s (#419) per group on the loaded machine.
  * A (r4c4, report 8): u1201-u1326 (126 units, the last of its block; old Stage 1a code of c890a5e4), mean 392 ms per
    group, 11.1 units per hour with 4 workers; 840 Stage 1a survivors in 17 units. Stage 1b of 25 units: 1208 lines,
    all rejected by the pre-filter. Stage 2 of 14 units: 740 results, all k = 0. Whole block u1201-u2000: 4576
    Stage 1a survivors, 2935 Stage 1b survivors (1578 rejected by the pre-filter, 63 by (R6)), all k = 0.
  * B (r4c4, report 29): u1056-u1085 (30 units), 161-273 ms per group (mean 212 ms: 223 ms in the 19 units with
    survivors, 193 ms in the 11 without). Batch runner: Stage 1b 3312 lines, 6 survive, mean 1.58 s; Stage 2 6 results,
    all k = 0, mean 1.31 s.
* Round 27 (reports from 19:22-19:23 UTC on 7 December). From this round the helpers use the class-based Omega_1 of
  `scripts/stage1a_omega.g` in part (B from u864, C from u2792; A not yet), the filters of `scripts/e34.g` in Stage 2
  (A from 18:01, B from 17:59, C from 18:21 UTC) and the batch runner with the pre-filter before Stage 1b (A from
  18:43, C from 18:30, B from 19:22 UTC):
  * A (r4c4): u1327-u1366 (40 units, report 7), 0.444 s per group (unit means 0.161-0.866 s; 0.523 s in the 30 units
    with Stage 1a survivors, 0.206 s in the 10 without), 8.1 units per hour before the outage and 6.3 after it, 1502
    Stage 1a survivors. Stage 1b: 2514 lines, 2087 survive, 427 rejected (370 by the pre-filter, 57 by (R6)). Stage 2
    under the e34 filters: 935 results, 1.56 s per group (19.7 s before), all k = 0.
  * B (r4c4): u856 and u858-u909 (53 units, report 27), unit means 154-625 ms per group, mean 312 ms: old code (7
    units) 506 ms, class-based Omega_1 from u864 (46 units) 282 ms (417 ms in the 13 units with survivors, 229 ms in
    the 33 without; different units, so not a paired comparison). Stage 2: 990 groups on the old code, 18.7 s per
    group; 53 under the e34 filters, 3.0 s per group; all k = 0. About 9.3 units per hour without the outage.
  * C (r4c4): u2730-u2808 (79 units, report 28), no Stage 1a survivor; 0.307 s per group with the class-based
    Omega_1 (47 units) against 0.302 s with the old code (16 units), 14.1-15.7 units per hour. C's paired test on
    375 groups: the same lines, 9.8% faster.
  * A's unpaired test on 1500 r4c4 groups found the class-based Omega_1 7.6% slower, all of it in groups rejected
    with "no candidate essential subgroup". That path never reaches FS38_CharListPlus (reduce.g returns before rule
    (R3)), so its code is the same in both versions, and the difference must come from the load. A is asked to run
    a paired test before r4c3.

## Item 3: kept candidates are not tested again (scripts/stage1a_keep.g, 29 November 2026)

A timer profile of the code with items 1 and 2 (450 groups of r4c4 parents 17815, 17822 and 1083;
789, 737 and 425 ms per group) put about half of the time into the wrapper of item 2 for
presentations not seen before, and about a quarter into Aut(E). For a candidate E that the wrapper
keeps, FS38_Cheap then made the same tests again (covering pairs, order test through the series,
stability kernel, further radical test, the radical test in GL(E/Phi(E))); for a kept candidate read
from the store of item 2 it also computed Aut(E) again.

`scripts/stage1a_keep.g` (read by `scripts/stage1a.g` after `stage1a_cache.g`, switch FS39_KEEP_CACHE):

* the wrapper records the kept candidate (the same object E);
* while it is current, the tests of FS38_Cheap return their answers for a kept candidate at once;
* AutomorphismGroupPGroup( E ) returns the record computed by the wrapper, or, for a candidate read
  from the store, a record with |Aut(E)| (stored by the presentation of E) whose generators are
  computed only when (R3') needs them (FS38_IsCharUnderAut).

The candidate list, the reasons and the orders |Aut(E)| in the lines are the same.

* A/B (`ab3_picks_off.g`, `ab3_picks_on.g`; `ab3_off.txt`, `ab3_on.txt`; the on-run used the draft of
  the file, `keep_cache_draft.g` without the hooks marked (4)): the 430 groups of the picks r4c4 17815
  (100), 17822 (100), 1083 (60), 27277 (40), r3c4 100 and 2000 (30 each), `known` (6), the 23 r4c5
  groups with systems and 41 r3c5 survivors; 61 survivors in all. **0 lines different**. Time per
  group 1062 -> 959 ms (-10%): 17815 -14%, 17822 -6%, 1083 -3%, 27277 0%, r3c4 -10% and -5%, `known`
  -19%, r4c5 -13%, r3c5 survivors +8%.
* The production file itself (`ab3_picks_prod.g`, `ab3_prod.txt`): 200 groups (57 survivors), 0 lines
  different from `ab3_off.txt`.
* With FS39_EC_VERIFY (`verify3.g`, `verify3.txt`; 274 groups, 33 survivors): every decision read from
  the stores of item 2 computed again (2824), no difference, and the same 274 lines as `ab3_off.txt`.
  83 kept candidates were recorded by the wrapper and 56 read from the store; for 3 of these (R3')
  needed the generators of Aut(E).

### Item 4 (not used)

Aut(E) can be carried over from an earlier candidate with the same presentation (key1 of item 2)
through the isomorphism of the canonical pcgs (`aut_transport_draft.g`). In `verify3.txt` every one
of the 32 groups carried over was compared with the computed Aut(E) (order, image in GL(E/Phi(E)),
the generators being automorphisms): no difference. But only 32 of 305 computations of Aut(E) could be
saved, and the time on top of item 3 did not change measurably, so item 4 is not used.
