# Fast invariants of groups of order 3^n for the tables of Theorem Thmp^9 and t:3^9groups (14 December 2026):
# |Z(S)|, class, exponent, d(S), |S'|, number of abelian maximal subgroups, 3-rank, sectional rank.
#
# 3-rank: depth-first search over the elementary abelian subgroups E that contain Z1 = Omega_1(Z(S)) (every maximal
# elementary abelian subgroup contains Z1).  The children of E are the subgroups <E, x> with x in C_S(E), x^3 = 1,
# x not in E (x^3 depends only on the coset xE, as x commutes with E and E has exponent 3), one per subgroup <xE> of
# order 3 of C_S(E)/E.  Exact deduplication by the canonical pcgs of E; pruning: an elementary abelian E' >= E lies in
# C_S(E), so rank(E') <= rank(E) + log_3 |C_S(E) : E|.
#
# Sectional rank: max d(H) over all subgroups H (an elementary abelian section H/K has K >= Phi(H)).  With r the
# current maximum (at least max(d(S), 3-rank)), a subgroup of order 3^k has d(H) >= r + 1 only if k >= r + 1, and for
# k = r + 1 only if H is elementary abelian of order 3^(r+1), which the 3-rank excludes.  So only the subgroups of
# order 3^k with k >= r + 2 matter; they are reached level by level as maximal subgroups of the previous level (in a
# p-group every subgroup of order 3^k lies in one of order 3^(k+1)), with exact deduplication per level.
#
#   use: Read( "validation/systems_invariants/invariants_fast.g" ); FS39_FastInvariants( S );
SetPrintFormattingStatus( "*stdout*", false );

FS39_SubgroupKey := function( fam, H )
    return List( CanonicalPcgs( InducedPcgsWrtFamilyPcgs( H ) ), g -> ExponentsOfPcElement( fam, g ) );
end;

FS39_ThreeRankFast := function( S )
    local fam, Z1, best, seen, nvis, visit;
    fam := FamilyPcgs( S );
    Z1 := Subgroup( S, Filtered( AsList( Centre( S ) ), z -> IsOne( z^3 ) ) );
    best := 0;
    nvis := 0;
    seen := [];
    visit := function( E )
        local key, rE, C, T, done, x, y, c, kids, K;
        key := FS39_SubgroupKey( fam, E );
        if key in seen then return; fi;
        AddSet( seen, key );
        nvis := nvis + 1;
        rE := Length( Filtered( Factors( Size( E ) ), q -> q = 3 ) );
        if rE > best then best := rE; fi;
        C := Centralizer( S, E );
        if rE + Length( Filtered( Factors( Size( C ) / Size( E ) ), q -> q = 3 ) ) <= best then return; fi;
        T := RightTransversal( C, E );
        done := [];
        kids := [];
        for x in T do
            if not IsOne( x^3 ) then continue; fi;
            c := CanonicalRightCosetElement( E, x );
            if c in done or c in E then continue; fi;
            AddSet( done, c );
            AddSet( done, CanonicalRightCosetElement( E, x^2 ) );
            Add( kids, x );
        od;
        for x in kids do
            K := ClosureGroup( E, x );
            visit( K );
        od;
    end;
    visit( Z1 );
    return [ best, nvis ];
end;

FS39_SectionalRankFast := function( S, e )
    local fam, n, r, level, k, next, seen, H, M, key, d, nsub;
    fam := FamilyPcgs( S );
    n := Length( fam );
    r := Maximum( RankPGroup( S ), e );
    level := [ S ];
    k := n;
    nsub := 0;
    while k - 1 >= r + 2 do
        next := [];
        seen := [];
        for H in level do
            for M in MaximalSubgroupClassReps( H ) do
                key := FS39_SubgroupKey( fam, M );
                if key in seen then continue; fi;
                AddSet( seen, key );
                nsub := nsub + 1;
                d := RankPGroup( M );
                if d > r then r := d; fi;
                Add( next, M );
            od;
        od;
        level := next;
        k := k - 1;
    od;
    return [ r, nsub ];
end;

FS39_FastInvariants := function( S )
    local t, ab, e, s, res;
    t := Runtime();
    ab := Number( MaximalSubgroupClassReps( S ), IsAbelian );
    e := FS39_ThreeRankFast( S );
    s := FS39_SectionalRankFast( S, e[1] );
    res := rec( Z := Size( Centre( S ) ), class := NilpotencyClassOfGroup( S ), exponent := Exponent( S ),
                d := RankPGroup( S ), derived := Size( DerivedSubgroup( S ) ), abmax := ab, rank3 := e[1],
                ea_visited := e[2], secrank := s[1], sub_visited := s[2], ms := Runtime() - t );
    return res;
end;
