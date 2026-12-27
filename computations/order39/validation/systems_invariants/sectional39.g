# Sectional ranks (the largest number of generators of a subgroup) of the groups of order 3^9 with systems and of
# the factors of the direct products among them (1 December 2026), for the column "rank" of the table of
# Theorem Thmp^9: the tables of the addendum give the sectional rank, as order38/scripts/summary_invariants.g
# computed it for 3^8.  For S1 x S2 the sectional rank is the sum of those of the factors (a subgroup H has
# d(H) <= d(H meet S1) + d(H S1/S1)), so r3c5.115488 = (C9 wr C3) x C9 is done through C9 wr C3.
# Depth-first through the classes of maximal subgroups as FS38_SecRank, descending into M only when
# log_3 |M| exceeds the best d(H) so far; subgroups of order at most 3^7 are visited once per isomorphism type
# (IdGroup), which the first version (without it) needed: it ran out of 3 GB on (C9 wr C3) x C9.
# Run from order39/:  gap -q -b -o 3g validation/systems_invariants/sectional39.g > validation/systems_invariants/sectional39.out
SetPrintFormattingStatus( "*stdout*", false );
LoadPackage( "sglppow" );
Read( "scripts/common.g" );
SecRank := function( S )
    local best, seen, visit, maxid;
    best := 0;
    seen := [];
    maxid := 3^6;
    if IdGroupsAvailable( 3^7 ) then maxid := 3^7; fi;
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
Fam := function( r, c, i ) return PcGroupCode( FS39_ReadFamily( r, c )[ i ].code, 3^9 ); end;
C9wrC3 := function()
    local W;
    W := WreathProduct( CyclicGroup( IsPermGroup, 9 ), CyclicGroup( IsPermGroup, 3 ) );
    return Image( IsomorphismPcGroup( W ) );
end;
L := [
  [ "3^{1+2}_+ = 27#3", function() return SmallGroup( 27, 3 ); end ],
  [ "W = 81#7", function() return SmallGroup( 81, 7 ); end ],
  [ "X = 81#8", function() return SmallGroup( 81, 8 ); end ],
  [ "Y = 81#9", function() return SmallGroup( 81, 9 ); end ],
  [ "B = 243#26", function() return SmallGroup( 243, 26 ); end ],
  [ "M95 = 729#95", function() return SmallGroup( 729, 95 ); end ],
  [ "M97 = 729#97", function() return SmallGroup( 729, 97 ); end ],
  [ "M98 = 729#98", function() return SmallGroup( 729, 98 ); end ],
  [ "M99 = 729#99", function() return SmallGroup( 729, 99 ); end ],
  [ "M100 = 729#100", function() return SmallGroup( 729, 100 ); end ],
  [ "729#479 = 3^2 x (C3 wr C3)", function() return SmallGroup( 729, 479 ); end ],
  [ "UT_3(9)", function() return Image( IsomorphismPcGroup( SylowSubgroup( SL( 3, 9 ), 3 ) ) ); end ],
  [ "C9 wr C3 (r3c5.115488 = (C9 wr C3) x C9)", C9wrC3 ],
  [ "r2c8.3", function() return Fam( 2, 8, 3 ); end ],
  [ "r3c5.39817", function() return Fam( 3, 5, 39817 ); end ],
  [ "r3c5.61011", function() return Fam( 3, 5, 61011 ); end ],
  [ "r3c4.116444", function() return PcGroupCode( 26786983954486368319606936568217225296624744899284110052760252910017800918311780121, 3^9 ); end ],
  [ "r3c4.124374", function() return PcGroupCode( 26786984046675549817127557133730070943631723090530747057866296000047078268601253657, 3^9 ); end ],
  [ "known.3 = UT_3(27)", function() return PcGroupCode( FS39_ReadFamily( "known", 0 )[ 3 ].code, 3^9 ); end ] ];
Print( "IdGroup used up to order ", 3^6 * ( 1 + 2 * Number( [ 1 ], x -> IdGroupsAvailable( 3^7 ) ) ), "\n" );
for x in L do
    t := Runtime();
    S := x[2]();
    r := SecRank( S );
    Print( x[1], ": order 3^", Length( Factors( Size( S ) ) ), ", d(S) = ", RankPGroup( S ), ", sectional rank ", r[1],
           " (", r[2], " isomorphism types visited, ", Runtime() - t, " ms)\n" );
od;
Print( "DONE\n" );
QUIT;
