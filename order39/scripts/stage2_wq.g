# stage2_wq.g (14 December 2026, 17:05 UTC).  Read after scripts/stage2.g, before FS39_RunStage2 (or FS39_Stage2):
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
#   scripts/maxenough_meets.g: the closures K with FS_ClosureMeetsAutB false are removed before
#     FS_MaxenoughClosureCandidates (they give no candidate; the package rejects them coset by coset).
# None of them changes the set of systems found: each replaces a search by a test with the same answer, or removes
# work whose result is known to be empty.  A run resumes from its checkpoint as usual.
Read( FS39_Path( "validation/q425_trivial_borel/hypbound.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/hypbound2.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/hypbound3.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/wquot.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/wquot2.g" ) );
Read( FS39_Path( "scripts/maxenough_meets.g" ) );
Print( "#I stage2_wq.g: hypbound.g, hypbound2.g, hypbound3.g, wquot.g, wquot2.g and maxenough_meets.g read\n" );
