# stage2_wq.g (14 December 2026, 17:05 UTC; wquot3.g added 17:16 UTC; wquot4.g and wquot5.g added 15 December, 02:25 UTC).
# Read after scripts/stage2.g, before FS39_RunStage2 (or FS39_Stage2):
#   Read( FS39_Path( "scripts/stage2_wq.g" ) );
# It switches on, for this GAP process, the Stage 2 additions used for the groups whose Stage 2 ran out of memory in a
# Borel subgroup with |Out_F(S)| = 4 at a proto-essential class of order 729 with 311 classes of automizer
# candidates (p9.30807, p9.30812, p9.30813 and the other groups of helper A's 8g queue, parent 2187#6478 and others):
#   validation/q425_trivial_borel/hypbound.g, hypbound2.g, hypbound3.g: the hyperfocal bound for every Borel subgroup
#     (notes.md there);
#   validation/q425_trivial_borel/wquot.g: the exact W-conjugacy test of Lemma 4 inside the package (a negative answer
#     means "not conjugate"; the positive answers still go to RepresentativeAction), validation/wquot/notes.md;
#   validation/q425_trivial_borel/wquot2.g: the same test before the two calls of RepresentativeAction in
#     FS_BorelCompatibleCandidates that wquot.g does not reach (there a failing RepresentativeAction enumerates a
#     W-orbit of the groups N_A(T); this is where the memory of p9.30807 grew by about 150 MB a minute);
#   validation/q425_trivial_borel/wquot3.g: in the same function, for a proto-essential that is not maxenough, the
#     subgroups sw of N_A(T) of order |Aut_B(P)| containing T are taken up to N_A(T)-conjugacy (from the subgroups of
#     N_A(T)/T); the package takes all of them (up to 547 for one candidate of p9.30807, about 1.5 minutes
#     a candidate), and N_A(T)-conjugate subgroups give the same candidates (the header of wquot3.g);
#   scripts/maxenough_meets.g: the closures K with FS_ClosureMeetsAutB false are removed before
#     FS_MaxenoughClosureCandidates (they give no candidate; the package rejects them coset by coset);
#   validation/q425_trivial_borel/wquot4.g: in FS_BorelCompatibleCandidates, each tested conjugate X = A^(w n) gets
#     N_X(T) = N_A(T)^(w n) by conjugation, where FS_CoreCompatible computes Normalizer( X, T ) (helper A's p9.34830);
#   validation/q425_trivial_borel/wquot5.g: in the same function, the conjugating elements are built through
#     W/O_p(W) (Hall p'-subgroups, then Schur-Zassenhaus; every element checked) instead of RepresentativeAction in
#     the permutation group W, which did not end in Borel subgroup 19 of p9.34830 (validation/wquot/notes.md,
#     validation/borel_split/notes.md).  The part runs of p9.34830 (validation/borel_split/p9_34830/launch_m1w.sh)
#     read both after this file, in this order, as here; the tests validation/wquot/test_wq4.g and test_wq5.g read
#     them after wquot.g, wquot2.g and wquot3.g alone.
# None of them changes the set of systems found: each replaces a search by a test with the same answer, or removes
# work whose result is known to be empty.  A run resumes from its checkpoint as usual.
Read( FS39_Path( "validation/q425_trivial_borel/hypbound.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/hypbound2.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/hypbound3.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/wquot.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/wquot2.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/wquot3.g" ) );
Read( FS39_Path( "scripts/maxenough_meets.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/wquot4.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/wquot5.g" ) );
Print( "#I stage2_wq.g: hypbound.g, hypbound2.g, hypbound3.g, wquot.g, wquot2.g, wquot3.g, maxenough_meets.g, wquot4.g and wquot5.g read\n" );
