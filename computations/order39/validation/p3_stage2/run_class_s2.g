# run_class_s2.g (25 December 2026): validation/p3_stage2/run_class.g with FS39_OUTDATA_SMALLER2 := true (Out(P) moved
# to a permutation representation of smaller degree when its degree exceeds FS39_OUTDATA_DEGREE2 = 10000,
# scripts/outdata_smaller.g; checks in validation/outdata_smaller2/).
#   run (in order39): RUNG=validation/p3_stage2/run_class_s2.g MEM=10g TL=86400 sh validation/p3_stage2/queue2.sh LIST W
FS39_OUTDATA_SMALLER2 := true;
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/validation/p3_stage2/run_class.g" ) );
