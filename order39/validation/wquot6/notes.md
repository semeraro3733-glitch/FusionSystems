# `validation/q425_trivial_borel/wquot6.g` (helper B, 25 December 2026): under validation

**Status (22:50 UTC, 25 Dec):** reviewed here, checks running; **not used for any result yet**.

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
  * header "H 238 9152939", key file 3a4d27b647c1101e, 0 systems, not INCOMPLETE;
  * checkpoint 6388 bytes, `a2dd6fb4c6645e8a`, in `data/helpers/wq6_hold/b_t6u_ckpt_131080.txt`;
  * its B lines agree here with all 42 of part u1 and all 25 of helper C's run (|Out_F(S)|, type, systems,
    incomplete); at B they also agree with B's parts u4, u4b and u4c.
* B's run with FS39_WQ6_CHECK on the second class of order 729 of Borel subgroup 33 of p9.131080: all 311 candidates
  skipped by step 1 went through the function of wquot5.g, which gave nothing for each.  Step 2 alone gave wquot5.g's
  list for all 311.
* Running here: `check_e.sh c1` (from 22:26:53 UTC) runs p9.131054 with `e7hook.g`, small_complements.g and
  wquot6.g with FS39_WQ6_CHECK = 10^6, on Borel subgroups 49 and 209, which part e1 ran with the old code (1105 and
  1850 s).
* Running at B: t6v (all 746 of p9.131075), t6e (all 1816 of p9.131054), the nine groups of test_wq5.g, and 14
  finished groups with recorded systems, all with every check on.
