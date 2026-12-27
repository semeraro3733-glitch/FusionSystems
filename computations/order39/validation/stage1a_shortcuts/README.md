# Two shortcuts in Stage 1a with the same outcome (24 November 2026)

Script: `scripts/stage1a_shortcuts.g`, which sets the switch `FS38_CENTRIC_BY_FAITHFUL` and the hook
`FS38_ExtraOrderTest` of `FS38_Cheap` in `../order38/scripts/reduce.g`. Both default to the old
behaviour when the file is not read.

## Why

Helper C's r4c4 units u4477-u4489 cost 1.2-2.7 s per group, and the radical-chain test saved only
about 10% there. The timer profile of `FS38_Cheap` (`profile.g`, `profile.txt`) on samples of
u4479-u4481 and of r3c4 u737 (helper A's range) gives 1.6-2.1 s per group. The chain step (the
characteristic subgroups, the stability kernel and the radical-chain test) takes about 600-900 ms
of that, the Frattini step 190-470 ms, and Aut(E) 260-450 ms.

The fine timers (`fine.g`, `fine.txt`) split these steps further.

* **The Frattini step.** It is mostly the centralizer `C_S(E)` (190-400 ms per group). The test
  `C_S(E) <= E` rejected no candidate in the samples (`n_phi = n_centric`).
* **The chain step.** `FS38_CharList` takes 215-275 ms per group, the stability kernel
  300-400 ms, and the radical-chain test 60-75 ms. Of the candidates that reach the chain step,
  58-62% have type `3^2` (|N_S(E):E| = 9).

## The shortcuts

1. **Centralizer test only for elementary abelian E.** For E not elementary abelian, the faithful
   test (N_S(E)/E acts faithfully on E/Phi(E)) implies C_S(E) <= E. The reason: C_S(E) lies in
   N_S(E), and an element of C_S(E) outside E would act trivially on E, hence on E/Phi(E). Both
   tests come before any test that depends on centricity, so the kept candidates are the same.
   `fine2.txt` confirms on the samples that no candidate fails the centralizer test and passes the
   faithful test.

2. **The order of Aut(E) through characteristic series**, before the stability kernel and
   Aut(E). FS38_Cheap rejects a candidate of non-cyclic type unless `FS38_RequiredDivisor( type )`
   divides |Aut(E)|. For type `3^2` that divisor is 5.
   * The lemma (proof in the header of the script): if a prime r <> 3 divides |Aut(E)|, then every
     characteristic series of E has a factor F with d(F) >= ord_r(3).
   * So a chain through the covering pairs of `FS38_CharList( E )` whose factors all need fewer
     generators proves that r does not divide |Aut(E)|.
   * On the samples (`fine2.g`, `fine2.txt`) this test caught:
     * r4c4 parent 28972: 229 of the 293 candidates of type 3^2 that reach the chain step;
     * r4c4 parent 28975: 255 of 277;
     * r3c4 parent 14407: 420 of 420;
     * r4c4 parent 4: 42 of 43.
   * It cost 2-3 ms per group.
   * Every candidate it caught was rejected later by the old code anyway: by the stability kernel,
     or (1 + 1 + 80 + 4 of them) by the order test after Aut(E). None was kept. (`fine2.g` stops
     with an error if the order test passes after this test rejected.)

## A/B test

`ab_test.g` (as in `../radical_chains/`) ran Stage 1a, that is `FS38_Cheap` with the (R3a)
wrapper as in the units, with the shortcuts off and on. The two runs were concurrent. The samples:

* the first descendants of r4c4 parents 28972, 28975, 28977 (C's range), 1 and 7 (B's range),
  13309 and 27706;
* the first descendants of r3c4 parents 14407 and 14392 (A's range) and 57;
* the known groups (`data/groups/known.txt`);
* the r4c5 groups with systems;
* samples of the survivors of r3c5, r5c4, r4c4 and r3c4;
* samples of r4c5 and q9302.

Results (`ab_summary.txt`; the two runs concurrent, main session under load 6-8 on 4 cores):

* **535 groups, 0 lines different.** 107 of the lines are survivors with their kept candidates:
  20 in part 1 and 87 in part 2.
* **Part 1** (`ab_picks1.g`; 348 groups): -28% overall. The run stopped after the r4c5 groups
  with systems, at a bug of the harness for survivor files.
  * C's range (parents 28972, 28975, 28977): -36%, -28%, -22%.
  * B's range: parent 1 -3%; parent 7 (B's units u9-u12) -24%.
  * Middle of r4c4 (13309, 27706): -22%, -14%.
  * r3c4: parent 14407 (A's u737) -49%, parent 14392 (A's u721) -54%, parent 57 -29%.
  * Known groups -8%; r4c5 groups with systems -34%.
* **Part 2** (`ab_picks2.g`; 187 groups): -23% overall.
  * Survivors of r3c5 -14%, r3c4 -25%.
  * Survivors of r5c4 and r4c4: only 3 and 2 groups, because the files of survivors there hold
    only the codes of units computed in the main session.
  * Sample of r4c5 -23%; sample of q9302 -25%.
* The order test was called 579 times in part 2 and rejected 505 candidates.

Deployed in `scripts/stage1a.g` on 24 November 2026, about 06:20 UTC. New Stage 1a processes here
use it (the r6c3 units and q9302 workers started from then on); the helpers were told to take the
files for their next units.

## Follow-up measurements (24 November 2026, 06:15-06:25 UTC; `followup.txt`)

With the shortcuts on:

* **Helper B's next units** (u25, u40, u100, u300) cost 0.5-0.8 s per group. The chain step takes
  230-420 ms of that (no candidate passes it there), the candidates 140-190 ms, and the type of
  N_S(E)/E 60-120 ms.
* **The candidates.** The conjugacy classes of the quotients S/A take about 70% of
  `FS38_Candidates`. Canonical keys instead of list membership for the duplicates give the same
  list and no gain (`cands.g`).
* **`FS38_CharList`.** The base subgroups (centre, Frattini subgroup, the central series,
  C_E(E'), ...) take about 10 ms per candidate. The closure under intersections and products and
  the membership tests are cheap (`charlist.g`).
* **The stability kernel with the natural homomorphisms on N_S(E)**, reused for pairs with the same
  lower term: the same kernels, time mixed (+15%, -34%, -22%, +9%). Not used (`kernel.g`).
* **The type of N_S(E)/E.** For |N_S(E):E| = 9 the quotient took 25-38 ms per group. Reading the
  type off the generators of N_S(E) (the quotient is abelian of order 9; it is cyclic iff some
  generator has its cube outside E) takes 0.3-0.6 ms. In all 978 cases the type was the same
  (`micro.g`). Also, the Frattini index test |E:Phi(E)| >= |N_S(E):E|^2 needs only the index, and
  rejects many candidates of larger index before the quotient is formed. Both are in
  `FS38_TYPE_LATE` (`reduce.g`).
  * A/B test (`ab_picks3.g`, `ab3_off.txt`, `ab3_on.txt`; both runs with shortcuts 1 and 2):
    431 groups (102 survivors, the known groups and the r4c5 groups with systems), **0 lines
    differ**.
  * Time -3% overall. B's next units -3% to -6%; C's range -7%; r4c5 -8%; r3c4 and the samples of
    survivors -3% to +2% (noise).
  * Switched on in `scripts/stage1a_shortcuts.g` at about 06:45 UTC (item 3). The helpers get it
    with the request of round 14.

## At the helpers

* Helper C installed the shortcuts at 06:22:41 UTC on 24 November (839f63c). Its first unit with
  the new code is u4469.
* Before installing, C ran its own A/B test on 240 groups of its latest units (u4477, u4478,
  u4481, u4486): 0 lines differ, 1.75 -> 1.25 s per group (-28%; per unit -25%, -25%, -7%, -50%).
  The order test was called 2512 times and rejected 2275 candidates.
* Helper B installed the shortcuts at 06:17:01 UTC (839f63c; reduce.g, stage1a.g and
  stage1a_shortcuts.g written atomically). u29-u32 finish on the previous code; u33 and later use
  the new code.
  * B's own A/B test (06:18-06:25 UTC, 120 groups: descendants 1-60 of parents 1 and 10 of
    r4c4): 0 lines differ, also against its stored lines.
  * Time per group: parent 1 1783 -> 1733 ms (-3%), parent 10 1641 -> 1182 ms (-28%).
  * The order test was called 780 times and rejected 711 candidates.
* Helper A switched r3c4 to the new code at 06:26 UTC. It uses a separate working copy (not git)
  with the five files of 839f63c (reduce.g, stage1a.g, stage1a_shortcuts.g, radical_chains.g,
  r3a_rule.g); its other Stage 1a files equal those here. The partial units u716-u719 were
  resumed on the new code; u715 and below use it throughout.
  * A's own A/B test: 240 groups, 0 lines differ (10 survivors with identical codes, 25 (R3a)
    groups unchanged).
  * Time per group: u737 2.96 -> 1.19 s (-60%); u721 1.87 -> 0.88 s (-53%); u896 (10 survivors)
    -11%.
  * u905 +34%: its 25 (R3a) groups now get the characteristic check inside Stage 1a
    (r3a_rule.g, new in A's checkout), which A previously made after the fact.
* Helper B's first r4c4 units on the new code (message of 24 November, 08:51 UTC; mean Stage 1a CPU
  time per group):
  * u25-u32 (previous code, with the radical-chain test): 1251 ms (units 1196-1327).
  * u33-u39 (the shortcuts): 996 ms (units 947-1052).
  * -20% overall; -22% for u29-u32 against u33-u36.
* Helper B took FS38_TYPE_LATE at 08:55:13 UTC (u44 on). Its check on 120 groups (descendants 1-60
  of r4c4 parents 1 and 10): 0 lines differ in 7 runs, but no clear gain there. Back to back, old
  against new: parent 1 +3.3% / +5.5%, parent 10 -4.7% / -3.7% (repeat runs vary by about 4%).
  B's explanation: a candidate of index 27 or more that the type test rejected before now also
  pays for Phi(E). B reports the production means in round 14. A refinement to try: the type from
  the generators for index 9 only, with the type test first for larger indices.

* Helper A's production means (report 14, 24 November, 13:34 UTC; Stage 1a CPU time per group):
  old code 2.32 s (11177 groups: u720 and the old-code parts of u716-u719), new code 1.21 s (75823
  groups: u692-u715 and the new-code parts of u716-u719), -48%. The round-13 units u721-u737 (old
  code) took 2.73 s.

* Helper B's production means (report 14, 24 November, 13:35 UTC; Stage 1a CPU time per group):
  u25-u32 (with the radical-chain test) 1251 ms, u33-u43 (the shortcuts) 1006 ms, u44-u56
  (FS38_TYPE_LATE of 06:45 UTC) 1042 ms. On comparable units FS38_TYPE_LATE is a wash: u44-u45
  (parent 15) 1020 ms against 1023 ms for u40-u43 (parents 14 and 15). From u46 on the units hold
  many small parents with survivors (per-unit means 812-1332 ms), a different population.

* Helper C's production means (report 14, 24 November, 13:36 UTC; Stage 1a time per group): the
  31 units u4439-u4469 on the shortcuts 0.67 s (0.47-1.38 s), the 7 units u4470-u4476 just before
  1.29 s; u4460-u4469 0.71 s against u4470-u4479 1.51 s, partly the region (u4439-u4453 have no
  survivors); on the same groups C's A/B gave -28%.

## The refined FS38_TYPE_LATE (24 November 2026, 09:45 UTC)

The version of 06:45 UTC made the full Frattini index test |E:Phi(E)| >= idx^2 before the type
for every idx > 3. That also pays for Phi(E) for candidates which the type test would have
rejected first, and helper B saw no gain at r4c4 parents 1 and 10. Now there is only a free size
test |E| < idx^2 before the type, since |E:Phi(E)| <= |E|.
* With |E| <= |S|/idx, this rejects every idx >= 81, and for idx = 27 every E except those of
  order 729.
* The type is still read off the generators for idx = 9.
* The full Frattini index test comes after the type, as before.

A/B test against FS38_TYPE_LATE off (`ab_picks4.g`, `ab4_off.txt`, `ab4_on.txt`): 270 groups (61
survivors, the known groups and the r4c5 groups with systems), **0 lines differ**, -3%.
* Parents 1 and 10: -1% and 0% (no longer slower).
* Parents 14, 1772, 28972: -5%, -4%, -5%.
* r3c4 parent 14392: -8%; r4c5 groups with systems: -5%.

## The chain step without quotient groups, and the order test first (24 November 2026, from 13:15 UTC)

A finer profile of the chain step of `FS38_Cheap` (`chain_profile/fine3.g`, `fine3.txt`; 20 groups each of
helper B's u44 and u48, this session's u2343, helper C's u4469 and helper A's r3c4 u690; times under full
load) split it into FS38_CharList, the stability kernel and the radical-chain test. Per group:

| sample | total | CharList | kernel | radical chains | Aut(E) |
|---|---:|---:|---:|---:|---:|
| B u44 (parent 15) | 1021 ms | 225 | 146 | 118 | 0 |
| B u48 (parent 108) | 2866 ms | 72 | 81 | 200 | 1331 |
| u2343 (parent 17845) | 2259 ms | 446 | 248 | 323 | 646 |
| C u4469 (parent 28597) | 993 ms | 86 | 110 | 15 | 329 |
| A r3c4 u690 (parent 14363) | 944 ms | 326 | 210 | 0 | 0 |

Two changes with the same outcome followed (`scripts/stage1a_shortcuts.g`, items 4 and 5).

* **Item 4, FS39_KERNEL_CM.** `FS38_StabilityKernel` and the chain search of `FS38_ExtraRadicalTest`
  replace a subgroup C of N = N_S(E) by { c in C : [D', c] <= D } for characteristic subgroups D < D' of
  E, computed in the quotient of <C, D'> by D. The same subgroup is C itself when the commutators of the
  generators of C and D' lie in D, and otherwise C meets CentralizerModulo( N, D, x ) for the failing
  generators x of D'. Neither needs a quotient group.
  * `chain_profile/kernel2.g` computed both on every kernel of the five samples: 810 of 810 kernels
    equal, 15.2 s -> 1.3 s. 707 of 767 pair steps at u44, and all 1280 at r3c4 u690, need no
    CentralizerModulo at all.
  * A/B test (`ab_picks5_off.g`, `ab_picks5_on.g`, `ab5_off.txt`, `ab5_on.txt`, `ab_summary.txt`): the
    pick list of the earlier tests plus the five profile samples, 420 groups with 70 survivors, the
    known groups and the r4c5 groups with systems. **0 lines differ.** -10% overall, -7% to -21% on the
    r4c4 and r3c4 samples. Of the 28899 kernel steps of the "on" run, 25960 needed no CentralizerModulo.
  * Step check (`kcheck.g`, `kcheck_picks.g`, `kcheck_lines.txt`; 113 groups of the r4c4 parents 108,
    17845 and 15 and the r4c5 groups with systems, where the radical-chain search is used most):
    every call of the new step, in the kernel and in the chain search, compared with the quotient
    computation. 10276 of 10276 subgroups equal; the 113 lines equal those of the "off" run.
  * On by default since about 14:05 UTC on 24 November 2026.
* **Item 5, FS39_EARLY_ORDER.** The lemma of item 2 holds for any chain of characteristic subgroups, not
  only for chains through the covering pairs of FS38_CharList( E ). So before FS38_CharList, a chain with
  factors of Frattini rank below ord_r(3) is sought among a few cheap characteristic subgroups: the
  centre, Phi, the derived subgroup, Agemo_1, the lower central and lower exponent-3 central series,
  Omega_1(Z), Z(Phi), and their pairwise intersections and products. Any two members may be
  consecutive. If such a chain exists, r does not divide |Aut(E)| and the order test after Aut(E) would
  reject E.
  * `chain_profile/ocdag.g` (candidates reaching the order test, fresh copies of E so that nothing
    is cached):
    * the cheap list finds the chain for 163 of 163 at u44, for 440 of 440 at r3c4 u690, for 24 of
      24 at u4469, and for 289 of the 469 that the current test rejects at u2343;
    * it costs about half of FS38_CharList: 6.9 against 12.9 ms per candidate at r3c4 u690.
  * A/B test (`ab_picks6_ref.g`, `ab_picks6_on.g`, `ab6_ref.txt`, `ab6_on.txt`, `ab_summary.txt`; both runs
    with item 4 on): the same 420 groups. **0 lines differ.** The time is the same overall (-0%):
    -13% and -8% on the r3c4 samples, -8% on the r4c5 groups with systems, between -6% and +4% (mean
    about 0) on the r4c4 samples. The early test decided 4396 of the 5137 order tests; the other 741
    went on to FS38_CharList, which rejected 471 of them.
  * On by default since about 14:17 UTC on 24 November 2026 (it helps r3c4 and costs r4c4 nothing
    measurable).
* At the helpers (items 4 and 5, fcb6abc):
  * Helper C installed fcb6abc at 14:24:31 UTC. Its side-by-side test on 180 groups of u4455, u4459
    and u4461 compared 2936ff5, fcb6abc and its stored lines: 0 lines differ. 0.63 -> 0.53 s per
    group (-15%; per unit -13%, -18%, -16%). The early order test was called 234 times and rejected
    224 candidates. u4427 is its first unit on fcb6abc.
  * Helper A switched r3c4 to fcb6abc (reduce.g, stage1a_shortcuts.g and radical_chains.g in its working
    copy; stage1a.g and r3a_rule.g unchanged) at about 14:28 UTC; the runner was stopped at 14:27:51
    UTC, shells first, with clean partial units. Lines on 839f63c: u685 1-663, u686 1-971, u687 1-1735,
    u688 1-2190; the rest of these units and every unit from u684 down use fcb6abc. A's own A/B, run in
    a separate test copy on the same 240 groups as before: 0 lines differ (from the stored lines and
    from the 839f63c run), survivor codes identical. Time per group, 839f63c -> fcb6abc: u737 1.19 ->
    0.81 s (-32%), u721 0.88 -> 0.59 s (-33%), u896 1.26 -> 1.13 s (-10%), u905 2.16 -> 2.27 s (+5%,
    dominated by the (R3a) characteristic check). Against the original code: -72%, -68%, -20%, +41%.
  * Helper B installed fcb6abc at 14:39:30 UTC (`git checkout FETCH_HEAD` of the three files, the shells
    that start GAP paused for under a second). Its A/B on 254 groups (parents 1, 10 and 108 of r4c4,
    27 survivors): 0 lines differ between the runs and from the stored lines (u1, u21, u48). Time per
    group 2019 -> 1822 ms (-9.8%): parent 1 -3.3%, parent 10 -15.3%, parent 108 -10.7%. u64 is its
    first unit on fcb6abc.
  * Helper B's production means by code (message of 17:57 UTC; r4c4, mean Stage 1a time per group):
    u44-u60 (2d44b77d) 1078 ms, u61-u63 (2936ff5) 937 ms, u64-u72 (fcb6abc) 787 ms (the units from u46
    on hold many small parents with survivors). About 4.2 units per hour against 3.1 before. With
    W1B=2 and W2=2 its follow loop cleared the backlog by 17:57 UTC: Stage 1b for 1017 groups (mean
    3.9 s) and Stage 2 for 245 groups (about 190 per hour, against about 46 with one group at a time on
    the code from before 2936ff5), with no new timeouts.
  * Helper C's production means (report 15, 28 November; r4c4 units without survivors, so the stretches
    are comparable): fcb6abc (u4427 down to u4372, 56 units) 0.41 s per group (0.36-0.46), 2936ff5
    (u4428-u4431) 0.47 s, the shortcuts of 839f63c (u4432-u4438) 0.55 s. Stage 2 since report 14: 223
    results, mean 31 s, all complete, 0 systems.
  * Helper B's production means (report 15, 28 November): u64-u77 (fcb6abc, 14 units, 42000 groups)
    861 ms per group, against u44-u60 (2d44b77d) 1078 ms and u61-u63 (2936ff5) 937 ms (the units from
    u46 on hold many small parents with survivors).
  * Helper A's production means (report 15, 28 November; r3c4):
    * fcb6abc on u661-u684: 72000 groups, 0.76 s per group (per unit 0.63-1.16 s).
    * 839f63c on u689-u715: 81000 groups, 1.22 s.
    * On the same units with both codes (u685-u688): 839f63c parts 1.26 s, fcb6abc parts 0.77 s (-39%).
    * Against the original code (cdc67e8) on u720-u737: 2.70 s, so -72% in all.
    * About 6 units per hour with 4 workers.
  * Round 16 (29 November, reports of 07:00-07:01 UTC):
    * Helper A (r3c4, fcb6abc): u599-u660, 62 units (186000 groups), 0.61 s per group (0.44-1.74 s per
      unit), about 7.7 units per hour.
    * Helper B (r4c4, fcb6abc): u78-u101, 24 units (72000 groups), 1128 ms per group against 861 ms
      for u64-u77 with the same code (other parents), about 3.0 units per hour (the follow loop's
      Stage 1b and 6 GB Stage 2 groups share the cores).
    * Helper C (r4c4, fcb6abc): u4295-u4371, 77 units, 0.47 s per group (0.36-0.53 per unit), about
      9.5 units per hour.
    * B and C installed the Stage 2 update 19a4d93c after old-versus-new tests (B: 5 groups, the same
      results and logs, r4c4.299753 725 s -> 380 s; C: 14 groups, the same results and logs, 16 checks
      of the table route against the descent, all the same).
