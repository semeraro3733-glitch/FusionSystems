if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order39/validation/perfect_1.2.7/compare_perfect.g" ) );
perm := G -> Image( IsomorphismPermGroup( G ) );
G := DirectProduct( perm( GL( 2, 3 ) ), perm( AlternatingGroup( 6 ) ) );
P := SylowSubgroup( G, 3 );
Print( "|P| = ", Size( P ), "\n" );
BreakOnError := false;
rn := CALL_WITH_CATCH( FS_PerfectCandidates, [ G, 3, P ] );
Print( "new: ", rn[1], " ", rn[2], "\n" );
ro := CALL_WITH_CATCH( FS_PerfectCandidatesOld, [ G, 3, P ] );
Print( "old: ", ro[1], " ", ro[2], "\n" );
QUIT;
