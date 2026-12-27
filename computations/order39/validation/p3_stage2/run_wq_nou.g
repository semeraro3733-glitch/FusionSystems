# run_wq_nou.g (14 December 2026, 21:17 UTC): validation/p3_stage2/run_wq.g without the U-test of the setup
# (FS39_USE_UTEST := false before scripts/stage2.g is read; see its lines 50-58: the switch also covers FS39_U_EARLY).
# The U-test (scripts/utest.g) only proves early that a group has no system; without it the Borel loop, which is
# complete, decides the group with the same result.  Used for the groups whose U-test attempt reached the memory limit:
# p3.20226 (-o 6g, queue run of 14 December 20:45-21:11 UTC), p3.21759 and p3.21840 (-o 3g, in the Stage 1b+2 batches
# of the local p3 loop).  validation/p3_stage2/queue2.sh runs it with RUNG=validation/p3_stage2/run_wq_nou.g.
#   run (in order39): gap -q -b -o 6g -l ";<gap root>" validation/p3_stage2/run_wq_nou.g -c 'FS39_P3Resume( ID, CODE ); QUIT;'
FS39_USE_UTEST := false;
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/validation/p3_stage2/run_wq.g" ) );
Print( "#NOU FS39_USE_UTEST = ", FS39_USE_UTEST, "\n" );
