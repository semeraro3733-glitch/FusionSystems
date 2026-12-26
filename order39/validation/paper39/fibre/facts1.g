SizeScreen( [ 4096, 24 ] ); SetPrintFormattingStatus( "*stdout*", false );
# (1) maximal subgroups T of That isomorphic to the given group of order 81, up to Aut(That)
for l in [ [ 26, 9 ], [ 30, 9 ], [ 56, 7 ], [ 57, 8 ], [ 58, 9 ] ] do
    H := SmallGroup( 243, l[1] ); m := Filtered( MaximalSubgroups( H ), M -> IdGroup( M ) = [ 81, l[2] ] );
    A := AutomorphismGroup( H ); o := Orbits( A, m, function( M, al ) return Image( al, M ); end );
    Print( "243#", l[1], ": ", Length( MaximalSubgroups( H ) ), " maximal subgroups, types ", Collected( List( MaximalSubgroups( H ), M -> IdGroup( M )[2] ) ), "; isomorphic to 81#", l[2], ": ", Length( m ), ", Aut-orbits ", List( o, Length ), "\n" );
od;
# (2) classes of 2-subgroups
c2 := function( G ) return Number( ConjugacyClassesSubgroups( G ), c -> Size( Representative( c ) ) = 2 ^ LogInt( Size( Representative( c ) ), 2 ) ); end;
W := WreathProduct( CyclicGroup( IsPermGroup, 2 ), SymmetricGroup( 3 ) ); Print( "2 wr Sym(3): order ", Size( W ), " = 2 x Sym(4): ", IdGroup( W ) = IdGroup( DirectProduct( CyclicGroup( 2 ), SymmetricGroup( 4 ) ) ), ", classes of 2-subgroups ", c2( W ), "\n" );
D := DirectProduct( DihedralGroup( IsPermGroup, 8 ), CyclicGroup( IsPermGroup, 2 ) ); Print( "Dih(8) x 2: classes of subgroups ", c2( D ), "\n" );
Print( "Dih(8): classes of subgroups ", c2( DihedralGroup( IsPermGroup, 8 ) ), "\n" );
QUIT;
