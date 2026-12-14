# explore.g (14 Dec 2026): structure of p9.118932 (parent 2187#9107, 22 systems found by the local Stage 2 at 14:36 UTC):
# direct factors, centre, derived subgroup, normal subgroups of small order, comparison with known.4 = p9.118925.
# Code from data/stage1a/p9/u184_codes.txt.  run (in order39): gap -q -b validation/p9_118932_sys/explore.g
SizeScreen( [ 4096, 24 ] );
CODELINES := Filtered( SplitString( StringFile( "data/stage1a/p9/u184_codes.txt" ), "\n" ), l -> l <> "" );
CODEOF := function( id ) local w; w := SplitString( First( CODELINES, l -> StartsWith( l, Concatenation( String( id ), ";" ) ) ), ";" ); return Int( w[5] ); end;
for id in [ 118932, 118925 ] do
    S := PcGroupCode( CODEOF( id ), 3^9 );
    DF := DirectFactorsOfGroup( S );
    Print( "p9.", id, ": direct factors ", List( DF, U -> [ Size( U ), IdGroup( U ) ] ), "\n" );
    Print( "  Z(S) ", AbelianInvariants( Centre( S ) ), ", S/S' ", AbelianInvariants( S ), ", |S'| ", Size( DerivedSubgroup( S ) ),
           ", nilpotency class ", NilpotencyClassOfGroup( S ), ", exponent ", Exponent( S ), ", rank ", Length( MinimalGeneratingSet( S ) ), "\n" );
    Print( "  lower central series orders ", List( LowerCentralSeries( S ), Size ), "\n" );
    Print( "  Omega_1(S) ", Size( Omega( S, 3 ) ), ", Agemo_1(S) ", Size( Agemo( S, 3 ) ), "\n" );
    NS := NormalSubgroups( S );
    Print( "  ", Length( NS ), " normal subgroups; of order 81 by IdGroup ", Collected( List( Filtered( NS, U -> Size( U ) = 81 ), IdGroup ) ), "\n" );
    Print( "  of order 243: ", Collected( List( Filtered( NS, U -> Size( U ) = 243 ), IdGroup ) ), "\n" );
    Print( "  of order 3^8: ", Collected( List( Filtered( NS, U -> Size( U ) = 3^8 ), U -> [ AbelianInvariants( U ), Size( Centre( U ) ) ] ) ), "\n" );
od;
QUIT;
