# wquot.g and wquot2.g: the exact W-conjugacy test inside the package (14 December 2026)

`../q425_trivial_borel/wquot.g` makes two conjugacy tests of the FusionSystems package exact. It uses the lemma of
`../q425_trivial_borel/hypbound3.g` (Lemma 4 of `../q425_trivial_borel/notes.md`; the statement and proof are in the
header of `wquot.g`):

> Let M be the model of Aut(P), T a p-subgroup of M, W = N_M(T) and Q = O_p(W). Let X, Y <= M have T as a normal
> Sylow p-subgroup, with Hall p'-subgroups H_X and H_Y. Then X and Y are conjugate in M if and only if they are
> conjugate in W. This holds if and only if |X| = |Y| and the images of H_X and H_Y in W/Q are conjugate in W/Q.

W/Q is small, so the test is cheap. The two uses are:

- **FS_SameLayerInvariant( h, Y1, Y2 )** ("false if they cannot be conjugate in the model"). First the package's
  own test runs. Then, if T = h.closureNT.T is a normal Sylow p-subgroup of Y1 and Y2, the answer is the exact
  test. This function precedes RepresentativeAction( W, Y1, Y2 ) in FS_ClosureMeetsAutB, FS_SylowNormalizerClass
  and FS_BorelCompatibleCandidates. So those searches now run only for pairs that are conjugate. A search that has
  to fail enumerates a W-orbit; it took more than 466 s of CPU for one pair of p9.30641
  (`../p9_30641/probe7.out`).
- **FS_ClosureMeetsAutB( h, NKT, T, AutB )**. The exact test replaces RepresentativeAction, after the package's
  invariant test. Where the lemma does not apply, the old path is kept.

Only negative answers are replaced. A positive answer still goes to RepresentativeAction, because the package needs
the conjugating element; a search that succeeds is usually short. `scripts/maxenough_meets.g` calls
FS_ClosureMeetsAutB by its global name, so it uses the exact test once `wquot.g` has been read.

## Validation (`test.g`, `test.out`)

Stage 2 is run from scratch with random seed 1 on nine groups with systems:

- the eight groups of `../maxenough_meets/` (`test.g`, `test2.g`);
- p9.118932 = S_27, with 22 systems.

`FS39_WQ_CHECK := 10^9`, so every application of the exact test is compared with RepresentativeAction( W, X, Y ),
with an Error on any difference. Each result is compared with the recorded one (`logs/stage2_<label>_result.log`).

| Group | Systems | Recorded | Same number | Same descriptions | ms | Exact test applied (conjugate, not) | Compared with RepresentativeAction | Not applicable |
|---|---|---|---|---|---|---|---|---|
| p9.86644 | 2 | 2 | true | true | 10161 | 4 (4, 0) | 4 | 0 |
| p9.86660 | 1 | 1 | true | true | 7327 | 2 (2, 0) | 2 | 0 |
| p9.89817 | 3 | 3 | true | true | 9920 | 13 (12, 1) | 13 | 0 |
| r2c8.3 | 7 | 7 | true | true | 21630 | 12 (12, 0) | 12 | 0 |
| r3c4.124374 | 1 | 1 | true | true | 18069 | 0 (0, 0) | 0 | 0 |
| r3c4.116444 | 3 | 3 | true | true | 24777 | 0 (0, 0) | 0 | 0 |
| known.3 | 2 | 2 | true | true | 229438 | 40 (10, 30) | 40 | 0 |
| r4c5.23638 | 4 | 4 | true | false | 115992 | 0 (0, 0) | 0 | 0 |
| p9.118932 | 22 | 22 | true | false | 679070 | 0 (0, 0) | 0 | 0 |

Totals: `rec( applied := 71, checked := 71, conj := 40, ms := 531, notapplicable := 0, notconj := 31 )` (ms is the time spent in the exact test). There was no Error, so every application agreed with
RepresentativeAction in W. All nine groups give the recorded number of systems.

Two groups print "same descriptions false". In both the exact test was never applied, so wquot.g did not change the
computation there; the differences come from StructureDescription. `compare_desc.py` compares the "F: " lines of
the new log with the recorded result:

```
#C r4c5.23638 : new run 4 systems, recorded 4
#C r4c5.23638 : same descriptions False
#C r4c5.23638 : system 2 differs: this run ['D8 x SL(2,3)'] recorded ['SL(2,3) x D8']
#C r4c5.23638 : system 3 differs: this run ['D8 x SL(2,3)'] recorded ['SL(2,3) x D8']
#C r4c5.23638 : system 4 differs: this run ['QD16 x SL(2,3)'] recorded ['SL(2,3) x QD16']
#C r4c5.23638 : same after sorting the direct factors True
#C p9.118932 : new run 22 systems, recorded 22
#C p9.118932 : same descriptions False
#C p9.118932 : system 22 differs: this run ['C2 x C2 x (((((C2 x C2 x C2 x C2) : C2) : C2) : C3) : C2)'] recorded ['C2 x C2 x (((((C2 x C2 x C2) : (C2 x C2)) : C3) : C2) : C2)']
#C p9.118932 : same after sorting the direct factors False
```

- r4c5.23638: two structure descriptions list their direct factors in the other order, a known effect of
  StructureDescription (as in `../maxenough_meets/notes.md`). After sorting the direct factors they agree.
- p9.118932: in system 22 the group Out_F(E) of order 1536 (E of order 3^8 with |Z(E)| = 243) is printed in the
  other of its two forms. The seed-2 rerun of p9.118932 printed the same pair of strings, and the two groups are
  isomorphic (`../p9_118932_sys/desc_iso.out`; the same holds for the 16 such systems of p9.118929,
  `../p9_118929_sys/desc_iso.out`).

## wquot2.g: the two calls that wquot.g does not reach

`../q425_trivial_borel/wquot2.g` puts the exact test also before the two calls of RepresentativeAction in
FS_BorelCompatibleCandidates that no invariant test precedes:

- the candidates of a proto-essential subgroup P that is not "maxenough", from a plain list:
  RepresentativeAction( W, sw, Aut_B(P) ) for every subgroup sw of N_A(T) of order |Aut_B(P)| that contains T, for
  every candidate A;
- with restriction groups: RepresentativeAction( W, N_A(T), Y ).

In both, T = Aut_S(P) is a normal Sylow 3-subgroup of the first group. If it is not a normal subgroup of the second
one, the two are not conjugate in W = N_M(T), since T = T^w would be normal in it; otherwise the lemma above
decides. FS_BorelCompatibleCandidates is replaced by a copy of the package function (FusionSystems 1.2.11,
`lib/candidates.gi`) with the two tests added; only negative answers are used.

The reason is p9.30807 (helper A's handover). In Borel 7 of 34 (|Out_F(S)| = 4), a proto-essential class of order
729 with 311 classes of automizer candidates is not maxenough once the class of order 6561 has candidates. There
the memory grew by 100-150 MB a minute with no output, to 3.85 GB and more (`../p9_30807/run_hb3.out`,
`run_hb4.out`, with wquot.g). Helper C's p9.42112 and helper A's p9.30812 show the same pattern (311 and 0 classes
of candidates for the two classes of order 729, a Borel with |Out_F(S)| = 4).

### Validation (`test_wq2.g`, `test_wq2.out`)

The same nine groups as for wquot.g, from scratch with seed 1, with wquot.g and wquot2.g read and every negative
answer compared with RepresentativeAction in W (an Error on a difference):

| Group | Systems | Recorded | Same number | Same descriptions | ms | wquot2.g calls | T not normal | Exact test | Not applicable |
|---|---|---|---|---|---|---|---|---|---|
| p9.86644 | 2 | 2 | true | true | 10730 | 0 | 0 | 0 | 0 |
| p9.86660 | 1 | 1 | true | true | 7758 | 0 | 0 | 0 | 0 |
| p9.89817 | 3 | 3 | true | true | 10683 | 0 | 0 | 0 | 0 |
| r2c8.3 | 7 | 7 | true | true | 20971 | 17 | 0 | 17 | 0 |
| r3c4.124374 | 1 | 1 | true | true | 17912 | 0 | 0 | 0 | 0 |
| r3c4.116444 | 3 | 3 | true | true | 24240 | 0 | 0 | 0 | 0 |
| known.3 | 2 | 2 | true | true | 221048 | 0 | 0 | 0 | 0 |
| r4c5.23638 | 4 | 4 | true | false | 116168 | 0 | 0 | 0 | 0 |
| p9.118932 | 22 | 22 | true | false | 703441 | 0 | 0 | 0 | 0 |

Totals: wquot.g `rec( applied := 77, checked := 77, conj := 43, ms := 758, notapplicable := 0, notconj := 34 )`; wquot2.g `rec( calls := 17, exact := 17, notapplicable := 0, notnormal := 0 )`.

The descriptions differ from the recorded ones exactly as in the wquot.g run above, checked with
`compare_desc.py` on the logs in `wq2/`: in r4c5.23638 only the order of the direct factors of Out_F(E)
(the same after sorting), and in p9.118932 only system 22, printed with the same pair of strings for the
isomorphic groups of order 1536.  The run took the wquot2.g route 17 times (all in r2c8.3, all through the exact
test; none in the "T not normal" or "not applicable" branches), and no negative answer differed from
RepresentativeAction in W (an Error would have stopped the run before `#DONE`).



## wquot3.g: one subgroup sw per N_A(T)-class

`../q425_trivial_borel/wquot3.g` (14 December, 17:10 UTC) changes the plain-list branch of
FS_BorelCompatibleCandidates once more.  For a proto-essential P that is not maxenough, the package takes, for each
candidate A, every subgroup sw of N_A(T) of order |Aut_B(P)| containing T (T = Aut_S(P)), and for each sw with
sw^w = Aut_B(P) for some w in W it adds the conjugates A^(w n), n in N_W(Aut_B(P)), that pass FS_CoreCompatible.
wquot3.g takes one sw from each N_A(T)-class.  This gives the same candidates: if sw' = sw^a with a in N_A(T), the
elements of W conjugating sw' to Aut_B(P) are those of a^-1 w N_W(Aut_B(P)), and A^(a^-1 w m n) = A^(w m n) since a
lies in A.  The representatives come from the subgroups of order |Aut_B(P)|/|T| of N_A(T)/T (SubgroupsSolvableGroup
with ExactSizeConsiderFunction when the quotient is soluble, otherwise the classes of subgroups of N_A(T)).

The reason is again p9.30807: with wquot2.g, `../p9_30807/run_hb5.out` reached candidate 186 of 311 in the first
class of order 729 of Borel 7 by 17:09 UTC, about 1.5 minutes per candidate of order 23040 (547 subgroups sw each),
and the memory grew to 2.33 GB and more.

### Unit test (`test_wq3.g`, `test_wq3.out`)

FS39_WQ3_Subs in check mode (each subgroup of the package's list must be N-conjugate to exactly one representative,
an Error otherwise), for the groups N = SmallGroup(m, i) with a normal Sylow 3-subgroup T, all of them for m = 36, 72
and 144 and 40 random ones for m = 288 and 576, every divisor d of |N/T| with a subgroup B >= T of order d|T|, in the
pc representation and, for every third group, also in a permutation representation:

| Order | Tests so far | Representatives | Subgroups in the package's lists | ms so far |
|---|---|---|---|---|
| 36 | 45 | 59 | 59 | 661 |
| 72 | 265 | 511 | 539 | 7530 |
| 144 | 1375 | 4403 | 5105 | 131285 |
| 288 | 1663 | 6673 | 8021 | 313245 |

No Error: all 1663 tests pass, and the representatives are 6673 of the 8021 subgroups.  The run was started with
`timeout 3000` and was stopped by it at 18:01 UTC during the order 576 (no output after the line for 288).

### Check in a Stage 2 run (`../p9_30807/run_hb6.g`, `run_hb6.out`)

`../p9_30807/run_hb6.g` is run_hb5.g with wquot3.g as well, resumed at 17:16 UTC from the checkpoint of Borels 1-6
of p9.30807 (at -o 7g), with two checks:

- FS39_WQ3_CHECK = 14: the first 14 calls of FS39_WQ3_Subs in the check mode of the unit test.  No Error.  The
  first 11 calls had 2645 subgroups sw in the package's lists and 311 representatives, the 14 calls 2654 subgroups.
  The check mode is slow: the calls with |N_A(T)| = 9216, 9216 and 18432 took 414710, 39004 and 472044 ms.
- A comparison in the first class of order 729 of Borel 7 (311 candidates A, maxenough false): for the first 8 and
  the last 3 of the 311 (orders 720, 1440 seven times, 92160, 92160, 184320), the candidates of wquot2.g (all
  subgroups sw) and of wquot3.g (one sw per class), compared as sets: "wquot2.g 0 candidates (50768 ms), wquot3.g 0
  candidates (931361 ms, with the first 11 checked calls), same set true".

After the checks, the outermost call of FS_BorelCompatibleCandidates for that class, on all 311 candidates, took
220339 ms in all (0 candidates); run_hb5.g (wquot2.g alone) had needed about 1.5 minutes per candidate of order
23040.  Single calls of FS39_WQ3_Subs after the checks: 44, 249, 468 and 105 ms (|N_A(T)| = 576, 2304, 4608, 576;
calls 101, 201, 301, 401).  The memory stayed at 1758772 kB from 17:41 UTC on (`../p9_30807/run_hb6_rss.txt`),
where run_hb5.g had grown to 2.33 GB.

## wquot4.g: N_X(T) of the conjugates by conjugation

`../q425_trivial_borel/wquot4.g` (15 December, 01:06 UTC) changes the plain-list branch of
FS_BorelCompatibleCandidates once more.  For each conjugate X = A^(w n) that it tests (w and n in W = N_M(T),
T = Aut_S(P)), FS_CoreCompatible computes N_X(T) as Normalizer( X, T ).  As T^w = T and T^n = T,
N_X(T) = N_A(T)^(w n), so wquot4.g sets the attribute FSSylowNormalizer of X to that group before the test (with
restriction groups: to the group Y, which is N_A(T)^w and is normalized by n).  The candidates are the same.  With
FS39_WQ4_CHECK = k, the first k conjugates also compute Normalizer( X, T ) and compare (an Error on a difference).

The reason is helper A's p9.34830: in Borel subgroup 19 the first class of order 729 (311 candidates A, not
maxenough) tests 81 to 972 conjugates for each candidate that gets this far (180 of the 311), about 11 ms each,
most of it in Normalizer( X, T ) for new subgroups X of the model.

### Validation (`test_wq4.g`, `test_wq4.out`, `wq4/`)

Stage 2 from scratch with random seed 1 on the nine groups of `test.g`, with wquot.g, wquot2.g, wquot3.g and
wquot4.g read and FS39_WQ4_CHECK = 10^9 (every conjugate checked):

| Group | Systems | ms | Conjugates given N_X(T) (all checked) | Already known |
|---|---:|---:|---:|---:|
| p9.86644 | 2 | 11883 | 2 | 0 |
| p9.86660 | 1 | 8511 | 1 | 0 |
| p9.89817 | 3 | 12212 | 6 | 0 |
| r2c8.3 | 7 | 23126 | 0 | 11 |
| r3c4.124374 | 1 | 18593 | 0 | 0 |
| r3c4.116444 | 3 | 25907 | 0 | 0 |
| known.3 | 2 | 240825 | 6 | 0 |
| r4c5.23638 | 4 | 127972 | 0 | 0 |
| p9.118932 | 22 | 769280 | 0 | 0 |

Every group has its recorded number of systems, and no Error.  The descriptions are the recorded ones for seven
groups.  For r4c5.23638 they differ only in the order of the direct factors (`compare_desc.py r4c5.23638 wq4`:
the same after sorting).  For p9.118932 system 20 has the name `C2 x C2 x (((((C2 x C2 x C2) : (C2 x C2)) : C3) : C2)
: C2)` where the recorded one is `C2 x C2 x (((((C2 x C2 x C2 x C2) : C2) : C2) : C3) : C2)`: the same pair of names
as for system 22 of the run of wquot.g above, two names of one group of order 1536 (`../p9_118932_sys/desc_iso.out`).
Only 15 conjugates went through the new code in these groups; the check mode also runs in the first 5000
conjugates of part m1w of p9.34830 (`../borel_split/p9_34830/launch_m1w.sh`).

## wquot5.g: the conjugating elements from W/O_p(W)

`../q425_trivial_borel/wquot5.g` (15 December, 01:40 UTC, written by `../q425_trivial_borel/make_wquot5.py` from
the function of wquot4.g) replaces the three calls RepresentativeAction( W, X, Y ) of FS_BorelCompatibleCandidates
(X = N_A(T) and Y a subgroup of a restriction group; X a class representative of N_A(T) and Y = Aut_B(P) in the
maxenough case; X = sw <= N_A(T) and Y = Aut_B(P) otherwise) by FS39_WQ5_Conjugator.  When T is a normal Sylow
p-subgroup of X and of Y and both are soluble (otherwise it calls RepresentativeAction), it builds the conjugating
element as in the proof of the lemma of wquot.g:

- Q = O_p(W) in the pc group W^iso; H_X, H_Y Hall p'-subgroups of X and Y; an element bar(w) of W/Q with
  bar(H_X)^bar(w) = bar(H_Y) (RepresentativeAction in the small pc group W/Q), or fail, and then X and Y are not
  conjugate (the lemma);
- w1 a preimage of bar(w): H_X^w1 and H_Y are complements of the normal p-subgroup Q in K = Q H_Y, so they are
  conjugate by an element c of K (Schur-Zassenhaus), found by RepresentativeAction in the pc group K;
- w = (w1 c)^(iso^-1); then H_X^w = H_Y and T^w = T, so X^w = T H_Y = Y.

Every element found is checked (X^w = Y, an Error otherwise).  Any element w with X^w = Y gives the same orbit
A^(w N_W(Y)), so the candidates are the same; and the answer fail is the one of the exact test of wquot.g.

The reason is Borel subgroup 19 of p9.34830 (`../borel_split/notes.md`): in its second class of order 729 the call
RepresentativeAction( W, sw, Aut_B(P) ) for a candidate of order 2880 (W a permutation group of order 3265173504)
ran for minutes in the partition backtrack of ConjugatorPermGroup, in two runs (with and without wquot4.g), where the
calls of the first class had taken 31 ms per candidate in the median and at most 396 ms.

### Unit test (`test_wq5unit.g`, `test_wq5unit.out`)

For five soluble permutation groups W with a normal 3-subgroup T, 40 pairs each of X = T H and Y = T H' (H, H'
3'-subgroups of W of the same order; Y also a random W-conjugate of X), FS39_WQ5_Conjugator must agree with
RepresentativeAction( W, X, Y ) on whether X and Y are conjugate, and its element is checked:

| W | \|W\| | \|T\| | \|O_3(W)\| | Conjugate | Not conjugate |
|---|---:|---:|---:|---:|---:|
| S3 wr S4 | 31104 | 81 | 81 | 28 | 12 |
| AGL(2,3) | 432 | 9 | 9 | 37 | 3 |
| (S3 wr S4) x AGL(2,3) | 13436928 | 729 | 729 | 27 | 13 |
| S4 wr S2, T = 1 | 1152 | 1 | 1 | 28 | 12 |
| S3 x S3 x S4, T = A3 x 1 x 1 | 864 | 3 | 9 | 28 | 12 |

All 200 tests agree (148 conjugate, 52 not), 1871 ms in FS39_WQ5_Conjugator in all, and no Error.  The last group
has T smaller than O_3(W).

### Validation in Stage 2 (`test_wq5.g`, `test_wq5.out`, `wq5/`)

Stage 2 from scratch with random seed 1 on the nine groups of `test.g`, with wquot.g to wquot5.g read and
FS39_WQ4_CHECK = FS39_WQ5_CHECK = 10^9: every conjugate also computes Normalizer( X, T ), and every call of
FS39_WQ5_Conjugator also runs RepresentativeAction( W, X, Y ) and compares whether an element exists (an Error on a
difference):

| Group | Systems | ms | Calls of FS39_WQ5_Conjugator (all checked) |
|---|---:|---:|---:|
| p9.86644 | 2 | 11617 | 2 |
| p9.86660 | 1 | 8374 | 1 |
| p9.89817 | 3 | 11127 | 6 |
| r2c8.3 | 7 | 22086 | 11 |
| r3c4.124374 | 1 | 18843 | 0 |
| r3c4.116444 | 3 | 27250 | 0 |
| known.3 | 2 | 239905 | 4 |
| r4c5.23638 | 4 | 134206 | 0 |
| p9.118932 | 22 | 764031 | 0 |

All nine groups give the recorded number of systems (the `#T` lines), and no check stopped the run (`#DONE`).
Totals: wquot4.g `rec( checked := 13, had := 11, set := 13 )`; wquot5.g `rec( calls := 24, checked := 24,
fallback := 0, ms := 547, notconj := 0, pc := 24 )`.  So all 24 calls found a conjugating element by the route of
the lemma, none fell back to RepresentativeAction, and every answer agreed with RepresentativeAction in W.  In
Stage 2 these groups exercise only positive answers; the negative ones were tested in the unit test above (52 of
200).

The descriptions agree with the recorded ones except in the two known ways (`compare_desc.py` on the logs in
`wq5/`):

- in r4c5.23638 the direct factors of Out_F(E) are printed in the other order (the same after sorting);
- in p9.118932, system 20 prints its group Out_F(E) of order 1536 with the other of the two strings of
  `../p9_118932_sys/desc_iso.out` (system 22 in the runs above).  FS39_WQ5_Conjugator is not called for this
  group, so the difference comes from StructureDescription, not from wquot5.g.

## Use

- p9.30807 (helper A's handover): `../p9_30807/run_hb4.g` (hypbound3.g and wquot.g, from 15:58 UTC on 14 December),
  `../p9_30807/run_hb5.g` (with wquot2.g as well and diagnostic lines around FS_BorelCompatibleCandidates, from
  16:34 UTC) and `../p9_30807/run_hb6.g` (with wquot3.g as well, from 17:16 UTC), all resumed from the checkpoint
  of Borels 1-6.
- p9.30641 (helper A's handover): `../p9_30641/run_hb5.g`, through `scripts/stage2_wq.g` as it was at 18:17 UTC
  (without wquot3.g), resumed from the checkpoint of Borels 1-8.
- `scripts/stage2_wq.g` reads hypbound.g, hypbound2.g, hypbound3.g, wquot.g, wquot2.g, wquot3.g (in
  `../q425_trivial_borel/`) and `scripts/maxenough_meets.g`; wquot3.g was added at 18:32 UTC on 14 December, after
  the checks above.  It is read after `scripts/stage2.g` in the reruns of the groups whose Stage 2 ran out of memory
  or time in a Borel subgroup with several proto-essential classes: helper A's 15 held p9 groups (among them
  p9.30812) and helper C's p9.42162, p9.42112 and p9.42108.

```
Read( FS39_Path( "scripts/stage2_wq.g" ) );
```

From 15 December:

- `scripts/stage2_wq.g` reads wquot4.g and wquot5.g as well, after the files above (since 02:25 UTC on 15 December,
  after the tests above).  So the p3 lanes here use them from then on (`../p3_stage2/run_wq.g`; p3.5988 from 02:26:17
  UTC).  Both files have install guards, so a run that reads them again after `scripts/stage2_wq.g` (the part runs of
  p9.34830) installs them once.
- p9.34830: the parts read wquot5.g (which reads wquot4.g) after `../borel_split/run_part.g`: part m1w here from 01:43
  UTC (`../borel_split/p9_34830/launch_m1w.sh`), part r2 when it starts (`launch_r2.sh`), and the parts of helpers A
  and B (`../borel_split/notes.md`).
- p9.30807: `../p9_30807/run_hb7.g` (wquot4.g, wquot5.g and the timers of wquot5t.g, from 01:51 UTC), resumed from
  the checkpoint of Borels 1-31.
- Helper C: the Stage 2 of its p9h tree reads wquot5.g since its restart at 02:09:51 UTC on 15 December, and so do its
  reruns of p9.41326 and p9.42162 (C's message of 02:10 UTC).

(Updated 02:30 UTC on 15 December.)
