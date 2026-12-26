SizeScreen( [ 4096, 24 ] ); SetPrintFormattingStatus( "*stdout*", false );
S := PcGroupCode( 1340262257028439286334012431227328878290202278332515363402403222492706405566232866809584316210640642, 3^9 );
p := Pcgs( S );
sub := function( l ) return Subgroup( S, List( l, e -> PcElementByExponents( p, e ) ) ); end;
R1 := sub( [ [ 0, 0, 0, 0, 0, 0, 1, 0, 0 ], [ 1, 0, 0, 0, 2, 0, 0, 0, 0 ], [ 0, 1, 1, 0, 2, 0, 0, 0, 0 ] ] );
M1 := Normalizer( S, R1 );
Print( "PSp6(3): maximal subgroups of M1, |Z|, |D|, |Phi| and lengths of S-classes: ", List( Orbits( S, MaximalSubgroups( M1 ) ), o -> [ Size( Center( o[1] ) ), Size( DerivedSubgroup( o[1] ) ), Size( FrattiniSubgroup( o[1] ) ), Length( o ), R1 in o ] ), "\n" );
QUIT;
