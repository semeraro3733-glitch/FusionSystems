# run A of run_prod.sh: the pre-filter off, the filters of e34.g in Stage 2 on
FS39_PREFILTER_E34 := false;
Read( "/home/user/fusionsystems/order39/validation/stage1b_fast/phase2.g" );
Print( "A: prefilter ", FS39_PREFILTER_E34, ", e34 ", FS39_USE_E34, ", eab ", FS39_USE_EAB, ", table ", FS39_USE_TABLEFILTER, "\n" );
