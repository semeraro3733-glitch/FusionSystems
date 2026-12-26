# T1 of S(a,0,c) in the library of groups of order 3^8, S/D for all 25 groups
SizeScreen( [ 4096, 24 ] ); SetPrintFormattingStatus( "*stdout*", false );
Read( "<scratch>/fam/model.g" ); LoadPackage( "polycyclic", false ); LoadPackage( "anupq", false ); LoadPackage( "sglppow", false );
sub := function( a, b, c ) local G, g; G := ModelGroup( a, b, c ); g := GeneratorsOfGroup( G ); return Subgroup( G, g{ [ 1, 2, 3, 4, 6, 7, 8, 9 ] } ); end;
for l in [ [ "S_28", om^0, 0*om, 704128 ], [ "S_29", om^0, om^2, 704148 ], [ "S_30", om, om^3, 704154 ] ] do
    T := Image( IsomorphismPcGroup( sub( l[2], 0*om, l[3] ) ) );
    Print( "#LIB T1 of ", l[1], " isomorphic to SmallGroup(6561,", l[4], "): ", IsIsomorphicPGroup( T, SmallGroup( 6561, l[4] ) ), "\n" );
od;
Print( "#DONE\n" ); QUIT;
