#############################################################################
##
##  strongly_closed_products.g
##
##  The proper non-trivial strongly closed subgroups of the Stage 2 systems
##  on a direct product S = A x B (for the exoticity argument of the products
##  sections): for each system its description and the list of
##  [ |N|, |N meet A|, |N meet B|, N = (N meet A)(N meet B) ].
##    FS38_StronglyClosedProducts( id[, first] )  ->  logs/strongly_closed_<id>.log
##  first: as the option of FS38_ProductAnalysis (factors forming A).
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/reference_products.g" ) );
FS38_StronglyClosedProducts := function( arg )
    local id, S, D, out, Say, r, i, sc, first;
    id := arg[1];
    S := SmallGroup( 6561, id );
    D := DirectFactorsOfGroup( S );
    if Length( D ) > 2 and Length( arg ) > 1 then
        first := arg[2];
        D := [ Filtered( D, x -> IdGroup( x ) in first ), Filtered( D, x -> not IdGroup( x ) in first ) ];
        D := List( D, l -> Subgroup( S, Concatenation( List( l, GeneratorsOfGroup ) ) ) );
    fi;
    out := OutputTextFile( Concatenation( FS_Repo( "order38/logs/strongly_closed_" ), String( id ), ".log" ), false );
    SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    Say( "S = SmallGroup(6561,", id, ") = SmallGroup", IdGroup( D[1] ), " x SmallGroup", IdGroup( D[2] ), "\n" );
    r := FS38_Stage2( S, Concatenation( "SmallGroup(6561,", String( id ), ")" ),
             Concatenation( FS_Repo( "order38/logs/stage2_" ), String( id ), "_sc.log" ), rec() );
    Say( Length( r.systems ), " systems, incomplete = ", r.incomplete, "\n" );
    for i in [ 1 .. Length( r.systems ) ] do
        sc := FS38_StronglyClosedSubgroups( r.systems[i] );
        Say( "F", i, ": ", List( sc, N -> [ Size( N ), Size( Intersection( N, D[1] ) ), Size( Intersection( N, D[2] ) ),
                 Size( N ) = Size( Intersection( N, D[1] ) ) * Size( Intersection( N, D[2] ) ) ] ), "; ", FS38_DescLine( r.descriptions[i] ), "\n" );
    od;
    Say( "DONE\n" );
    CloseStream( out );
end;
