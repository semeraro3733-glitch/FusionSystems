# Identification of the systems of known.5 (3-class 2) as products and diagonal systems of systems on its direct
# factors (validation/pclass2_known/ident_general.g), with the systems on the factor S2 from the Stage 2 machinery of
# order38 (30 November 2026)
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SizeScreen( [ 4096, 24 ] );
Read( FS_Repo( "order39/validation/pclass2_known/ident_general.g" ) );
FSP_STAGE2_FOR_S2 := true;
FSP_STAGE2_LOG := FS_Repo( "order39/validation/pclass2_known/run_known5_stage2_S2.log" );
t0 := Runtime();
res := FSP_IdentifyGeneral( "known.5", 259877299921675496885916698948077056, [ 27, 3 ] );
Print( "result: ", res, " (", Runtime() - t0, " ms)\n" );
QUIT;
