# Invariants of p9.89817 for the table of Theorem Thmp^9 (writeup/results39_draft.tex), 14 December 2026:
# sectional rank (as validation/systems_invariants/sectional39.g: depth-first through the classes of maximal
# subgroups, IdGroup dedup up to 3^6), 3-rank, whether S has an abelian subgroup of index 3, |Z(S)|, class,
# exponent, d(S), and the parent in the anupq tree (data/groups/p9.txt, field 2-3).
# Run from order39/:  gap -q -b -o 3g validation/p9_89817/invariants.g > validation/p9_89817/invariants.out
SetPrintFormattingStatus( "*stdout*", false );
LoadPackage( "sglppow" );
Read( "validation/p9_89817/systems_seed1.g" );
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
# the 3-rank: the largest elementary abelian subgroup, by the normal ones first and then the classes of subgroups
# of the elementary abelian sections through Omega; here directly through the conjugacy classes of subgroups of
# order 3 extended greedily is not enough, so use the maximal elementary abelian subgroups of the maximal
# subgroups' Omega_1 recursively (depth-first like SecRank, but on elementary abelian subgroups).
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
S := PcGroupCode( P9_89817_CODE, 3^9 );
t := Runtime();
ab := Filtered( List( ConjugacyClassesMaximalSubgroups( S ), Representative ), IsAbelian );
Print( "#I p9.89817: |Z(S)| = ", Size( Centre( S ) ), ", class ", NilpotencyClassOfGroup( S ), ", exponent ", Exponent( S ),
       ", d(S) = ", RankPGroup( S ), ", |S'| = ", Size( DerivedSubgroup( S ) ), ", abelian maximal subgroups: ", Length( ab ),
       List( ab, M -> AbelianInvariants( M ) ), "\n" );
r := ThreeRank( S );
Print( "#I 3-rank ", r, " (", Runtime() - t, " ms)\n" );
r := SecRank( S );
Print( "#I sectional rank ", r[1], " (", r[2], " isomorphism types visited, ", Runtime() - t, " ms)\n" );
Print( "#DONE\n" );
QUIT;
