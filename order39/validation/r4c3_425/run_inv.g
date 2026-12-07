SetPrintFormattingStatus( "*stdout*", false );
Read( "/home/user/fusionsystems/order39/validation/r4c3_425/inv425.g" );
Read( "/home/user/fusionsystems/order39/validation/r4c3_425/sample_codes_1.g" );
OUT := "/home/user/fusionsystems/order39/validation/r4c3_425/inv_sample_1.txt";
PrintTo( OUT, "" );
for e in CODES425 do
    S := PcGroupCode( e[2], 3^9 );
    r := Inv425( S );
    AppendTo( OUT, e[1], ";", Inv425String( r ), "\n" );
od;
QUIT;
