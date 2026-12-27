# run B of run_prod.sh: the pre-filter and the filters of e34.g off (the path before 7 December 2026)
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
FS39_PREFILTER_E34 := false; FS39_USE_E34 := false; FS39_USE_EAB := false; FS39_USE_TABLEFILTER := false;
Read( FS_Repo( "order39/validation/stage1b_fast/phase2.g" ) );
Print( "B: prefilter ", FS39_PREFILTER_E34, ", e34 ", FS39_USE_E34, ", eab ", FS39_USE_EAB, ", table ", FS39_USE_TABLEFILTER, "\n" );
