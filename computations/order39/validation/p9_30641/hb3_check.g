# hb3_check.g (14 December 2026, 15:50 UTC): validation of validation/q425_trivial_borel/hypbound3.g on p9.30641.
# Stage 2 from the start (fresh checkpoint hb3_check_ckpt.txt), with the package function skipped after the bound
# (FS39_HB2_OrigForBorel returns []: only the hyperfocal bounds are computed, the Stage 2 result is not used).
# For the first 6 Borel subgroups (where the RepresentativeAction test of hypbound2.g took about 1 s per Borel in
# run_hb3.g) every W-conjugacy decision of hypbound3.g is compared with RepresentativeAction( W, N_K(T), Z ), and the
# positive direction is tested on N_K(T) and a random W-conjugate (FS39_HB3_CHECK := 6).  The bound lines of Borels 1-6
# must agree with those of run_hb3.out; Borels 7-16 are computed with the new test only.
#   run (in order39): gap -q -b -o 4g validation/p9_30641/hb3_check.g > validation/p9_30641/hb3_check.out
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/hypbound.g" ) );
Read( FS39_Path( "validation/q425_trivial_borel/hypbound2.g" ) );
FS39_HB3_CHECK := 6;
Read( FS39_Path( "validation/q425_trivial_borel/hypbound3.g" ) );
FS39_HB2_OrigForBorel := function( arg ) return []; end;
S := PcGroupCode( 155921098001364143174559841566861057, 3^9 );
t := Runtime();
FS39_HB_LOGFILE := FS39_Path( "validation/p9_30641/hb3_check.log" );
res := FS39_Stage2( S, "p9.30641 (hypbound3.g check, package skipped)", FS39_HB_LOGFILE, FS39_Path( "validation/p9_30641/hb3_check_ckpt.txt" ) );
Print( "#P hb3_check: ", Length( FS39_HB2_LOG ), " bound lines, ", Runtime() - t, " ms\n" );
Print( "#P hypbound3.g statistics: ", FS39_HB3_STATS, "\n" );
Print( "#P DONE\n" );
QUIT;
