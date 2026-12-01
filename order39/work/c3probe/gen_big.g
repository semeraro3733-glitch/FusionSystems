SetPrintFormattingStatus( "*stdout*", false );
Read( "scripts/gen_descendants_stream.g" );
for x in [ [ 2187, 398, 322464 ], [ 729, 115, 149813 ], [ 243, 37, 350652 ] ] do
    f := Concatenation( "data/descendants/", String( x[1] ), "_", String( x[2] ), ".txt" );
    FS39_StreamDescendants( x[1], x[2], x[3], f );
od;
QUIT;
