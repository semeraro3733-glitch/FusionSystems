# run_wq_maxc.g (14 December 2026, 21:58 UTC): validation/p3_stage2/run_wq.g with FS39_FLAG_CONJ_MAXC := 50000 and
# FS39_FLAG_DEBUG := true.  The first makes FS39_FlagLift (scripts/flag_closures.g) take the coset route when
# C = C_R(Dt) has more than 50000 elements (the lift by elements lists all of C and the R-class of t), as for p3.8051
# at helper C on 14 December (data/helpers/p3_reports.txt: its setup reached -o 3g and -o 10g in this step, and the
# run with the coset route ended in 13 minutes at -o 6g).  The two routes give the same complements (the lift by
# elements was checked against the cosets, validation/flag_closures/conj_run1.out); the setting only chooses the
# route.  The second prints progress lines of the lift (orders, routes, time and resident memory); it changes no
# computation.  Used for p3.20226, whose setup reached -o 6g twice (with and without the U-test) right after the
# flag closures of its third proto-essential class (validation/p3_stage2/run_20226.out).
#   run (in order39): RUNG=validation/p3_stage2/run_wq_maxc.g MEM=10g TL=21600 sh validation/p3_stage2/queue2.sh LIST W
FS39_FLAG_CONJ_MAXC := 50000;
FS39_FLAG_DEBUG := true;
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/validation/p3_stage2/run_wq.g" ) );
Print( "#MAXC FS39_FLAG_CONJ_MAXC = ", FS39_FLAG_CONJ_MAXC, ", FS39_FLAG_DEBUG = ", FS39_FLAG_DEBUG, "\n" );
