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

The next step for the survivors is therefore to carry Aut(E) itself over between candidates with the
same presentation (task in progress).

## Files

* `ab2.g`: the A/B script for q425 (units 95, 40, 103, 60 groups each; AB_V = "plain" or "lazycc").
* `ab2_plain.txt`, `ab2_lazycc.txt`: its outputs (lines idx;Stage 1a line;ms, then totals and
  counters).
* `ab2b_plain.txt`, `ab2b_lazycc.txt`: the same for unit 101.
* `ab9.g`: the A/B for p9 through FS39_Run9UnitB (`validation/c3gen/stage9b.g`).
* `ab9_*.txt`: its outputs (Stage 1a lines, survivors, prefilter lines).
* `prof9.g`, `prof9_6010.txt`: the timer profile.

## Switches

* `FS39_Q425_LAZY := false` before `validation/r4c3_425/unit425b.g` is read, or `FS39_P9_LAZY := false`
  before `validation/c3gen/stage9b.g` is read: Stage 1a as before.
* `FS39_LZ_SIZES := false` before `scripts/stage1a_lazy.g` is read: no store of |Aut(E)|.
* Reading `scripts/stage1a_lazy.g` installs FS39_CheapLazy as FS39_CheapPlain, the function that
  FS38_Cheap calls through the (R3a) wrapper of `scripts/r3a_rule.g`; the function of reduce.g stays
  available as FS39_CheapLazyOrig. Use it with FS39_CHAIN_CACHE = false when
  `scripts/stage1a_cache.g` is read (its chain cache computes Aut(E) for every new candidate in
  pass 1).
