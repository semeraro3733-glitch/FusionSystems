# Stage 1a with the Stage 1b prefilter on the q425 groups of QA_IN (FS39_Run425UnitB of validation/r4c3_425/unit425b.g),
# outputs QA_OUT.txt, QA_OUT_codes.txt, QA_OUT_pre1b.txt, then the totals of shadow.g
QA_T0 := Runtime();
FS39_Run425UnitB( QA_IN, Concatenation( QA_OUT, ".txt" ), Concatenation( QA_OUT, "_codes.txt" ), Concatenation( QA_OUT, "_pre1b.txt" ) );
FS39_AppendLine( Concatenation( QA_OUT, ".txt" ), Concatenation( "# total ms ", String( Runtime() - QA_T0 ) ) );
if IsBound( FS39_LZ_Counts ) then FS39_AppendLine( Concatenation( QA_OUT, ".txt" ), Concatenation( "# LZ ", String( FS39_LZ_Counts ) ) ); fi;
if IsBound( SH_Totals ) then SH_Totals(); fi;
QUIT;
