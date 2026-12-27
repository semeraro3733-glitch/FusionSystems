SetPrintFormattingStatus( "*stdout*", false ); BreakOnError := false;
ENUM_MODE := "sample"; ENUM_ONEIN := 2000;
Reset( GlobalMersenneTwister, 7 ); Reset( GlobalRandomSource, 7 );
ENUM_OUT := "r3c3_122/sample_enum.txt"; PrintTo( ENUM_OUT, "" );
Read( "r3c3_122/enum.g" );
QUIT;
