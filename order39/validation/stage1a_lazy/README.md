# Stage 1a in two passes (9 December 2026)

`scripts/stage1a_lazy.g` replaces FS38_Cheap (Stage 1a, `../order38/scripts/reduce.g`) by
FS39_CheapLazy. It makes the same decisions with less work when most groups are rejected by
rule (R3) or keep no candidate. From 9 December 2026, 10:40 UTC, the units of the families q425
(`validation/r4c3_425/unit425b.g`) and p9 (`validation/c3gen/stage9b.g`) use it, together with the
candidate cache of `scripts/stage1a_cache.g` (its chain cache off). Units already running when it was
installed finish with the old code; the decisions are the same.

## Why

In FS38_Cheap every candidate E goes through the cheap tests and then through the
automorphism step:

* |Aut(E)| by autpgrp;
* rejection if |Aut(E)| is a power of 3 or is not divisible by FS38_RequiredDivisor(type);
* the radical test with the generators of Aut(E).

Only after the loop does it apply (R3), (R3') and (R3a) to the candidates kept. A profile of 60
groups of q425 (unit 95) gave:

* autpgrp took 64 of the 109 s;
* in 31 of the 60 groups no candidate was kept ("no candidate essential subgroup");
* of the other 29 groups, 21 were rejected by (R3') and 8 survived.

In the 31 groups without a kept candidate the automorphism step only showed that no candidate
survives. Rule (R3) applied to the waiting candidates decides these groups with fewer autpgrp calls.

## What changes

FS39_CheapLazy makes two passes:

1. Every candidate goes through the cheap tests as in FS38_Cheap. The elementary abelian
   candidates kept by the GL tables are kept; the others wait for the automorphism step.
2. Rule (R3) is tried before the automorphism step. For each W in FS38_CharList(S), in order,
   the waiting candidates that do not have W in their own list FS38_CharList(E) are the
   "blockers" of W. These alone go through the automorphism step, until one of them is kept. If
   none is kept, the group is rejected with the reason "characteristic subgroup of order |W| in
   all candidates [(R3) before the automorphism step; k of n candidates decided]".
3. Otherwise the remaining candidates go through the automorphism step in their order. From there
   on it is FS38_Cheap word for word: "no candidate essential subgroup", (R3), (R3'), (R3a), or
   survival with the same records.

In addition, for |E| > 3^6 the order |Aut(E)| is kept in a store under the presentation of E
(|E| and CodePcgs of the canonical pcgs of E relative to the family pcgs of S; two candidates with
the same key are isomorphic). The size tests of a candidate with a known presentation use the
stored order instead of autpgrp. Aut(E) itself is computed only when the radical test needs it,
and its order is then compared with the stored one (an error if they differ). FS38_AutSizeCache
serves |E| <= 3^6 as before.

## Why the decisions are the same

The candidates kept by FS38_Cheap are exactly those kept by the automorphism step, together with
the elementary abelian ones. Suppose no blocker of W is kept in step 2. Then each kept candidate E
contains W and has W in FS38_CharList(E). So either (R3) holds for W, or no candidate is kept at
all. In the first case W is characteristic in S, contained in every candidate and characteristic in
each of them; by Alperin's theorem W is then normal in every saturated fusion system on S whose
essential subgroups are among the candidates, which contradicts O_3(F) = 1. FS38_Cheap rejects the
group in both cases, with the reason "no candidate essential subgroup" or "characteristic subgroup
of order |W'| in all candidates" for the first W' that works. This is the argument of
`scripts/cheap_defer.g` (a rejection by (R3) for a superset of the candidates is valid).

So the decisions are those of FS38_Cheap. The lines differ only in the reason given for such
rejections, and a group that survives has the same line (the same candidates and records).

## Check

All runs were made on this machine under its usual load (about 20 processes on 4 cores), the two
variants of each comparison side by side. "plain" is Stage 1a as the units ran it before (FS38_Cheap
with the (R3a) wrapper, in the context of `scripts/stage1b2_batch.g`); "lazycc" reads
`scripts/stage1a_cache.g` with FS39_CHAIN_CACHE = false and then `scripts/stage1a_lazy.g`.

**q425** (`ab2.g`; the first 60 groups of a unit that are not on the I.2-4 lists):

| unit | groups | survive | plain (s) | lazycc (s) | ratio |
|---|---:|---:|---:|---:|---:|
| 95 | 60 | 8 | 122.4 | 50.5 | 2.4 |
| 40 | 60 | 60 | 235.1 | 225.7 | 1.04 |
| 101 | 60 | 0 | 159.6 | 94.1 | 1.7 |
| all | 180 | 68 | 517.0 | 370.4 | 1.4 |

* Every one of the 180 groups has the same status in both variants.
* The 68 survivor lines are identical: the same candidates with the same records.
* 31 rejections (all in unit 95) name the subgroup with the note "[(R3) before the automorphism
  step; k of n candidates decided]". The other 81 rejection lines are identical.
* By kind of group:
  * the rejected groups of unit 95 took 102.7 s plain and 39.9 s lazycc (2.6 times faster);
  * the 60 groups of unit 101 are all rejected by (R3') ("(automorphisms)"), where the early (R3)
    cannot apply. They gain from the store of |Aut(E)| (375 orders read from it, 117 computed) and
    from the candidate cache (199 hits, 41 misses);
  * survivors gain little, because every kept candidate needs Aut(E) for the radical test.
* Units 95 and 40 ran in one process (`ab2_plain.txt`, `ab2_lazycc.txt`). The run was meant to go on
  with unit 103, but the input of that unit had been removed when the unit finished at 09:56 UTC, so
  both processes stopped there with an error, after the 120 groups; unit 101 was run instead
  (`ab2b_*.txt`).

Over the 9 units of q425 finished here so far, 36% of the groups survived Stage 1a (0% to 100% by
unit), so a unit gains between about 4% and a factor 2.6.

**p9** (`ab9.g`: FS39_Run9UnitB of `validation/c3gen/stage9b.g`, i.e. Stage 1a and the prefilter of
Stage 1b for the survivors, on the first 40 lines of the residuals of 2187#6010 and 2187#9134):

| parent | groups | survive | plain (s) | lazycc (s) | ratio |
|---|---:|---:|---:|---:|---:|
| 2187#6010 | 40 | 0 | 76.3 | 65.1 | 1.17 |
| 2187#9134 | 40 | 40 | 152.3 | 141.0 | 1.08 |

* The Stage 1a lines are the same except for 29 rejections of 6010 that carry the note.
* The survivor files (`ab9_9134_*_codes.txt`) are identical.
* The 40 lines of the prefilter (`ab9_9134_*_pre1b.txt`) are identical up to the times.
* In 6010 the early (R3) never saved an automorphism group (no candidate was left undecided), so the
  gain there comes from the store of |Aut(E)| and the candidate cache.

A timer profile of Stage 1a on 30 groups of the 6010 residual (lines 101-130, 25 survivors; `prof9.g`,
`prof9_6010.txt`) shows where the time of the survivors goes:

| step | s |
|---|---:|
| Aut(E) (autpgrp) | 71.8 |
| radical test | 24.6 |
| chain | 11.4 |
| candidates | 10.1 |
| Frattini | 4.6 |

The next step for the survivors was therefore to carry Aut(E) itself over between candidates with the
same presentation (next section).

## Aut(E) carried over (from 9 December 2026, 10:57 UTC)

A kept candidate needs Aut(E) for the radical test, and the kept candidates of the groups of a unit often
have the same presentation (the key of the store of |Aut(E)|). Since 10:57 UTC on 9 December,
`scripts/stage1a_lazy.g` carries Aut(E) itself over from the first candidate with the same key in the
GAP process (`FS39_LZ_TRANSPORT`, on by default):

* Two candidates E and E' with the same key have the same pc presentation, so c_i -> c'_i (their
  canonical pcgs) is an isomorphism phi: E -> E'. The automorphisms of E' are the maps phi^-1 alpha phi
  (maps on the right), for alpha in Aut(E).
* The store keeps |Aut(E)|, glOrder, agOrder and, for each generator alpha in glAutos and agAutos of the
  record of autpgrp, the exponent vectors of alpha(c_i) with respect to c. The record for E' gets the
  automorphisms with the same exponent vectors with respect to c'.
* The tests use only these generators and the orders: the radical test FS38_RadicalTestGL, the test of
  (R3') (FS38_IsCharUnderAut), (R3a) and the characteristic-subgroup test of the prefilter of Stage 1b.
  So the decisions and the lines are those of autpgrp.
* The store holds up to 4000 presentations and is then emptied. Records of autpgrp marked "deferred"
  (`scripts/cheap_defer.g`) are not stored, and nothing is carried over once AutomorphismGroupPGroup is
  no longer the function it was when the file was read.

**Check.** With FS39_LZ_TVERIFY := true, each Aut(E) carried over is also computed by autpgrp and
compared: the same order, the same image in GL(E/Phi(E)), and each generator an automorphism of E'.

* p9, 2187#9134, lines 1-40 (40 survivors): 87 of 87 agree. The Stage 1a lines, the survivors and the
  prefilter lines are those of the runs above (`ab9_9134_tv*.txt`); autpgrp ran 55 times instead of 142.
* q425 unit 40 (60 survivors): 122 of 122 agree, and the 60 Stage 1a lines are those of the plain run
  (`ab2_u40_tv.txt`).

**Timing.** "lazycc" is the two-pass version without the transport and "lazyt" the version with it.
The two ran side by side; the times are the CPU times of Stage 1a. In each pair the Stage 1a lines, the
survivors and the prefilter lines are identical.

| sample | groups | survive | lazycc (s) | lazyt (s) | ratio | autpgrp calls |
|---|---:|---:|---:|---:|---:|---|
| 2187#9134, lines 41-80 | 40 | 19 | 70.7 | 50.3 | 1.41 | 105 -> 43 |
| 2187#6010, lines 101-130 | 30 | 25 | 121.3 | 92.2 | 1.32 | 96 -> 60 |
| q425 unit 40, first 17 groups | 17 | 17 | 55.3 | 32.8 | 1.69 | |

* In 2187#9134 the 21 rejected groups gain as much as the 19 survivors (34.4 -> 22.2 s and 36.3 ->
  28.1 s): they are rejected by (R3'), which also needs the generators of Aut(E).
* q425: the pair on units 40 and 95 (120 groups, `abq_*.txt`) was still running when the transport was
  installed. Its first 17 groups (unit 40, all survivors) have identical lines in both variants.

## Files

* `ab2.g`: the A/B script for q425 (units 95, 40, 103, 60 groups each; AB_V = "plain" or "lazycc").
* `ab2_plain.txt`, `ab2_lazycc.txt`: its outputs (lines idx;Stage 1a line;ms, then totals and
  counters).
* `ab2b_plain.txt`, `ab2b_lazycc.txt`: the same for unit 101.
* `ab9.g`: the A/B for p9 through FS39_Run9UnitB (`validation/c3gen/stage9b.g`).
* `ab9_*.txt`: its outputs (Stage 1a lines, survivors, prefilter lines).
* `prof9.g`, `prof9_6010.txt`: the timer profile.
* `ab2t.g`, `ab9t.g`: the A/B scripts with the variants "lazycc" (no transport) and "lazyt" (with it;
  AB_TV = true for the comparison with autpgrp).
* `ab9_9134_tv*.txt`, `ab2_u40_tv.txt`: the runs with the comparison.
* `abt_9134_*`, `abt_6010_*` (p9): the timing pairs (the q425 pair `abq_*` follows when it has finished).

## Switches

* `FS39_Q425_LAZY := false` before `validation/r4c3_425/unit425b.g` is read, or `FS39_P9_LAZY := false`
  before `validation/c3gen/stage9b.g` is read: Stage 1a as before.
* `FS39_LZ_SIZES := false` before `scripts/stage1a_lazy.g` is read: no store of |Aut(E)|.
* `FS39_LZ_TRANSPORT := false` before `scripts/stage1a_lazy.g` is read: Aut(E) by autpgrp for every
  candidate that needs it (as from 10:40 to 10:57 UTC on 9 December). `FS39_LZ_TVERIFY := true`: the
  transport with the comparison against autpgrp.
* Reading `scripts/stage1a_lazy.g` installs FS39_CheapLazy as FS39_CheapPlain, the function that
  FS38_Cheap calls through the (R3a) wrapper of `scripts/r3a_rule.g`; the function of reduce.g stays
  available as FS39_CheapLazyOrig. Use it with FS39_CHAIN_CACHE = false when
  `scripts/stage1a_cache.g` is read (its chain cache computes Aut(E) for every new candidate in
  pass 1).
