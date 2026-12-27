#############################################################################
##
##  strongly_closed_243.g
##
##  The proper non-trivial strongly closed subgroups of the saturated fusion
##  systems (O_3 = 1 = O^3) on SmallGroup(243,26), SmallGroup(243,51) and
##  3^{1+2}_+ (for the exoticity arguments for these systems and for the
##  products 3^{1+2}_+ x SmallGroup(243,26), 3^{1+2}_+ x SmallGroup(243,51)).
##  Output: logs/strongly_closed_243.log
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/reference_products.g" ) );

FS38_StronglyClosed243 := function()
    local out, Say, id, M, j, sc;
    out := OutputTextFile( FS_Repo( "order38/logs/strongly_closed_243.log" ), false ); SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    for id in [ [ 27, 3 ], [ 243, 26 ], [ 243, 51 ] ] do
        M := AllFusionSystems( SmallGroup( id ) );
        Say( "SmallGroup", id, ": ", Length( M ), " systems\n" );
        for j in [ 1 .. Length( M ) ] do
            sc := FS38_StronglyClosedSubgroups( M[j] );
            Say( "  ", j, ": ", List( sc, N -> [ Size( N ), IdGroup( N ), IsAbelian( N ) ] ), "\n" );
        od;
    od;
    Say( "DONE\n" );
    CloseStream( out );
end;
