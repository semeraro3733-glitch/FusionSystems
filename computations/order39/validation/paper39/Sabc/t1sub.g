# T1 = <x, v, u, d> in S(a,0,c): does it depend on a?  Compare S_28 (a=1,c=0), S_3 (a=om,c=0), S_29 (1,om^2), S_30 (om,om^3)
SizeScreen( [ 4096, 24 ] ); SetPrintFormattingStatus( "*stdout*", false );
Read( "<scratch>/fam/model.g" ); LoadPackage( "polycyclic", false ); LoadPackage( "autpgrp", false );
sub := function( a, b, c ) local G, g; G := ModelGroup( a, b, c ); g := GeneratorsOfGroup( G ); return Subgroup( G, g{ [ 1, 2, 3, 4, 6, 7, 8, 9 ] } ); end;
L := [ [ "S_28", om^0, 0*om, 0*om ], [ "S_3", om, 0*om, 0*om ], [ "S_29", om^0, 0*om, om^2 ], [ "S_30", om, 0*om, om^3 ] ];
T := List( L, l -> sub( l[2], l[3], l[4] ) );
for i in [ 1 .. 4 ] do Print( "#T1 ", L[i][1], " order 3^", LogInt( Size( T[i] ), 3 ), " exponent ", Exponent( T[i] ), " |Z| ", Size( Centre( T[i] ) ), " |T1'| ", Size( DerivedSubgroup( T[i] ) ), " class ", NilpotencyClassOfGroup( T[i] ), "\n" ); od;
# the subgroups T1 of S_28 and S_3 have the same defining relations: map generators to generators
for p in [ [ 1, 2 ], [ 3, 4 ], [ 1, 3 ] ] do
    h := GroupHomomorphismByImages( T[p[1]], T[p[2]], GeneratorsOfGroup( T[p[1]] ), GeneratorsOfGroup( T[p[2]] ) );
    Print( "#T1 generators to generators ", L[p[1]][1], " -> ", L[p[2]][1], ": ", h <> fail, "\n" );
od;
# a Sylow 3-subgroup of PSp_4(9): compare with T1 for c = 0
P := SylowSubgroup( PSp( 4, 9 ), 3 ); P := Image( IsomorphismPcGroup( P ) );
Print( "#T1 Sylow PSp4(9): order 3^", LogInt( Size( P ), 3 ), " exponent ", Exponent( P ), " |Z| ", Size( Centre( P ) ), "\n" );
Q := PcGroupCode( CodePcGroup( Image( IsomorphismSpecialPcGroup( T[1] ) ) ), Size( T[1] ) );
LoadPackage( "anupq", false );
Print( "#T1 S_28 T1 isomorphic to Sylow of PSp4(9): ", IsIsomorphicPGroup( Q, P ), "\n" );
Print( "#DONE\n" ); QUIT;
