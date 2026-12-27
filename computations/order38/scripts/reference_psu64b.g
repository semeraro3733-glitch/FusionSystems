#############################################################################
##
##  reference_psu64b.g
##
##  PSU6(4) as the action of GU6(4) on its 279825 isotropic points (the
##  action is faithful for PSU6(4) = PGU6(4), as gcd(6, 4+1) = 1), compared
##  with the systems W1, ..., W6 on C3 wr C3.  Output: logs/reference_psu64b.log
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );

FS38_PSU64b := function()
    local out, Say, W, M, j, t, Gm, J, F16, frob, n, v, i, pt, lines, G, F, hit, P, V;
    out := OutputTextFile( FS_Repo( "order38/logs/reference_psu64b.log" ), false ); SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    W := SmallGroup( 81, 7 );
    M := AllFusionSystems( W );
    Say( Length( M ), " fusion systems on C3 wr C3\n" );
    t := Runtime();
    Gm := GU( 6, 4 );
    J := InvariantSesquilinearForm( Gm ).matrix;
    F16 := GF( 16 ); frob := FrobeniusAutomorphism( F16 )^2;    # x -> x^4
    n := 6; v := fail;
    for i in [ 1 .. n ] do
        pt := IdentityMat( n, F16 )[i];
        if IsZero( pt * J * List( pt, x -> x^frob ) ) then v := pt; break; fi;
    od;
    if v = fail then
        V := FullRowSpace( F16, n );
        repeat pt := Random( V ); until not IsZero( pt ) and IsZero( pt * J * List( pt, x -> x^frob ) );
        v := pt;
    fi;
    lines := Orbit( Gm, NormedRowVector( v ), OnLines );
    G := Action( Gm, lines, OnLines );
    Say( "GU6(4) on isotropic points: degree ", NrMovedPoints( G ), ", order ", Size( G ), " (", Runtime() - t, " ms); = |PSU6(4)|: ", Size( G ) = Size( PSU( 6, 4 ) ), "\n" );
    t := Runtime();
    P := SylowSubgroup( G, 3 );
    Say( "Sylow 3-subgroup: order ", Size( P ), ", IdGroup ", IdGroup( P ), " (", Runtime() - t, " ms)\n" );
    t := Runtime();
    F := GroupFusionSystem( G, 3 );
    Say( "fusion system computed (", Runtime() - t, " ms); O_3(F) = 1: ", IsOpFTrivial( F ), ", O^3(F) = F: ", IsPPerfectFusionSystem( F ), "\n" );
    hit := Filtered( [ 1 .. Length( M ) ], j -> IsIsomorphicFusionSystems( M[j], F ) );
    Say( "F_S(PSU6(4)) = ", List( hit, j -> Concatenation( "W", String( j ) ) ), "; ", FS38_DescLine( FS38_Describe( F ) ), "\n" );
    Say( "DONE\n" );
    CloseStream( out );
end;
