SizeScreen( [ 4096, 24 ] ); SetPrintFormattingStatus( "*stdout*", false );
S := PcGroupCode( 1340262257028439286334012431227328878290202278332515363402403222492706405566232866809584316210640642, 3^9 );
p := Pcgs( S );
sub := function( l ) return Subgroup( S, List( l, e -> PcElementByExponents( p, e ) ) ); end;
Q3 := sub( [ [ 1, 0, 0, 0, 0, 0, 0, 0, 0 ], [ 0, 0, 1, 0, 0, 0, 0, 0, 0 ], [ 0, 0, 0, 1, 0, 0, 0, 0, 0 ] ] );  # stored P1
Q2 := sub( [ [ 0, 1, 0, 0, 0, 0, 0, 0, 0 ], [ 0, 0, 1, 0, 0, 0, 0, 0, 0 ], [ 0, 0, 0, 1, 0, 0, 0, 0, 0 ], [ 0, 0, 0, 0, 1, 0, 0, 0, 0 ], [ 0, 0, 0, 0, 0, 1, 0, 0, 0 ] ] );
Q1 := sub( [ [ 0, 0, 0, 0, 1, 0, 0, 0, 0 ], [ 1, 0, 1, 0, 0, 0, 0, 0, 0 ], [ 0, 1, 1, 0, 0, 0, 0, 0, 0 ] ] );
R1 := sub( [ [ 0, 0, 0, 0, 0, 0, 1, 0, 0 ], [ 1, 0, 0, 0, 2, 0, 0, 0, 0 ], [ 0, 1, 1, 0, 2, 0, 0, 0, 0 ] ] );
R2 := sub( [ [ 0, 0, 0, 0, 0, 0, 1, 0, 0 ], [ 0, 2, 2, 0, 1, 0, 0, 0, 1 ], [ 1, 0, 2, 0, 2, 0, 0, 1, 1 ] ] );
Print( "orders ", List( [ S, Q1, Q2, Q3, R1, R2 ], Size ), " d(S) = ", RankPGroup( S ), "\n" );
M1 := Normalizer( S, R1 ); M2 := Normalizer( S, R2 );
Print( "N_S(R1) = N_S(R2): ", M1 = M2, "; order ", Size( M1 ), "; equal to a Q_i: ", List( [ Q1, Q2, Q3 ], q -> [ q = M1, q = M2 ] ), "\n" );
Print( "M_i = R_i Phi(S): ", M1 = ClosureGroup( FrattiniSubgroup( S ), R1 ), M2 = ClosureGroup( FrattiniSubgroup( S ), R2 ), "\n" );
Print( "R_i meet Q_j orders: ", List( [ R1, R2 ], r -> List( [ Q1, Q2, Q3 ], q -> Size( Intersection( r, q ) ) ) ), "\n" );
Print( "Q1 meet Q2 meet Q3 = Phi(S): ", Intersection( Q1, Q2, Q3 ) = FrattiniSubgroup( S ), "\n" );
Print( "contain Q_i meet Q_j Phi: ", List( [ M1, M2 ], m -> List( [ [ Q1, Q2 ], [ Q1, Q3 ], [ Q2, Q3 ] ], c -> IsSubset( m, Intersection( c[1], c[2] ) ) ) ), "\n" );
Print( "maximal subgroups: ", Length( MaximalSubgroups( S ) ), ", types |Z|,|D|,|Phi|,d,exp: ", List( MaximalSubgroups( S ), m -> [ Position( [ Q1, Q2, Q3, M1, M2 ], m ), Size( Center( m ) ), Size( DerivedSubgroup( m ) ), RankPGroup( m ), Exponent( m ) ] ), "\n" );
# subgroups of index 3 in M1 with the invariants of R1
inv := function( r ) return [ Size( Center( r ) ), Size( DerivedSubgroup( r ) ), RankPGroup( r ), Exponent( r ), NilpotencyClassOfGroup( r ) ]; end;
for m in Set( [ M1, M2 ] ) do
  l := Filtered( MaximalSubgroups( m ), r -> inv( r ) = inv( R1 ) );
  o := Orbits( S, l );
  Print( "index 3 in M: ", Length( MaximalSubgroups( m ) ), ", with the invariants of R1: ", List( o, x -> [ Length( x ), R1 in x, R2 in x, IdGroup( DerivedSubgroup( x[1] ) ), IdGroup( Center( x[1] ) ), Size( Omega( x[1], 3 ) ), Number( x[1], g -> Order( g ) = 9 ) ] ), "\n" );
od;
for r in [ R1, R2 ] do Print( "R: Z ", IdGroup( Center( r ) ), " R/Z ", IdGroup( r / Center( r ) ), " R' ", IdGroup( DerivedSubgroup( r ) ), " ZR/R'..: ", List( LowerCentralSeries( r ), Size ), " upper ", List( UpperCentralSeries( r ), Size ), " elements of order 9: ", Number( r, g -> Order( g ) = 9 ), "\n" ); od;
QUIT;
