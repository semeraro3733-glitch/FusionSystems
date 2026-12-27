# Stage 2 of known.5 = UT_3(3) x UT_3(9) with the closures of closures32.g instead of the candidates of pclass2_a2.g for
# the classes P = 3^{1+2}_+ x 3^4 (index 9); the result must be the 32 systems of logs/stage2_known.5.log.
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
FS39_USE_CLOSURES32 := true;
MakeReadWriteGlobal( "FS39_PClass2A2Candidates" );
FS39_PClass2A2Candidates := function( S, P ) return fail; end;     # (so that FS39_Stage2Candidates reaches closures32.g)
S := PcGroupCode( 259877299921675496885916698948077056, 3^9 );
D := FS_Repo( "order39/validation/closures32" );
SetInfoLevel( InfoFusionSystems, 1 );
res := FS39_Stage2( S, "known.5 (closures32 test)", Concatenation( D, "/known5_closures32.log" ), Concatenation( D, "/known5_closures32_ckpt.txt" ) );
Print( "RESULT ", Length( res.descriptions ), " ", res.time, " ", res.incomplete, "\n" );
QUIT;
