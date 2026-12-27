lines := SplitString( StringFile( FS39_Path( "validation/c3gen/res9x_2187_5994.txt" ) ), "\n" );
for i in [ 11, 12 ] do
    w := SplitString( lines[i], " " );
    P := List( [ 1 .. m ], j -> [ IntChar( w[2][2*j-1] ) - 48, IntChar( w[2][2*j] ) - 48 ] ) * one;
    S0 := MakeS9( P );
    S1 := PcGroupCode( CodePcGroup( S0 ), 3^9 );
    Print( "#CODE ", 29504 + i, ";", w[2], ";", RankPGroup( S1 ), ";", PClassPGroup( S1 ), ";", CodePcGroup( S0 ), "\n" );
od;
QUIT;
