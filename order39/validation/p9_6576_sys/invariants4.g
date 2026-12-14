# (invariants4.g: the same for 86079, 86235, 86247 and 86259, B's note of 11:02 UTC.)  Invariants of helper B's 13 u142 groups with systems (parent 2187#6576), for the table of Theorem Thmp^9
# (writeup/results39_draft.tex), 14 December 2026: as validation/p9_89817/invariants.g (sectional rank depth-first
# through the classes of maximal subgroups with IdGroup dedup up to 3^6; 3-rank; abelian maximal subgroups; |Z(S)|,
# class, exponent, d(S), |S'|).  The codes are read from systems_<index>_seed1.g (rerun.g, rerun2.g).
# Run from order39/:  gap -q -b -o 3g validation/p9_6576_sys/invariants.g > validation/p9_6576_sys/invariants.out
SetPrintFormattingStatus( "*stdout*", false );
LoadPackage( "sglppow" );
SecRank := function( S )
    local best, seen, visit, maxid;
    best := 0;
    seen := [];
    maxid := 3^6;
    visit := function( H )
        local d, M, id;
        if Size( H ) = 1 then return; fi;
        if Size( H ) <= maxid then
            id := IdGroup( H );
            if id in seen then return; fi;
            AddSet( seen, id );
        fi;
        d := RankPGroup( H );
        best := Maximum( best, d );
        for M in List( ConjugacyClassesMaximalSubgroups( H ), Representative ) do
            if Length( Factors( Size( M ) ) ) > best then visit( M ); fi;
        od;
    end;
    visit( S );
    return [ best, Length( seen ) ];
end;
ThreeRank := function( S )
    local best, seen, visit, maxid;
    best := 0; seen := []; maxid := 3^6;
    visit := function( H )
        local M, id;
        if Size( H ) = 1 then return; fi;
        if IsElementaryAbelian( H ) then best := Maximum( best, Length( Factors( Size( H ) ) ) ); return; fi;
        if Size( H ) <= maxid then
            id := IdGroup( H );
            if id in seen then return; fi;
            AddSet( seen, id );
        fi;
        for M in List( ConjugacyClassesMaximalSubgroups( H ), Representative ) do
            if Length( Factors( Size( M ) ) ) > best then visit( M ); fi;
        od;
    end;
    visit( S );
    return best;
end;
for ID9 in [ 86079, 86235, 86247, 86259 ] do
    f := Concatenation( "validation/p9_6576_sys/systems_", String( ID9 ), "_seed1.g" );
    if not IsReadableFile( f ) then Print( "#I p9.", ID9, ": no systems file\n" ); continue; fi;
    Read( f );
    S := PcGroupCode( P9_CODE, 3^9 );
    t := Runtime();
    ab := Filtered( List( ConjugacyClassesMaximalSubgroups( S ), Representative ), IsAbelian );
    r3 := ThreeRank( S );
    rs := SecRank( S );
    Print( "#I p9.", ID9, ": |Z(S)| = ", Size( Centre( S ) ), ", class ", NilpotencyClassOfGroup( S ), ", exponent ",
           Exponent( S ), ", d(S) = ", RankPGroup( S ), ", |S'| = ", Size( DerivedSubgroup( S ) ),
           ", abelian maximal subgroups: ", Length( ab ), ", 3-rank ", r3, ", sectional rank ", rs[1], " (", rs[2],
           " types visited, ", Runtime() - t, " ms)\n" );
od;
Print( "#DONE\n" );
QUIT;
