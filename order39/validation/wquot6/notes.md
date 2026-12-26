# `validation/q425_trivial_borel/wquot6.g` (helper B, 25 December 2026): accepted

**Status (06:50 UTC, 26 Dec): accepted again.**  The difference which suspended the acceptance at 04:49 is one of
order only: the order of the candidates changes between two calls of wquot5.g itself (updates of 04:57 and 05:01
below).  With the order-insensitive test (test_wq6s.g, and wq6s_wrapper.g for the parts), which also compares every
call with maxenough forced to false, wquot5.g and wquot6.g returned the same candidates as sets in every call:
r3c5.61011 (63 comparisons; with FS39_WQ6_CHECK = 10^9 also 98 of 98 step-1 skips and 119 of 119 step-2 lists
checked against wquot5.g), r4c4.6980491 (404) and r4c4.6984357 (300, in 4 parts); p9.118929 has no call to compare;
r3c5.115488, r3c5.39817, known.2 and the first 16 groups of test_wq6m.g agreed even position by position.  The runs
found the recorded systems (3, 45, 52, 75, 4, 6, 6), and for r4c4.6984357 the stored systems are the same: the same
Aut_F(S) generators and essential subgroups, and the same subgroups Aut_F(E), whose generators differ in 67 of 196
cases (update of 06:50).  So the results computed with wquot6.g stand, among them helper B's whole runs of p9.131054,
p9.131075 and p9.131080, helper A's p9.131077 and the parts of p9.131056.

Earlier status (04:49 UTC, 26 Dec): acceptance suspended.  Helper B's test_wq6m.g stopped at 04:44 UTC with "the results
of wquot5.g and wquot6.g differ" in r3c5.61011, the 17th of its 23 groups (groups 1-16 equal; Borel subgroups 1-14 of
the 16 of r3c5.61011 done).  The message does not say whether the difference is in a call of the run itself or in the
same class with maxenough forced to false, nor whether only the representatives differ.  In B's 14-group test with
all checks on, the real run of r3c5.61011 used neither step (0 calls) and gave its 3 recorded systems.  B reruns the
group with a report of each difference.  Until it is explained, the results computed with wquot6.g are held.  In the
runs here the steps were not used at all (all counters 0: p9.133155, 133156, 133291, 133292, 133293, 133312, 133314,
133316, 133366 and parts k4b, t1 of p9.128146), so those results are the ones wquot5.g gives; the steps were used in
B's whole runs of p9.131054, p9.131075, p9.131080 and in helper A's p9.131077 (step 2), among others.

Update (04:57 UTC, 26 Dec): helper B's rerun of r3c5.61011 with details (diag61011.g) shows that the difference is
one of order only.  It is in Borel subgroup 15 of 16, in mode (b): the class of order 6561 (5 candidate classes) with
maxenough forced to false, while the call of the run had maxenough = true (there wquot6.g and wquot5.g run the same
code).  Both functions return the same three subgroups of order 104976 (equal as subgroups), the wquot5.g list being
the wquot6.g list rotated by one.  In that forced call step 1 skipped 1 class and step 2 skipped 2 classes and kept one
subgroup sw in the last; the three candidates are the conjugates of A^w under N_W(Aut_B(P)), and a different
conjugating element w (new group objects in each call, random methods) changes only their order.  test_wq6m.g
(973a4da08ce0364c, checked here) compares the lists position by position, so it stopped.  Still to come from B: diag2
(repeated calls, conjugating elements, each class alone), a run with FS39_WQ6_CHECK = 10^9, and the comparison of the
last 7 groups with an order-insensitive test.

Update (05:01 UTC, 26 Dec): cause found (B's diag2, which repeats the calls).  The order changes between two calls
of wquot5.g itself: positions of the candidates in the first wquot6.g list were [2, 3, 1], [3, 1, 2], [3, 1, 2] in three
calls of wquot5.g and [1, 2, 3] in a second call of wquot6.g.  The conjugating elements w of the two calls differ by an
element of N_W(Aut_B(P)) (|W| = 472392, |N_W(Aut_B(P))| = 157464, |Aut_B(P)| = 26244), so A^w differs and the
transversal gives the same three conjugates in another order.  Each class alone: the class kept by step 2 gives
the same 3 candidates in both (another order); the class skipped by step 1 and the two skipped by step 2 give 0
candidates in wquot5.g, too; the fifth stops at the order test in both.  diag (all 63 calls of r3c5.61011 compared,
all forced, none of the run's own calls has maxenough = false): 1 difference of order, 0 as sets; 3 systems with
the recorded descriptions.  r3c5.115488, r3c5.39817 and known.2 (test_wq6m2.g, the same test, strict): no
difference at all; 4, 6, 6 systems with the recorded descriptions.  Left: r4c4.6984357, r4c4.6980491 and
p9.118929 with the order-insensitive test (test_wq6s.g, from 05:00), and r3c5.61011 with FS39_WQ6_CHECK = 10^9.
The acceptance is restored when they agree.

Update (05:12 UTC, 26 Dec): helper B's check run of r3c5.61011 (diag61011.g with FS39_WQ6_CHECK = 10^9 and the
forced comparisons) ended at 05:10 without an Error: every step-1 skip was checked against wquot5.g (98 of 98) and
every step-2 list compared with wquot5.g's (119 of 119); 63 forced comparisons, 1 difference of order, 0 as sets;
3 systems with the recorded descriptions.  diag2 ended at 05:08 with the same single difference.  Still running:
test_wq6s.g on r4c4.6984357, p9.118929 and r4c4.6980491 (three processes).

Update (05:47 UTC, 26 Dec): helper B's test_wq6s.g (the diff against test_wq6m.g is
`validation/wquot6/test_wq6s_a.diff`, 7172 bytes, `a8e8ec20970c1621`, reviewed here: an Error only if the lengths
differ or a candidate of one list equals none of the other, both ways; differences of the order alone are counted).
r4c4.6980491 (done 05:24): 404 comparisons (37 own, 367 forced; 107 with candidates, 201 candidates), all equal as
sets and none even in another order; wquot6.g step 1 in 441 calls (usable in all), 6214 candidates tested, 3693
skipped; step 2: 2521 candidates, 301 with subgroups, 2220 skipped; 45 systems with the recorded descriptions.
p9.118929 (done 05:25): no comparison at all (every call takes the maxenough closure path, as in p9.118625 and
p9.118932); 75 systems with the recorded descriptions.  r4c4.6984357: 6 of 67 Borel subgroups done in 39 min without
an Error; the forced wquot5.g calls are slow in this group (up to about 11 min per Borel subgroup against under a
second in a plain run), so B restarts it as 4 parts (run_part.g, Borel subgroups by residue mod 4), merged at the end
with merge_ckpt.py --keys.  The acceptance waits for these parts.
B stopped the single run at 05:49 after 9 of the 67 Borel subgroups (no Error) and started the 4 parts at 05:50
(validation/wquot6/launch_part.sh with MEM=3g in B's worktree at 0ee47558; parts z1, z2, z3 with 17 Borel subgroups,
z0 with 16; EXTRA = B's wq6s_wrapper.g, 4583 bytes, `7f4139d77dd79c62`, which holds T6_Compare and T6_Function of
test_wq6s.g and prints the counters after each part; outputs to validation/wquot6/r4c4_6984357/).  B's checksums of
wquot.g to wquot6.g, run_part.g, scripts/stage2_wq.g, small_complements.g and launch_part.sh agree with the files here.
The wrapper (stored as `validation/wquot6/wq6s_wrapper.g`) was reviewed here at 05:54 UTC: launch_part.sh reads
run_part.g (with stage2_wq.g and wquot5.g), small_complements.g, wquot6.g and then the wrapper, before the -c line
calls FS39_PartRun, so the wrapper's FS_BorelCompatibleCandidates (the run's result from wquot6.g, plus the two
comparisons of test_wq6s.g) and its FS39_PartRun (the original, then the counters) are the ones used.  All four parts
read it and passed the setup with the header H 67 609069; their key files are identical (68 lines,
`b19dc4cb90097f9c`).

Update (06:37 UTC, 26 Dec): the 4 parts of r4c4.6984357 (helper B) ended without an Error (GAP ended at 06:07:22
for z2, 06:20:46 z0, 06:22:18 z1, 06:34:06 z3; "#PART ... incomplete false" in each):

| part | Borel subgroups | systems | comparisons (all forced) | with candidates | candidates | only in another order | ms wquot5.g | ms wquot6.g | step 1: tested / skipped | step 2: candidates / with subgroups / skipped |
|---|---|---|---|---|---|---|---|---|---|---|
| z0 | 16 | 21 | 74 | 13 | 17 | 0 | 1596658 | 21803 | 1073 / 620 | 453 / 36 / 417 |
| z1 | 17 | 3 | 74 | 14 | 19 | 0 | 1813442 | 27295 | 1090 / 626 | 464 / 52 / 412 |
| z2 | 17 | 0 | 77 | 22 | 28 | 0 | 927450 | 23293 | 1117 / 630 | 487 / 45 / 442 |
| z3 | 17 | 28 | 75 | 20 | 26 | 0 | 2308457 | 32176 | 1076 / 624 | 452 / 58 / 394 |
| total | 67 | 52 | 300 | 69 | 90 | 0 | 6646007 | 104567 | 4356 / 2500 | 1856 / 191 / 1665 |

No call above T6_MAXC; step 1 usable in every call, fallback 0.  As in r4c4.6980491, no call of the run itself has
maxenough = false, so all comparisons are the forced ones.  merge_ckpt.py (with the four key files, identical, 67
keys) joins the four checkpoints (header H 67 609069; 16, 17, 17, 17 blocks) to 67 of 67 Borel subgroups with 52
systems, in Borel subgroups 52 (21), 57 (3) and 67 (28), none incomplete (union 375438 bytes, `df16324d8b7acae6`,
at B); its 52 F: lines are the descriptions of logs/stage2_r4c4.6984357_result.log (`8c13d762787c0b6c`) in the same
order, and the distribution is that of the plain run's checkpoint logs/stage2_r4c4.6984357_ckpt.txt
(`a586dfb335773314`).

Update (06:44 UTC, 26 Dec): merge_ckpt.py of the plain run's checkpoint (`a586dfb335773314`) with B's union does not
pass: 64 of the 67 Borel subgroups agree, and the three with systems (52, 57, 67) differ.  B's comparison of the two
files: the B lines agree except for the times; the F: lines (the descriptions) are identical and in the same order;
the D: lines have the same Aut_F(S) generators, the same essential subgroups with the same generators, and the same
number and shape of generators of every Aut_F(E), but the generator matrices of Aut_F(E) differ for 67 of the 196
essential subgroups (24 of 87 in Borel 52, 3 of 7 in Borel 57, 40 of 102 in Borel 67), and no list is a reordering of
the other.  This is what generators chosen by random methods in another process history give (as the order of the
candidates in r3c5.61011); it does not touch the comparison of wquot5.g and wquot6.g, whose candidate lists agreed as
sets in all 300 calls.  B checks in GAP whether each of the 67 pairs generates the same subgroup of Aut(E) (and if
not, matches the systems by IsomorphismFusionSystems as in validation/p3_20218/compare_seed2.g); the acceptance waits
for this check.

Update (06:50 UTC, 26 Dec): helper B's GAP check of the 67 pairs (`validation/wquot6/cmp_auts2_6984357.g`, 5479 bytes,
`e3cb3a6e7c1bd3fd`, reviewed here; S from the code of r4c4.6984357, the same as in data/stage1a/r4c4/u2329_codes.txt;
the D: records rebuilt as FS39_SystemFromData does, with checked homomorphisms, each tested to be bijective; equal
subgroups = equal orders and every generator of one in the other): all 67 pairs generate the same subgroup of Aut(E),
none differs, none fails to be a list of automorphisms; the Aut_F(S) generators and the generators of the essential
subgroups agree in all 52 systems.  Borel 52: 24 pairs (12 with |E| = 729, |Aut_F(E)| = 2592; 12 with |E| = 2187,
|Aut_F(E)| = 11664); Borel 57: 3 pairs (|E| = 729, 2592); Borel 67: 40 pairs (16 with |E| = 729, 5184; 16 with |E| =
2187, 23328; 8 with |E| = 2187, 46656).  So the four parts give exactly the stored systems; only the generators chosen
for some Aut_F(E) differ.  The acceptance is restored (status at the top).

Earlier status (23:50 UTC, 25 Dec): accepted for the open p9 groups (reviewed here; all checks below agree).  Helper B's
comparison runs on groups with recorded systems (test_wq6m.g and 14 further groups) continue; a difference there
would withdraw the acceptance and the results computed with wquot6.g would be recomputed.

**Files.**
* `validation/q425_trivial_borel/make_wquot6.py` (14784 bytes, sha256-16 `dd2711909bbee9d2`, helper B) writes
  `wquot6.g` from `wquot5.g`.  Run here (`python3 -I make_wquot6.py validation/q425_trivial_borel <dir>`), it gives
  22191 bytes, `8aacfafc208340b5`, as at B.
* The diff of the function against FS39_WQ5_BorelCompatibleCandidates has only two changes:
  * the call of FS39_WQ3_Subs (non-maxenough branch, plain candidate list) is replaced by step 1 and step 2;
  * the conjugacy test of wquot2.g is skipped for the subgroups that step 2 has kept.  For those, a failing
    conjugator is an Error.

**Why.** In p9.131080 and p9.131054, 99.5 percent of the Borel time is in the Borel subgroups where the class of order
6561 keeps candidates.  The classes of order 729 (311 candidates each) are then not maxenough.  For every candidate,
wquot5.g tests every subgroup sw of N_A(T) of order |Aut_B(P)| for W-conjugacy to Aut_B(P) (about 9000 tests per class
and Borel subgroup).  It then tests the conjugates A^(w n) with FS_CoreCompatible, and in these Borel subgroups all of
them fail.

**Step 1 (review here).**  Notation:
* X0 is the largest subgroup of Core_S(P) invariant under Inn(S) and the generators of Aut_F(S) = B.
* W = N_{Aut(P)}(T), T = Aut_S(P).
* rho: W -> Aut(X0) is the restriction.

Suppose (i) X0 <> 1, (ii) X0 is W-invariant, and (iii) rho(T) = Aut_S(X0); all three are checked for every Borel
subgroup and P.  Take A' = A^g with g in W.  Then:
* N_{A'}(T) = N_A(T)^g lies in W, so X0 is invariant under it.  Hence the X of FS_CoreCompatible for A' is X0: it is
  contained in X0, and X0 has all the invariances.
* FS_CoreCompatible( F0, P, A' ) is true if and only if |N_Y(Aut_S(X0))| = |Aut_B(X0)|, where
  Y = < Aut_B(X0), rho(N_{A'}(T)) >.
* Aut_B(X0) always normalizes Aut_S(X0).  By (iii), rho(N_{A'}(T)) normalizes rho(T) = Aut_S(X0).
* So if FS_CoreCompatible holds, then rho(N_{A'}(T)) <= N_Y(Aut_S(X0)) = Aut_B(X0), and |rho(N_A(T))| divides
  |Aut_B(X0)|.  Here |rho(N_{A'}(T))| = |rho(N_A(T))|, because rho is a homomorphism on W.

Every group the function adds is some A^(w n) with w, n in W that has passed FS_CoreCompatible.  So a candidate A with
|rho(N_A(T))| not dividing |Aut_B(X0)| gives nothing, and skipping it changes nothing.  The code
(FS39_WQ6_Core, FS39_WQ6_CorePossible) computes X0, (ii), (iii), |Aut_B(X0)| and |rho(N_A(T))| with the same calls as
FS_CoreCompatible (FS_LargestInvariantSubgroup, FS_AutHandle, FS_RestrictAut, FS_AutSGenerators, FS_AutBGenerators).

**Step 2 (review here).**  Let Q = O_p(W) and Wbar = W/Q.  This is the lemma of `wquot.g`: subgroups of W of the same
order with T as a normal Sylow p-subgroup are W-conjugate if and only if their images in Wbar are conjugate.  The test
of wquot2.g is replaced by membership of bar(sw) in the Wbar-orbit (under conjugation) of bar(Aut_B(P)), stored as
sets of positions in the sorted element list of Wbar.  If no member of the orbit lies in bar(N_A(T)), no sw can be
conjugate to Aut_B(P), so A is skipped.  The same list of subgroups (FS39_WQ3_Subs, same order) is filtered by
membership, and the conjugating element is built and checked as before (FS39_WQ5_Conjugator).  The step falls back to
wquot5.g when W is not soluble, |Wbar| > 100000, or T is not a normal Sylow p-subgroup of Aut_B(P) or N_A(T).

**Checks so far.**
* Helper B's full test t6u of p9.131080 (small_complements.g and wquot6.g; all 238 Borel subgroups, 777 s against
  about 45000 s for the old code):
  * header "H 238 9152939" (as in part u1 and helper C's run), 0 systems, not INCOMPLETE;
  * checkpoint 6388 bytes, `a2dd6fb4c6645e8a`, in `data/helpers/wq6_hold/b_t6u_ckpt_131080.txt`;
  * its B lines agree here with all 42 of part u1 and all 25 of helper C's run (|Out_F(S)|, type, systems,
    incomplete); at B they also agree with B's parts u4, u4b and u4c.
* B's run with FS39_WQ6_CHECK on the second class of order 729 of Borel subgroup 33 of p9.131080: all 311 candidates
  skipped by step 1 went through the function of wquot5.g, which gave nothing for each.  Step 2 alone gave wquot5.g's
  list for all 311.
* Here, `check_e.sh c1` (22:26:53-23:43:25 UTC): p9.131054 with `e7hook.g`, small_complements.g and wquot6.g with
  FS39_WQ6_CHECK = 10^6, on Borel subgroups 49 and 209, which part e1 ran with the old code.
  * The lines are e1's (|Out_F(S)|, type, systems, incomplete): `B 49 4 4 0 0` (1229 s, e1 1105 s) and
    `B 209 8 8 0 0` (2455 s, e1 1850 s).  The checks make the run slower than the old code.
  * Statistics: step 1 was set up 5 times (no failure of (i)-(iii)) and skipped 1555 candidates.  All 1555 went
    through the function of wquot5.g, which found nothing for any of them.  Step 2 was not reached.
* Helper B's full test t6v of p9.131075 (all 746 Borel subgroups, Borel loop 2031 s):
  * header "H 746 100303718", key file c2ae1a61103217e6 (at B), 0 systems, not INCOMPLETE;
  * checkpoint 21143 bytes, `16f7816ef7bca8fb`, in `data/helpers/wq6_hold/b_t6v_ckpt_131075.txt`;
  * all 93 lines of helper C's run agree here; at B also the 12 lines of B's low-memory test.
  * The counters of wquot6.g were those of t6u: step 1 tested 67445 candidates and skipped 62524; step 2 had the
    other 4921 and skipped all of them (no fallback, 97 orbits).
* Helper B's t6e (all 1816 Borel subgroups of p9.131054): at 22:59 UTC, 901 done, 0 systems, all 85 reference
  lines of parts e1, e3, e5, e6 and the low-memory test agree.
* The nine groups of test_wq5.g at B, with FS39_WQ4/5/6_CHECK = 10^9: the recorded number of systems for all nine.
  * The descriptions are the recorded ones for seven.  r4c5.23638 and p9.118932 show the two known printing
    differences of the wq4 and wq5 runs.
  * The new steps were used only in r2c8.3.  Step 1 skipped 6 of 9 candidates, all checked; step 2 kept 2
    subgroups for 3 candidates, and the 3 lists were checked equal.
* test_wq6m.g at B (7081 bytes, `973a4da08ce0364c`, from 22:55 UTC) wraps FS_BorelCompatibleCandidates.  For every
  call with a plain list of at most 100 candidates, it compares the complete results of wquot5.g and wquot6.g
  (candidates and their order; the order is not fixed even between two calls of wquot5.g, see the update of
  05:01 UTC).  It compares the call itself, and the same class with maxenough set to false (the
  branch that wquot6.g changes).  It runs on the 23 groups with recorded systems that took under 2000 s.
  * First group r2c8.3: 7 systems as recorded.  24 calls compared, 11 of them with candidates (15 candidates), all
    equal.
  * r4c5.23620 and r4c5.23622 (14 further groups, checks of test_wq5.g): 10 systems each, as recorded.

**Use (from 23:50 UTC, 25 Dec).**
* `validation/wquot6/run_whole.sh FAM ID CODE`: a normal Stage 2 run (FS39_RunStage2 through
  `validation/borel_split/final.g`, with its checkpoint) with small_complements.g and wquot6.g.
* `validation/borel_split/final_x.sh`: final.sh with more files (EXTRA) read after run_part.g.
* p9.131080 and p9.131075: final runs here from B's whole checkpoints.  These were joined with the old-code lines by
  merge_ckpt.py: for 131080, part u1 (47 lines) and helper C's 25 lines, with u1's key file; for 131075, helper
  C's 93 lines.  The joined files are `validation/wquot6/p9_131080/joined.txt` and `validation/wquot6/p9_131075/joined.txt`.
* The other open p9 groups go to run_whole.sh, split between this session and the helpers.

## Parts with wquot6.g: launch_part.sh (26 December 2026, 01:25 UTC)

`launch_part.sh FAM ID CODE TAG "i1, i2, ..."` runs one part of the Borel loop (`validation/borel_split/run_part.g`)
with `scripts/small_complements.g` and `wquot6.g` read as in `run_whole.sh`.  The part files go to
`validation/wquot6/<fam>_<id>/`.  Test here (01:21-01:25 UTC): Borel subgroup 1 of p9.128146 gives `H 67 609069` and
the line `B 1 1 1 0 0` (8775 ms), as in helper B's whole run of the group (8526 ms).

Splits started at 01:26 UTC (interleaved lists):
* p9.128146 (67 Borel subgroups; setup about 2-4 min): B's whole run stops after E 20; parts k1 = 21, 25, ..., 65 and
  k2 = 22, 26, ..., 66 at helper C, k3 = 23, 27, ..., 67 at helper B, k4 = 24, 28, ..., 64 here.
* p9.131057 (34 Borel subgroups; setup about 34 min, 2.5 GB): A's whole run stops after E 17; parts a1 = 18, 21, ..., 33
  and a2 = 19, 22, ..., 34 at helper A, a3 = 20, 23, 26, 29, 32 at helper C.
The checkpoints are joined with `merge_ckpt.py` and the result comes from a final run (`final.sh`).

### Helper B's tests of 26 December 2026 (reported at 02:07 UTC)

* t6e (the whole run of p9.131054) was run in order39 of a worktree at c4831468:
  `gap -q -b -o 3500m` with `validation/borel_split/run_part.g`, `validation/borel_split/p9_131054/e7hook.g` and
  `scripts/small_complements.g`, then `FS39_WQ6_CHECK := 0;`, wquot6.g (8aacfafc208340b5, the copy in
  validation/q425_trivial_borel/) and `FS39_PartRun( "p9", 131054, <code>, [ 1 .. 1816 ], "t6e", <dir> )`.
  It was continued at 00:05:13 with -o 6g and stopped at that limit in Borel 1816.  run_part.g, e7hook.g and
  small_complements.g were the same as at 0ee47558.
  * The final run here (`final_x.sh`, 02:04:50) reads run_part.g, e7hook.g, small_complements.g, wquot6.g (with
    FS39_WQ6_CHECK at its default 0) and final.g, in that order.
* The 14 groups with systems of the regression set, with FS39_WQ4_CHECK, FS39_WQ5_CHECK and FS39_WQ6_CHECK =
  10^9 (ended 02:05:50).  All 14 give the recorded number of systems and the same descriptions: r4c5.23620 (10),
  r4c5.23622 (10), r4c5.23640 (12), p9.118625 (10), r4c4.6981759 (15), r4c5.23618 (34), known.1 (3), r3c5.61011
  (3), r4c4.6984357 (52), r4c4.6980491 (45), p9.118929 (75), known.2 (6), r3c5.39817 (6), r3c5.115488 (4).
  * Every check passed.  wquot4.g: 1054 checked.  wquot5.g: 550 calls, all checked, no fallback, none not
    conjugate.  wquot6.g: 234 calls, all checked, no fallback, 202 skipped, 32 kept; 956 core tests (722 checked,
    0 failures).
* B's direct comparison of wquot5.g and wquot6.g results (test_wq6m.g) was at the 7th of 20 groups at 02:07 UTC,
  all equal so far.
