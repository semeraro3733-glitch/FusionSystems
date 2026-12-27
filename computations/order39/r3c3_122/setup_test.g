SetPrintFormattingStatus( "*stdout*", false ); BreakOnError := false;
Read( "r3c3_122/setup.g" );
Print( "order of -1 on M: ", Order( AutOfMat( -IdentityMat( 3, GF(3) ) ) ), "\n" );
QUIT;
