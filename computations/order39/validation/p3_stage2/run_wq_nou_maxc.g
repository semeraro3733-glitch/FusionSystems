# run_wq_nou_maxc.g (15 December 2026, 01:19 UTC): validation/p3_stage2/run_wq_nou.g (no U-test in the setup) with the
# coset route of the flag lift and its progress lines, as in validation/p3_stage2/run_wq_maxc.g: FS39_FLAG_CONJ_MAXC :=
# 50000 (FS39_FlagLift takes the coset route when C = C_R(Dt) has more than 50000 elements; both routes give the same
# complements, validation/flag_closures/conj_run1.out) and FS39_FLAG_DEBUG := true (progress lines; no computation
# changes).  For the groups whose setup without the U-test stopped in the automizer candidates of a proto-essential
# class of order 6561: p3.21759 (-o 5g at helper B; then killed at 10.3 GiB in FS39_FlagClosures of its second class of
# order 6561) and p3.21840 (helper B, -o 5g: no output for more than 3 h of its setup).
#   run (in order39): RUNG=validation/p3_stage2/run_wq_nou_maxc.g MEM=10g TL=21600 sh validation/p3_stage2/queue2.sh LIST W
FS39_FLAG_CONJ_MAXC := 50000;
FS39_FLAG_DEBUG := true;
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/validation/p3_stage2/run_wq_nou.g" ) );
Print( "#MAXC FS39_FLAG_CONJ_MAXC = ", FS39_FLAG_CONJ_MAXC, ", FS39_FLAG_DEBUG = ", FS39_FLAG_DEBUG, "\n" );
