# run_class.g (25 December 2026): validation/p3_stage2/run_wq_nou_maxc.g (no U-test in the setup, coset route of the
# flag lift for C = C_R(Dt) with more than 50000 elements, progress lines) followed by scripts/flaglift_class.g (the lift
# through the class of t under R, validation/flag_closures/classroute_notes.md), as helper B ran p3.21840 on 25 December,
# with FS39_FLAG_CLASS_MAXBYTES := 300000000 (bytes kept by the breadth-first searches of the class; B's figure for
# p3.21759).  FS39_OUTDATA_SMALLER2 is left at its default (false) unless the caller sets it before this file is read
# (validation/p3_stage2/run_class_s2.g).  For p3.21759, whose setup was killed at 10.3 GiB in FS39_FlagClosures of its
# second class of order 6561 on 15 December (notes.md).  Then validation/outdata_smaller2/od_check.g (helper B) is read: for
# every class whose model of Aut(P) has degree above FS39_OUTDATA_DEGREE it prints "#ODC" lines that check the record of
# FS_OutData (order of Out(P) from the permutations, Inn(P) mapped to 1); it restores the random sources.
#   run (in order39): RUNG=validation/p3_stage2/run_class.g MEM=10g TL=86400 sh validation/p3_stage2/queue2.sh LIST W
if not IsBound( FS39_FLAG_CLASS_MAXBYTES ) then FS39_FLAG_CLASS_MAXBYTES := 300000000; fi;
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/validation/p3_stage2/run_wq_nou_maxc.g" ) );
Read( FS39_Path( "scripts/flaglift_class.g" ) );
Read( FS39_Path( "validation/outdata_smaller2/od_check.g" ) );
Print( "#CLASS FS39_FLAG_CLASSROUTE = ", FS39_FLAG_CLASSROUTE, ", FS39_FLAG_CLASS_MAXBYTES = ", FS39_FLAG_CLASS_MAXBYTES,
       ", FS39_OUTDATA_SMALLER2 = ", FS39_OUTDATA_SMALLER2, ", FS39_OUTDATA_DEGREE = ", FS39_OUTDATA_DEGREE,
       ", FS39_OUTDATA_DEGREE2 = ", FS39_OUTDATA_DEGREE2, ", FS39_USE_UTEST = ", FS39_USE_UTEST, "\n" );
