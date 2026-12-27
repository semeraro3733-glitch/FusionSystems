#############################################################################
##
##  strongly_closed_maxclass.g
##
##  The proper non-trivial strongly closed subgroups of the systems on the
##  groups of maximal class 2221, 2223, 2224, 2225, 2226 (for the exoticity
##  argument of the maximal class section): for each system the list of
##  [ |N|, N = gamma_1(S) = C_S(gamma_2(S)/gamma_4(S)), N abelian ].
##  Output: ../data/strongly_closed_maxclass.txt
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/reference_products.g" ) );
FS38_StronglyClosedMaxClass := function()
    local out, Say, id, S, L, g1, r, i, sc;
    out := OutputTextFile( FS_Repo( "order38/data/strongly_closed_maxclass.txt" ), false );
    SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    for id in [ 2221, 2223, 2224, 2225, 2226 ] do
        S := SmallGroup( 6561, id );
        L := LowerCentralSeries( S );
        g1 := PreImage( NaturalHomomorphismByNormalSubgroup( S, L[4] ),
                  Centralizer( Image( NaturalHomomorphismByNormalSubgroup( S, L[4] ) ),
                               Image( NaturalHomomorphismByNormalSubgroup( S, L[4] ), L[2] ) ) );
        r := FS38_Stage2( S, String( id ), Concatenation( FS_Repo( "order38/logs/stage2_" ), String( id ), "_scmc.log" ), rec() );
        Say( id, ": ", Length( r.systems ), " systems, incomplete = ", r.incomplete, ", |Z(S)| = ", Size( Center( S ) ), "\n" );
        for i in [ 1 .. Length( r.systems ) ] do
            sc := FS38_StronglyClosedSubgroups( r.systems[i] );
            Say( "  F", i, ": ", List( sc, N -> [ Size( N ), N = g1, IsAbelian( N ) ] ), "; ", FS38_DescLine( r.descriptions[i] ), "\n" );
        od;
    od;
    Say( "DONE\n" );
    CloseStream( out );
end;
FS38_StronglyClosedMaxClass();
QUIT;
