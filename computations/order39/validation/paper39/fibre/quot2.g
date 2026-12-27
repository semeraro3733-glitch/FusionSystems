SizeScreen( [ 4096, 24 ] ); SetPrintFormattingStatus( "*stdout*", false );
Read( "<scratch>/fam/model.g" ); LoadPackage( "polycyclic", false ); LoadPackage( "anupq", false ); LoadPackage( "sglppow", false );
isol := function( G, i ) return IsIsomorphicPGroup( Image( IsomorphismPcGroup( G ) ), SmallGroup( 2187, i ) ); end;
for l in [ [ om^0, 0*om, 0*om ], [ om, 0*om, om^3 ], [ om^0, om^0, 0*om ], [ om, om^0, om^3 ], [ om^2, om^0, om ] ] do
    G := ModelGroup( l[1], l[2], l[3] ); g := GeneratorsOfGroup( G ); D := Subgroup( G, g{ [ 8, 9 ] } ); N := Subgroup( G, g{ [ 3 .. 9 ] } ); e5 := Subgroup( G, g{ [ 3, 4, 5, 8, 9 ] } );
    Print( "#Q ", List( l, LogF ), " D = Z(G) ", D = Centre( G ), " G/D = 3^7#9109 ", isol( G / D, 9109 ), ", = 3^7#6576 ", isol( G / D, 6576 ), "; N_G(E) = <v,z,u,d> ", Normalizer( G, e5 ) = N, " E ", AbelianInvariants( e5 ), " |G'| ", Size( DerivedSubgroup( G ) ), " |Phi| ", Size( FrattiniSubgroup( G ) ), " exponent ", Exponent( G ), " class ", NilpotencyClassOfGroup( G ), " d ", RankPGroup( G ), "\n" );
od;
Print( "#Q UT_3(9) x 3 = 3^7#9109 ", isol( DirectProduct( SmallGroup( 729, 469 ), CyclicGroup( 3 ) ), 9109 ), "\n" );
Print( "#DONE\n" ); QUIT;
