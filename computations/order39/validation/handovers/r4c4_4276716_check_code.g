SetPrintFormattingStatus( "*stdout*", false );
d := FS39_ParentDescendants( [ 6561, 459830, 115 ] );
c := 351498796192554535113703022868598192602886535088113409703285902968551303068001770372869;
PrintTo( "work/r4c4_4276716/check_code.txt", "6561#459830: ", Length( d ), " descendants; age 98 has the code sent by A: ", CodePcGroup( d[98] ) = c, "\n" );
QUIT;
