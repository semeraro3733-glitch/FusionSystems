# Test data for grp39.h (8 December 2026): random P, random g, h in S = MakeS39(pid, P); prints
# "pid <36 digits of P> g h g*h g^3 [g,h]" (exponent vectors over the pc generators x1..x4, w1, w2, e1..e3).
Read( "par39.g" );
Reset( GlobalMersenneTwister, 7 ); Reset( GlobalRandomSource, 7 );
out := OutputTextFile( "arith39.txt", false ); SetPrintFormattingStatus( out, false );
D := l -> Concatenation( List( l, String ) );
for pid in [ 469, 453, 440 ] do
    for t in [ 1 .. 200 ] do
        P := RandomP39(); S := MakeS39( pid, P ); pc := Pcgs( S );
        for s in [ 1 .. 5 ] do
            g := Random( S ); h := Random( S );
            AppendTo( out, pid, " ", D( Concatenation( P ) ), " ", D( ExponentsOfPcElement( pc, g ) ), " ",
                D( ExponentsOfPcElement( pc, h ) ), " ", D( ExponentsOfPcElement( pc, g * h ) ), " ",
                D( ExponentsOfPcElement( pc, g^3 ) ), " ", D( ExponentsOfPcElement( pc, Comm( g, h ) ) ), "\n" );
        od;
    od;
od;
CloseStream( out );
QUIT;
