# explore.g (14 Dec 2026, 17:36 UTC): structure of p9.118625 (parent 2187#9107, 10 systems found by helper B's p9k
# run, result line sent at 17:23 UTC): direct factors with their IdGroup, centre, derived subgroup.
# Code from data/stage1a/p9/u184_codes.txt.  run (in order39): gap -q -b validation/p9_118625_sys/explore.g
SizeScreen( [ 4096, 24 ] );
CODELINES := Filtered( SplitString( StringFile( "data/stage1a/p9/u184_codes.txt" ), "\n" ), l -> l <> "" );
CODEOF := function( id ) local w; w := SplitString( First( CODELINES, l -> StartsWith( l, Concatenation( String( id ), ";" ) ) ), ";" ); return Int( w[5] ); end;
for id in [ 118625 ] do
    S := PcGroupCode( CODEOF( id ), 3^9 );
    DF := DirectFactorsOfGroup( S );
    Print( "p9.", id, ": direct factors ", List( DF, U -> [ Size( U ), IdGroup( U ) ] ), "\n" );
    Print( "  Z(S) ", AbelianInvariants( Centre( S ) ), ", S/S' ", AbelianInvariants( S ), ", |S'| ", Size( DerivedSubgroup( S ) ),
           ", nilpotency class ", NilpotencyClassOfGroup( S ), ", exponent ", Exponent( S ), ", rank ", Length( MinimalGeneratingSet( S ) ), "\n" );
    Print( "  lower central series orders ", List( LowerCentralSeries( S ), Size ), "\n" );
    Print( "  Omega_1(S) ", Size( Omega( S, 3 ) ), ", Agemo_1(S) ", Size( Agemo( S, 3 ) ), "\n" );
od;
QUIT;
