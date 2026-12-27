if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order39/validation/perfect_1.2.7/compare_perfect.g" ) );
perm := G -> Image( IsomorphismPermGroup( G ) );
tests := [];
# direct products of a soluble group and an almost simple group with Sylow 3^2 (A6, S6, M10, PGL(2,9), PGammaL(2,9), M11, L3(4))
for B in [ AlternatingGroup( 6 ), SymmetricGroup( 6 ), PrimitiveGroup( 10, 5 ), PrimitiveGroup( 10, 6 ), PrimitiveGroup( 10, 7 ), PSL( 3, 4 ), MathieuGroup( 11 ) ] do
    for A in [ GL( 2, 3 ), SymmetricGroup( 4 ), CyclicGroup( IsPermGroup, 8 ), SmallGroup( 16, 7 ) ] do
        Add( tests, [ Concatenation( "GL-type ", String( Size( A ) ), " x ", String( Size( B ) ) ), DirectProduct( perm( A ), perm( B ) ) ] );
    od;
od;
# GL_2(3) x GL_4(3)-like products of smaller size, and products with SL_2(9), 2.A6
Add( tests, [ "GL(2,3) x SL(2,9)", DirectProduct( perm( GL( 2, 3 ) ), perm( SL( 2, 9 ) ) ) ] );
Add( tests, [ "S3 x GL(2,9)", DirectProduct( SymmetricGroup( 3 ), perm( GL( 2, 9 ) ) ) ] );
Add( tests, [ "GL(2,3) x GL(3,3)", DirectProduct( perm( GL( 2, 3 ) ), perm( GL( 3, 3 ) ) ) ] );
Add( tests, [ "C2 x C2 x A6 x A5", DirectProduct( CyclicGroup( IsPermGroup, 2 ), CyclicGroup( IsPermGroup, 2 ), AlternatingGroup( 6 ), AlternatingGroup( 5 ) ) ] );
Add( tests, [ "Q8 x PSL(2,8)", DirectProduct( perm( SmallGroup( 8, 4 ) ), perm( PSL( 2, 8 ) ) ) ] );
Add( tests, [ "D8 x PSL(2,8)", DirectProduct( perm( SmallGroup( 8, 3 ) ), perm( PSL( 2, 8 ) ) ) ] );
Add( tests, [ "C4 x PSL(2,7)", DirectProduct( CyclicGroup( IsPermGroup, 4 ), perm( PSL( 2, 7 ) ) ) ] );
Add( tests, [ "GL(2,3) wr C2", WreathProduct( perm( GL( 2, 3 ) ), CyclicGroup( IsPermGroup, 2 ) ) ] );
Add( tests, [ "A6 wr C2", WreathProduct( AlternatingGroup( 6 ), CyclicGroup( IsPermGroup, 2 ) ) ] );
BreakOnError := false;
FS_PERFECT_STATS.errors := 0;
for x in tests do
    G := x[2];
    P := SylowSubgroup( G, 3 );
    # T: the Sylow 3-subgroup if it has order <= 27, and its subgroups of order 3 and 9 up to conjugacy
    Ts := Filtered( List( ConjugacyClassesSubgroups( P ), Representative ), U -> Size( U ) in [ 3, 9 ] and Size( U ) <= Size( P ) );
    if Size( P ) <= 27 then Add( Ts, P ); fi;
    for T in Ts do
        r := CALL_WITH_CATCH( FS_PerfectCompare, [ G, 3, T, x[1] ] );
        if not r[1] then
            # find out which version fails
            rn := CALL_WITH_CATCH( FS_PerfectCandidates, [ G, 3, T ] );
            ro := CALL_WITH_CATCH( FS_PerfectCandidatesOld, [ G, 3, T ] );
            Print( "#P ", x[1], ": |G| = ", Size( G ), ", |T| = ", Size( T ), ": ERROR in the comparison; new version ok: ", rn[1], ", old version ok: ", ro[1], "\n" );
            FS_PERFECT_STATS.errors := FS_PERFECT_STATS.errors + 1;
        fi;
    od;
od;
Print( "#P done ", FS_PERFECT_STATS, "\n" );
QUIT;
