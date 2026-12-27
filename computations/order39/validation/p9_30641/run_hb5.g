# p9.30641: run_hb5.g (14 December 2026, 18:17 UTC).  As run_hb4.g, but with scripts/stage2_wq.g in place of the three
# hypbound files and the debug wrapper of FS_MaxenoughClosureCandidates there.  Reason: run_hb4.g spent 500904 ms and
# 1507975 ms in Borel 9 on two calls of the package's FS_ClosureMeetsAutB (through the closure filter), both with the
# answer true: each is a RepresentativeAction( W, N_K(T), Z ) in W of order 688747536 = 2^4 3^16 with |N_K(T)| = 54.
# validation/q425_trivial_borel/wquot.g (read by stage2_wq.g) replaces that RepresentativeAction in FS_ClosureMeetsAutB
# by the exact test of its Lemma in W/O_3(W), for both answers (validation in validation/wquot/notes.md).
# stage2_wq.g also reads hypbound.g, hypbound2.g, hypbound3.g (as run_hb4.g), wquot2.g and scripts/maxenough_meets.g
# (the same closure filter as the wrapper of run_hb4.g; FS39_ME_DBG gives its #ME lines).
# Resumed from a copy of stage2_hb4_ckpt.txt (Borels 1-8 done): log and checkpoint stage2_hb5.log, stage2_hb5_ckpt.txt.
#   run: gap -q -b -o 6g validation/p9_30641/run_hb5.g > validation/p9_30641/run_hb5.out
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
SetInfoLevel( InfoFusionSystems, 2 );
FS39_ME_DBG := true;
Read( FS39_Path( "scripts/stage2_wq.g" ) );
S := PcGroupCode( 155921098001364143174559841566861057, 3^9 );
Print( "#S |Z(S)| = ", Size( Centre( S ) ), ", exponent ", Exponent( S ), ", class ", NilpotencyClassOfGroup( S ),
       ", rank ", RankPGroup( S ), ", S/S' ", AbelianInvariants( S ), "\n" );
t := Runtime();
FS39_HB_LOGFILE := FS39_Path( "validation/p9_30641/stage2_hb5.log" );
res := FS39_Stage2( S, "p9.30641", FS39_HB_LOGFILE, FS39_Path( "validation/p9_30641/stage2_hb5_ckpt.txt" ) );
Print( "#P p9.30641: ", Length( res.descriptions ), " systems, incomplete ", res.incomplete, ", ", Runtime() - t, " ms\n" );
for x in res.descriptions do Print( "#P   ", x, "\n" ); od;
Print( "#P hypbound3.g statistics: ", FS39_HB3_STATS, "\n" );
Print( "#P wquot.g statistics: ", FS39_WQ_STATS, "\n" );
Print( "#P DONE\n" );
QUIT;
