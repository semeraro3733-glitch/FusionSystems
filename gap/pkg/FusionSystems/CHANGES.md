# Changes of the GAP package FusionSystems

## 1.1.1 (6 November 2026)

* `ProtoEssentialSubgroups`: Gautam's theorem gives the essential subgroups
  only up to F-conjugacy (an essential subgroup is F-conjugate to a
  proto-essential member of `CentralSeriesCentralizers(S)`), not up to
  S-conjugacy.  The candidates passing the tests are now closed under
  Aut(S) and under the automorphism groups of proto-essential overgroups
  (`FS_GautamClosure`, Gautam's Algorithm 3.9), instead of discarding the
  Aut(S)-orbits which leave the candidate list.  Option `closure := false`
  restores the old behaviour.  New function `FS_IsProtoEssentialByTests`.
  For the groups of order 3^8 the closure was computed separately for all
  groups where the list of proto-essential subgroups is used and gives the
  same lists (`order38/scripts/closure_check.g`), so the classification is
  unchanged.

## 1.1.0 (4 November 2026)

The version used for the classification of the saturated fusion systems on
the groups of order 3^8 (`order38/paper/paper.pdf` in the repository).

* `BorelSubgroups`: classes of 3'-subgroups of prime power order of
  Aut(S)/O_p(Aut(S)) are lifted inside one fixed Sylow subgroup per prime
  (paper, Lemma 3.4) instead of through a Hall subgroup of each preimage
  (BorelSubgroups of SmallGroup(6561,1387224): 48 s instead of 489 s).
* The B-classes of proto-essential subgroups and the groups Aut_B(P) are
  computed from the permutation action of Aut(S) on the S-classes of
  proto-essentials (`FS_ProtoClassAction`, paper, Lemma 3.13), for
  complements of order at least `FS_Options.classActionBound` (default 16).
* Automizer candidates from t-closures (`lib/closures.gi`): closures of
  Out(P) through those of Out(P)/O_p(Out(P)) (paper, Lemmas 3.6, 3.7); the
  Borel compatibility test sorts the groups N_A(T) into W-classes once
  (paper, Lemma 3.10) and is done at one representative of each
  Aut(S)-class of proto-essentials (paper, Lemma 3.14); caches of the last
  `FS_Options.closureKeyCache` orders.
* Restriction groups (extension axiom, paper, Lemmas 3.8, 3.9) bound the
  normaliser of Out_S(P) in a candidate; the earlier choice of the
  p'-parts from a fixed closure, which lost candidates, is corrected.
* Isomorphism test: compares F-classes of genuinely essential subgroups (two
  systems with different numbers of stored S-class representatives of the
  same F-class were declared non-isomorphic).
* The saturation test runs only over the subgroups of the essential subgroups
  (paper, Proposition 3.11).
* `FS_Diagnostics` records every incomplete enumeration of automizer
  candidates.
* No syntax warning when the package is loaded (`FS_CandidatesInGroup` is
  declared in `candidates.gd`).

## 1.0.0 (16 October 2026)

First version: a GAP implementation of the algorithms of Parker and
Semeraro (Math. Comp. 90 (2021), arXiv:2003.01600) with Gautam's search for
essential subgroups (arXiv:2607.24674) and a saturation test which does not
construct the fusion graph.
