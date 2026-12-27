# Driver for the q425 sample (validation/stage1a_lazy/e34ab_q425_in.txt, 120 groups) with the counters of the stores
# of FS39_LZ_KEYS (README.md); QA_LZFILE, if bound, is a Stage 1a file read after the installed one.  Run with
#   gap -q -b -o 3g -l ";<repo>/gap" scripts/stage1b2_batch.g validation/r4c3_425/unit425b.g
#       [-c 'FS39_LZ_KEYS := "verify";'] -c 'QA_LZFILE := ...; QA_IN := "validation/stage1a_lazy/e34ab_q425_in.txt";
#       QA_OUT := "out";' validation/stage1a_keys/q425k.g
if IsBound( QA_LZFILE ) then Read( QA_LZFILE ); fi;
QA_T0 := Runtime();
FS39_Run425UnitB( QA_IN, Concatenation( QA_OUT, ".txt" ), Concatenation( QA_OUT, "_codes.txt" ), Concatenation( QA_OUT, "_pre1b.txt" ) );
FS39_AppendLine( Concatenation( QA_OUT, ".txt" ), Concatenation( "# total ms ", String( Runtime() - QA_T0 ) ) );
if IsBound( FS39_LZ_Counts ) then FS39_AppendLine( Concatenation( QA_OUT, ".txt" ), Concatenation( "# LZ ", String( FS39_LZ_Counts ) ) ); fi;
if IsBound( FS39_FC_Counts ) then FS39_AppendLine( Concatenation( QA_OUT, ".txt" ), Concatenation( "# FC ", String( FS39_FC_Counts ) ) ); fi;
if IsBound( FS39_CL_Counts ) then FS39_AppendLine( Concatenation( QA_OUT, ".txt" ), Concatenation( "# CL ", String( FS39_CL_Counts ) ) ); fi;
if IsBound( FS39_LZK_Counts ) then FS39_AppendLine( Concatenation( QA_OUT, ".txt" ), Concatenation( "# LZK ", String( FS39_LZK_Counts ) ) ); fi;
FS39_AppendLine( Concatenation( QA_OUT, ".txt" ), Concatenation( "# timers ", String( FS38_Timers ) ) );
QUIT;
