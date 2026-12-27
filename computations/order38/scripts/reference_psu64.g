#############################################################################
##
##  reference_psu64.g
##
##  The fusion system of PSU6(4) (3 || q-1, Sylow 3-subgroup C3 wr C3) as a
##  permutation group on its 279825 isotropic points, compared with the
##  systems W1, ..., W6 of reference_c3wrc3.g.  Output: logs/reference_psu64.log
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );

FS38_PSU64 := function()
    local out, Say, W, M, j, t, G, F, hit, P;
    out := OutputTextFile( FS_Repo( "order38/logs/reference_psu64.log" ), false ); SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    W := SmallGroup( 81, 7 );
    M := AllFusionSystems( W );
    Say( Length( M ), " fusion systems on C3 wr C3\n" );
    t := Runtime();
    G := PSU( 6, 4 );
    Say( "PSU6(4): degree ", NrMovedPoints( G ), ", order ", Size( G ), " (", Runtime() - t, " ms)\n" );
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
