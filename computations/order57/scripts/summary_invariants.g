#############################################################################
##
##  summary_invariants.g   For the groups of order 5^7 with fusion systems:
##  the sectional rank (the largest number of generators of a subgroup, as in
##  ../order38/scripts/summary_invariants.g), the rank (the largest rank of
##  an elementary abelian subgroup) and whether there is an abelian subgroup
##  of index 5.
##  usage: gap -q scripts/summary_invariants.g -c 'FS57_Invariants( [ ids ], "data/summary_invariants.txt" ); QUIT;'
##
FS57_SecRank := function( S )
    local best, visit;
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
# the largest rank of an elementary abelian subgroup (depth-first through the
# maximal subgroups, descending only while |H| > 5^best)
FS57_Rank := function( S )
    local best, visit;
    best := 0;
    visit := function( H )
        local M;
        if IsElementaryAbelian( H ) then best := Maximum( best, Length( Factors( Size( H ) ) ) ); return; fi;
        for M in List( ConjugacyClassesMaximalSubgroups( H ), Representative ) do
            if Length( Factors( Size( M ) ) ) > best then visit( M ); fi;
        od;
    end;
    visit( S );
    return best;
end;
FS57_Invariants := function( ids, file )
    local out, id, S;
    out := OutputTextFile( file, false );
    SetPrintFormattingStatus( out, false );
    for id in ids do
        S := SmallGroup( 5^7, id );
        AppendTo( out, id, ": abelian maximal subgroup ",
                  ForAny( List( ConjugacyClassesMaximalSubgroups( S ), Representative ), IsAbelian ),
                  ", sectional rank ", FS57_SecRank( S ), ", rank ", FS57_Rank( S ), ", |Z(S)| ", Size( Center( S ) ),
                  ", class ", NilpotencyClassOfGroup( S ), ", exponent ", Exponent( S ), "\n" );
    od;
    AppendTo( out, "DONE\n" );
    CloseStream( out );
end;
