# `scripts/small_complements.g` (helper B, 25 December 2026)

**The file.**  `scripts/small_complements.g` (5595 bytes, sha256-16 `e7b8ccc0c5820409`, written by helper B, received
at 20:42 UTC and reviewed here) replaces FS_ComplementsThroughPPrimeCore of the package (`lib/closures.gi`).  The
replacement is the package's function line for line, except the last line: `ComplementClassesRepresentatives( N, C )`
becomes `FS39_SmallComplementClasses( N, C )`, and a switch FS39_SMALLCOMP (default true) at the start.
FS39_SmallComplementClasses acts only when N is a permutation group with more than 5000 moved points and at most 10^7
elements.  Then:

* It takes a union X of orbits of N, smallest orbits first. An orbit is added only if the image of N grows, and the
  search stops once the image has the order of N; X may use at most half of the moved points.
* phi: N -> Sym(X) is then injective (checked: |phi(N)| = |N|).
* The classes of complements of phi(C) in phi(N) are computed and mapped back by phi^-1.
* Each result is checked to be a complement of C in N (|K| |C| = |N| and <C, K> = N).

Otherwise it calls the package.

**Why it is sound.**  phi is an isomorphism of N onto phi(N) with phi(C) = image of C, so K is a complement of C in N
if and only if phi(K) is one of phi(C) in phi(N), and K, K' are N-conjugate if and only if phi(K), phi(K') are
phi(N)-conjugate.  So the preimages of representatives of the classes of complements of phi(C) in phi(N) are
representatives of the classes of complements of C in N, which is what the package's line returns.  The callers
(FS_LiftClosures) use the complements only up to conjugacy (the lifts are deduplicated by conjugacy afterwards).

**Why it is needed.**  In the setups of p9.131054 (parts e) and p9.131075 (parts v), the closure of order 120 of
Out(P)/O_3(Out(P)) for the class of order 6561 goes through FS_LiftClosures (|R| = 3^16).  There N = N_OK(Dt) has
order 9720 and C = C_R(Dt) order 81, but both are permutation groups on the 77760 points of Out(P) (4 bytes per
point above 65536 points).  The natural homomorphism of N by C at the start of the library's method filled more
than 1.3 GB, and the setups peaked at 5.3-5.5 million kB (above -o 4g for 131075).  Helper B located the step with
the progress lines of `scripts/flag_closures.g` (FS39_FLAG_DEBUG) and a copy of the function with a line per
sub-step (messages of 20:15 and 20:42 UTC).  The switch FS39_OUTDATA_SMALLER2 was not enough (degree 77760 -> 38880,
still above 3.2 million kB in the same step).

**Checks (helper B).**

* p9.131080 (58320 points): the package and the file on the same N and C. One class each, the two representatives
  conjugate under C; 0.5 s against 105 s.
* p9.131075, a complete setup with the file at -o 3500m (20:32:03-20:39:06 UTC):
  * highest RSS 2119892 kB (before: above -o 4g); "small_complements.g: 1 classes of complements of C (order 81)
    in N (order 9720) through 720 of the 77760 points";
  * the header "H 746 100303718" and the keys of Borel subgroups 1-93 equal to helper C's run;
  * the B lines 1-12 equal to C's apart from the times;
  * key file 24810 bytes, sha256-16 `c2ae1a61103217e6`.
* p9.131054 with `e7hook.g`, a complete setup with the file at -o 3500m, Borel subgroups 3, 11, 19, 27 and 35
  (20:39:21-20:52:59 UTC):
  * highest RSS 2003640 kB (part e3 without it: 5478016 kB); setup 13 minutes;
  * the header "H 1816 642961271" and the whole key file (62486 bytes, `6582fb2445ce64df`) the same as e3's;
  * 3, 467 and 311 classes of automizer candidates;
  * the five B lines equal to e3's apart from the times.

**Use.**  The file is read as an extra file after `validation/borel_split/run_part.g` (and after `e7hook.g` for
p9.131054).  The parts that started before it (e1-e4 of p9.131054, the u parts of p9.131080) go on without it; a
part may be restarted with it from its checkpoint, since the header and the keys do not change.  First use: part e5
of p9.131054 here, from 21:01:29 UTC (`validation/borel_split/p9_131054/launch_ec.sh`, -o 3500m).
