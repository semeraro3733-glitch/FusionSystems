#############################################################################
##
##  summary_invariants.g
##
##  For the groups of order 3^8 of Table 1 of the addendum which are not
##  direct products: the sectional rank (the largest number of generators of
##  a subgroup) and whether there is an abelian subgroup of index 3.
##  (For S1 x S2 the sectional rank is the sum of those of the factors, and
##  there is no abelian maximal subgroup when both factors are non-abelian.)
##  Output: ../data/summary_invariants.txt
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
LoadPackage( "sglppow" );
FS38_SecRank := function( S )
    local best, visit;
    # depth-first through maximal subgroups (no deduplication); a subgroup H
    # is only descended into when log_3|H| exceeds the best d(H) found so far
    best := 0;
    visit := function( H )
        local d, M;
        if Size( H ) = 1 then return; fi;
        d := Length( Factors( Index( H, FrattiniSubgroup( H ) ) ) );
        best := Maximum( best, d );
        for M in List( ConjugacyClassesMaximalSubgroups( H ), Representative ) do
            if Length( Factors( Size( M ) ) ) > best then visit( M ); fi;
        od;
    end;
    visit( S );
    return best;
end;
FS38_Run := function()
    local out, id, S;
    out := OutputTextFile( FS_Repo( "order38/data/summary_invariants.txt" ), false );
    SetPrintFormattingStatus( out, false );
    for id in FS38_IDS do
        S := SmallGroup( 6561, id );
        AppendTo( out, id, ": abelian maximal subgroup ",
                  ForAny( List( ConjugacyClassesMaximalSubgroups( S ), Representative ), IsAbelian ),
                  ", sectional rank ", FS38_SecRank( S ), "\n" );
    od;
    AppendTo( out, "DONE\n" );
    CloseStream( out );
end;
FS38_IDS := [ 2221, 2223, 2224, 2225, 2226, 704128, 704148, 704154 ];
FS38_Run();
QUIT;
