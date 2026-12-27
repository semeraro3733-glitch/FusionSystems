# Aut(P) and Out(P) of 3^{1+2}_+ x 3^k from the first such subgroup of the process (scripts/autcache.g, 9 December 2026)

## Why

After the two changes of `validation/flag_check_once/README.md`, a slow q425 group (r4c3, descendants of 729#425)
spent most of its remaining Stage 2 time (about 65 s) on two classes of proto-essential subgroups
P = 3^{1+2}_+ x 3^4 with automizer candidates: about 18 s each, almost all of it Aut(P) (autpgrp) and Out(P)
(the quotient of the model of Aut(P), of degree 2184, by Inn(P), through a permutation representation of degree
972).  The q425 groups waiting for Stage 2 all have such classes, and all these P are isomorphic.

## The lemma

Let X be a 3-group of order 3^n (n >= 4) with |X'| = 3, |Z(X)| = 3^(n-2) and exponent 3.  Let x1, x2 represent a
basis of X/Z(X) and e1, ..., ek (k = n - 3) a basis of Z(X)/X'.  Then z = [x1, x2] generates X', and x1, x2, e1,
..., ek generate X subject to the relations of 3^{1+2}_+ x 3^k.  So for two such groups X, X0 of the same order the
map on these generators extends to an isomorphism phi : X -> X0.

Proof.  X' has order 3 and is normal, so it is central; the commutator map is an alternating form on
X/Z(X) = 3^2 with values in X', non-zero as X is not abelian, so [x1, x2] <> 1.  Z(X) has exponent 3, so it is
elementary abelian and <e1, ..., ek> is a complement of X' in it.  H = <x1, x2> has H' = X' and H/H' of order 9,
so |H| = 27 and H = 3^{1+2}_+ (exponent 3).  H meets <e_i> trivially (an element of H in Z(X) lies in
Z(H) = X'), and H<e_i> has order 27 * 3^k = |X|, a central product which is direct.  The same holds in X0, and an
isomorphism of the factors gives one of the products.

## The code

`scripts/autcache.g` installs, after the hooks of `scripts/extraspecial.g` (3^{1+2n}_+) and of `scripts/stage2.g`
(UT_3(27)), a hook `FS_Options.autHandleHook` of the package (`FS_AutHandle`):

* `FS39_HeisenbergProductGens( X )` recognises X as in the lemma and returns x1, x2 (from `ModuloPcgs( X, Z(X) )`)
  and e1, ..., ek (from `ModuloPcgs( Z(X), X' )`), or fail;
* the first such X of each order met in the GAP process is registered and its handle is computed as usual;
* for a later X of the same order, the handle h of X is that of the registered X0 (h0) conjugated by phi: the same
  model and Inn (phi maps inner automorphisms to inner automorphisms), `to( a ) = to0( phi o a o phi^-1 )`,
  `from( x ) = phi^-1 o from0( x ) o phi` (maps composed from right to left), the generators of Aut(X) and the records `glAutos`/`agAutos` used by
  `FS_FrattiniActionData` transported the same way, and `h.out := FS_OutData( X0 )`.

The package and the scripts use a handle only through `to`, `from`, `model`, `inn`, `group` (its generators),
`autrec.glAutos`/`agAutos` and `out` (the homomorphism q of the model onto Out(P) and its image Mbar, which do not
refer to P).  No script stores data that depend on P in the handle or in `h.out` (checked by grep of
`order38/scripts`, `order39/scripts` and the package, 9 December 2026).

`FS39_AUTCACHE := false` before reading `scripts/stage2.g` switches it off.

## Checks

1. `unit.g` (`unit.out`): the proto-essential candidates of type 3^{1+2}_+ x 3^4 from Stage 1a of q425.312132,
   312116, 312131 and 312117 (16 subgroups; the first is registered, the other 15 get transported handles).  For
   each, against the handle computed directly for a new subgroup object:
   |Aut(P)| (5 569 928 873 533 440 for all), `from` gives automorphisms on 30 random model elements and is a
   homomorphism, `to( from( x ) ) = x`, `from( to( a ) ) = a` for the generators of Aut(P) of the direct handle and
   for the automorphisms induced by N_S(P), Inn(P) (order 9), |Out(P)|, and the automizer candidates of
   `ProtoEssentialAutomizerCandidates( S, P, rec( candidates := FS39_Stage2Candidates ) )` with both handles
   (closures of orders [27, 216] for 8 of the subgroups, none for the other 7).  All 15 agree; 0 failures.
   With the cached handle the candidates take 0.3-0.7 s instead of about 18 s.
2. Stage 2 of six q425 groups in one GAP process with the cache (`stage2/`, run by `stage2/run_s2.sh` at 07:39 UTC
   with the prepared `scripts/stage2.g`): q425.312132, 312116, 312131, 312117, 312118 and 312272.  Each log is
   identical to its official log `logs/stage2_q425.<i>.log` up to the times and the first line, with 0 systems as
   before.  11 handles came from the cache: the second class 3^{1+2}_+ x 3^4 of the first group and both classes
   of each later group.  Times on the loaded machine (load about 18 on 4 cores): 160.6 s for the first group, which
   registers the subgroup and still makes the one descent check of `FS39_FLAG_CHECK_ONCE`; then 23.7-28.6 s for each
   of the other five.  With the two changes of `validation/flag_check_once/` alone such groups took 64-68 s, and
   82-199 s in the official runs.
3. `check8.g` (`check8/`, 07:36-08:10 UTC): Stage 2 of the eight groups with systems of `validation/tuples_1.2.11/`
   in one GAP process with the cache and the two changes of `validation/flag_check_once/`.  The cache was used
   42 times; the first subgroups registered had orders 243 and 81.  Every group has the same number of systems as
   its official result and as the check of FusionSystems 1.2.11: r2c8.3 7, r3c4.124374 1, r3c4.116444 3, known.3 2,
   r4c5.23638 4, r4c5.23620 10, r4c4.6981759 15 and r4c4.6984357 52 (`python3 validation/autcache/cmp.py
   validation/autcache/check8/results.txt`).  The descriptions of the systems are the same for seven of the groups.
   For r4c5.23638, three of the four descriptions name the automizer of the essential subgroup 3^5 #62
   (= 3^{1+2}_+ x 3^2, whose handle came from the cache) with the factors in the other order: "D8 x SL(2,3)" for
   "SL(2,3) x D8" (twice) and "QD16 x SL(2,3)" for "SL(2,3) x QD16".  These are the same groups.
   `StructureDescription` lists the factors in an order that depends on the generators of the group, and the
   generators of Aut(E) here are the transported ones.  The times are those of the 1.2.11 check or less; the official
   time of known.3 (131 s) is from a run on 17 November with the code of that time.
4. The batch runner `scripts/stage1b2_batch.g` (Stage 1b and Stage 2 in one GAP process, as in the follow loops)
   with the cache (`batch/`, 07:53-08:16 UTC): q425.312101, 312179, 312180, 312233, 312234 and 312102 of the unit
   u105, in a scratch copy of `order39` with its own `data/groups/q425.txt` (the real one holds only the groups still
   to do) and its own `logs/`; `batch/run_batch.sh` repeats it with the scripts as deployed, and
   `batch/cmp_batch.sh` compares (`batch/compare.txt`).  The six Stage 1b lines (`batch/part.txt`) are those of
   `data/stage1b/q425*.txt` in every field but the time: 312101 and 312102 rejected by pattern32.g, the other four
   survive.  The four Stage 2 logs (`batch/logs/`) are the official ones up to the times, with 0 systems as before.
   The cache was used 15 times.  Times: 173.3 s for 312179 (the first group: it registers the subgroups and makes the
   descent check of `FS39_FLAG_CHECK_ONCE`), then 26.9 s, 10.2 s and 10.3 s, against 225-243 s in the official runs
   of 8 December; the setup of 312180 took 11.0 s instead of 229.3 s, its Borel step 15.9 s as before (13.7 s).
   In this run the new `scripts/autcache.g` was read after `scripts/stage1b2_batch.g`, so its hook came after
   those of `extraspecial.g` and of `stage2.g`, as when `scripts/stage2.g` reads it: nothing after that point of
   `scripts/stage2.g` sets `FS_Options.autHandleHook` (grep of `order38/scripts`, `order39/scripts` and the package).
   If a process read `scripts/common.g` (which reads `extraspecial.g`) again after `scripts/stage2.g`, the cache
   would simply be off; no runner does.

## Deployment

On by default from 08:21 UTC on 9 December 2026: `scripts/stage2.g` reads `scripts/autcache.g` after
`scripts/outdata_smaller.g` with `FS39_AUTCACHE := true` unless it is already bound.  Running processes keep the
code they read; the follow loops start a new GAP process for each batch and pick it up there.
