# run B of run_prod.sh: the pre-filter and the filters of e34.g off (the path before 7 December 2026)
FS39_PREFILTER_E34 := false; FS39_USE_E34 := false; FS39_USE_EAB := false; FS39_USE_TABLEFILTER := false;
Read( "/home/user/fusionsystems/order39/validation/stage1b_fast/phase2.g" );
Print( "B: prefilter ", FS39_PREFILTER_E34, ", e34 ", FS39_USE_E34, ", eab ", FS39_USE_EAB, ", table ", FS39_USE_TABLEFILTER, "\n" );
