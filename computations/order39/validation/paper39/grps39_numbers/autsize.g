# |Aut(S)| (AutPGrp) and finer invariants of the candidates; prints those with the values of the target
LoadPackage( "autpgrp", false );
Read( Concatenation( "<scratch>/libcmp/", LISTF ) );   # TG := [ [name, code] ], CAND := [ [name, pos, code] ]
Fine := function( G )
    local hom, V, W, M, ZM, res;
    hom := NaturalHomomorphismByNormalSubgroupNC( G, FrattiniSubgroup( G ) );
    V := Image( hom ); res := [];
    for W in MaximalSubgroups( V ) do
        M := PreImage( hom, W ); ZM := Centre( M );
        Add( res, [ Size( ZM ), Size( DerivedSubgroup( M ) ), Exponent( M ), RankPGroup( M ), AbelianInvariants( M ), AbelianInvariants( ZM ) ] );
    od;
    return Collected( res );
end;
info := rec();
for t in TG do G := PcGroupCode( t[2], 3^9 ); info.(t[1]) := [ AutomorphismGroupPGroup( G ).size, Fine( G ) ];
    Print( "#T ", t[1], " |Aut| = 2^", Length( Filtered( Factors( info.(t[1])[1] ), x -> x = 2 ) ), " * ", Collected( Factors( info.(t[1])[1] ) ), "\n" ); od;
n := 0;
for c in CAND do
    n := n + 1;
    G := PcGroupCode( c[3], 3^9 );
    if Fine( G ) <> info.(c[1])[2] then continue; fi;
    a := AutomorphismGroupPGroup( G ).size;
    if a = info.(c[1])[1] then Print( "#MATCH ", c[1], " position ", c[2], "\n" ); else Print( "#fine only ", c[1], " position ", c[2], " |Aut| ", Collected( Factors( a ) ), "\n" ); fi;
od;
Print( "#DONE ", n, " candidates\n" );
QUIT;
