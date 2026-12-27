if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order39/validation/perfect_1.2.7/compare_perfect.g" ) );
perm := G -> Image( IsomorphismPermGroup( G ) );
G := DirectProduct( perm( GL( 2, 3 ) ), perm( AlternatingGroup( 6 ) ) );
P := SylowSubgroup( G, 3 );
Ts := Filtered( List( ConjugacyClassesSubgroups( P ), Representative ), U -> Size( U ) = 9 );
for T in Ts do
  r := CALL_WITH_CATCH( FS_PerfectCandidates, [ G, 3, T ] );
  Print( "T = ", StructureDescription( T ), ", in A6 factor: ", IsSubset( Image( Embedding( G, 2 ) ), T ), ", ok: ", r[1], "\n" );
  if not r[1] then
    BreakOnError := true;
    FS_PerfectCandidates( G, 3, T );
  fi;
od;
QUIT;
