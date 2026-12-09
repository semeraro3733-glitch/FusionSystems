A := SylowSubgroup( AlternatingGroup( 21 ), 3 );
S := Image( IsomorphismPcGroup( A ) );
Print( "|S| = ", Size( S ), ", rank ", RankPGroup( S ), "\n" );
P2 := PCentralSeries( S, 3 );
Print( "lower exponent-3 central series sizes ", List( P2, Size ), "\n" );
Q := S / P2[3];
Print( "parent order ", Size( Q ), ", IdGroup ", IdGroup( Q ), "\n" );
QUIT;
