# 400 random elements A of G_M (the image of Aut(Q) on the multiplicator M); writes the inverses A^-1 as lines of
# 169 digits (row by row) to randinv.txt, for the invariance test of the filter (invtest.py).
Read( "mats425.g" );
F3 := GF(3);
MATS := List( MATS425, m -> ImmutableMatrix( F3, m * One( F3 ) ) );
GM := Group( MATS );
Reset( GlobalMersenneTwister, 1 );
out := OutputTextFile( "randinv.txt", false ); SetPrintFormattingStatus( out, false );
for i in [ 1 .. 400 ] do
    A := One( GM );
    for j in [ 1 .. 30 ] do A := A * Random( MATS )^Random( [ 1, 2 ] ); od;
    B := A^-1;
    AppendTo( out, Concatenation( List( Concatenation( List( B, r -> List( r, IntFFE ) ) ), String ) ), "\n" );
od;
CloseStream( out );
QUIT;
