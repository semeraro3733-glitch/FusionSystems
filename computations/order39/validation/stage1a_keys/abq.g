# A/B on the q425 sample: FS39_USE_RADICAL_CHAINS := AB_RC (9 December 2026)
FS39_USE_RADICAL_CHAINS := AB_RC;
QA_T0 := Runtime();
FS39_Run425UnitB( QA_IN, Concatenation( QA_OUT, ".txt" ), Concatenation( QA_OUT, "_codes.txt" ), Concatenation( QA_OUT, "_pre1b.txt" ) );
FS39_AppendLine( Concatenation( QA_OUT, ".txt" ), Concatenation( "# total ms ", String( Runtime() - QA_T0 ) ) );
FS39_AppendLine( Concatenation( QA_OUT, ".txt" ), Concatenation( "# rc ", String( FS39_RC_Counts ) ) );
FS39_AppendLine( Concatenation( QA_OUT, ".txt" ), Concatenation( "# lz ", String( FS39_LZ_Counts ) ) );
FS39_AppendLine( Concatenation( QA_OUT, ".txt" ), Concatenation( "# timers ", String( FS38_Timers ) ) );
QUIT;
