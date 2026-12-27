#############################################################################
##
##  strongly_closed_81.g
##
##  The proper non-trivial strongly closed subgroups of the systems on the
##  groups X = SmallGroup(81,8) and Y = SmallGroup(81,9) of maximal class
##  (for the exoticity argument of the section on the groups of order 81):
##  for each system the list of [ |N|, N abelian, IdGroup(N) ].
##  Output: ../data/strongly_closed_81.txt
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/reference_products.g" ) );
FS38_StronglyClosed81 := function()
    local out, Say, id, S, r, i, sc;
    out := OutputTextFile( FS_Repo( "order38/data/strongly_closed_81.txt" ), false );
    SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    for id in [ 8, 9 ] do
        S := SmallGroup( 81, id );
        r := FS38_Stage2( S, Concatenation( "81_", String( id ) ), Concatenation( FS_Repo( "order38/logs/stage2_81_" ), String( id ), "_sc.log" ), rec() );
        Say( "81,", id, ": ", Length( r.systems ), " systems, incomplete = ", r.incomplete, ", |Z(S)| = ", Size( Center( S ) ), ", rank ", Maximum( List( Filtered( List( ConjugacyClassesSubgroups( S ), Representative ), IsElementaryAbelian ), H -> Length( Factors( Size( H ) ) ) ) ), "\n" );
        for i in [ 1 .. Length( r.systems ) ] do
            sc := FS38_StronglyClosedSubgroups( r.systems[i] );
            Say( "  F", i, ": ", List( sc, N -> [ Size( N ), IsAbelian( N ), IdGroup( N ) ] ), "; ", FS38_DescLine( r.descriptions[i] ), "\n" );
        od;
    od;
    Say( "DONE\n" );
    CloseStream( out );
end;
FS38_StronglyClosed81();
QUIT;
