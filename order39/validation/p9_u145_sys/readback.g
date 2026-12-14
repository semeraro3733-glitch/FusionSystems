# Read-back check of the recorded systems files data/systems/p9.<index>.g against systems_<index>_seed1.g of this
# directory: the same descriptions and data, and the code in the header line equal to P9_CODE.
#   run from order39/: gap -q -b -o 2g validation/p9_u145_sys/readback.g > validation/p9_u145_sys/readback.out
SetPrintFormattingStatus( "*stdout*", false );
for ID9 in [ 89816, 90082, 90184 ] do
    Read( Concatenation( "validation/p9_u145_sys/systems_", String( ID9 ), "_seed1.g" ) );
    f := Concatenation( "data/systems/p9.", String( ID9 ), ".g" );
    Read( f );
    head := SplitString( StringFile( f ), "\n" )[1];
    Print( "#R p9.", ID9, ": ", Length( FS39_SYSTEMS ), " systems recorded, ", Length( P9_SYSTEMS ), " in the seed-1 file; ",
           "same descriptions ", List( FS39_SYSTEMS, x -> x.desc ) = List( P9_SYSTEMS, x -> x.desc ),
           ", same data ", List( FS39_SYSTEMS, x -> x.data ) = List( P9_SYSTEMS, x -> x.data ),
           ", code in header ", PositionSublist( head, Concatenation( "(code ", String( P9_CODE ), ")" ) ) <> fail, "\n" );
od;
Print( "#DONE\n" );
QUIT;
