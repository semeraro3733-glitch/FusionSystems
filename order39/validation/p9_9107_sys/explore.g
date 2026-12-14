# explore.g (14 Dec 2026, output written 13:49 UTC from the scratch directory, copied here at 14:04 UTC): the normal subgroups of
# helper B's groups p9.119950 and p9.119975 and of S_2 = p9.119983 (parent 2187#9107): counts, direct factors, the
# normal subgroups of order 81 by IdGroup and of order 3^8 by (abelian invariants, |Z|).  Codes from
# data/stage1a/p9/u184_codes.txt.  run (in order39): gap -q -b validation/p9_9107_sys/explore.g > explore.out
SizeScreen( [ 4096, 24 ] );
CODELINES := Filtered( SplitString( StringFile( "data/stage1a/p9/u184_codes.txt" ), "\n" ), l -> l <> "" );
CODEOF := function( id ) local w; w := SplitString( First( CODELINES, l -> StartsWith( l, Concatenation( String( id ), ";" ) ) ), ";" ); return Int( w[5] ); end;
for id in [ 119950, 119975, 119983 ] do
    S := PcGroupCode( CODEOF( id ), 3^9 );
    NS := NormalSubgroups( S );
    Print( "p9.", id, ": ", Length( NS ), " normal subgroups; direct factors ", List( DirectFactorsOfGroup( S ), Size ), "\n" );
    y9 := Filtered( NS, U -> Size( U ) = 81 and IdGroup( U ) = [ 81, 9 ] );
    Print( "  normal SmallGroup(81,9): ", Length( y9 ), "; pairs with trivial intersection: ",
           Number( Combinations( [ 1 .. Length( y9 ) ], 2 ), c -> Size( Intersection( y9[c[1]], y9[c[2]] ) ) = 1 ), "\n" );
    Print( "  normal subgroups of order 81 by IdGroup: ", Collected( List( Filtered( NS, U -> Size( U ) = 81 ), IdGroup ) ), "\n" );
    Print( "  normal subgroups of order 3^8: ", Collected( List( Filtered( NS, U -> Size( U ) = 3^8 ), U -> [ AbelianInvariants( U ), Size( Centre( U ) ) ] ) ), "\n" );
    Print( "  Z(S) ", AbelianInvariants( Centre( S ) ), ", S' ", IdGroup( DerivedSubgroup( S ) ), ", S/S' ", AbelianInvariants( S ),
           ", Omega_1(Z) ", Size( Omega( Centre( S ), 3 ) ), ", centre of S' ", Size( Centre( DerivedSubgroup( S ) ) ), "\n" );
od;
QUIT;
