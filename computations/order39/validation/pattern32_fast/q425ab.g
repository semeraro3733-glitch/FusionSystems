# Timing driver for the q425 sample: Stage 1a with the Stage 1b prefilter (FS39_Run425UnitB of
# validation/r4c3_425/unit425b.g) on the groups of QA_IN, outputs QA_OUT.txt (with the total time and the LZ counts),
# QA_OUT_codes.txt, QA_OUT_pre1b.txt.  Run after scripts/stage1b2_batch.g and validation/r4c3_425/unit425b.g (for the
# new files: then the new scripts/pattern32.g and a Read of the new scripts/stage1a_lazy.g).
QA_T0 := Runtime();
FS39_Run425UnitB( QA_IN, Concatenation( QA_OUT, ".txt" ), Concatenation( QA_OUT, "_codes.txt" ), Concatenation( QA_OUT, "_pre1b.txt" ) );
FS39_AppendLine( Concatenation( QA_OUT, ".txt" ), Concatenation( "# total ms ", String( Runtime() - QA_T0 ) ) );
if IsBound( FS39_LZ_Counts ) then FS39_AppendLine( Concatenation( QA_OUT, ".txt" ), Concatenation( "# LZ ", String( FS39_LZ_Counts ) ) ); fi;
QUIT;
