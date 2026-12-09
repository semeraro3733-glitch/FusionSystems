# Driver for the q425 sample with timers (README.md, "The test in pass 1 as well"): as ../pattern32_fast/q425ab.g, with
# FS38_Timers, FS38_Counts, the counters of the cheap order test and the timers of prof_chain.g at the end.  Run with
#   gap -q -b -o 3g -l ";<repo>/gap" scripts/stage1b2_batch.g validation/r4c3_425/unit425b.g <read the new stage1a_lazy.g>
#       [-c 'PT_ORDER := "after";' validation/stage1a_points/variant.g] validation/stage1a_points/prof_chain.g
#       -c 'QA_IN := "validation/stage1a_lazy/e34ab_q425_in.txt"; QA_OUT := "out";' validation/stage1a_points/q425ab_pc.g
QA_T0 := Runtime();
FS39_Run425UnitB( QA_IN, Concatenation( QA_OUT, ".txt" ), Concatenation( QA_OUT, "_codes.txt" ), Concatenation( QA_OUT, "_pre1b.txt" ) );
FS39_AppendLine( Concatenation( QA_OUT, ".txt" ), Concatenation( "# total ms ", String( Runtime() - QA_T0 ) ) );
if IsBound( FS39_LZ_Counts ) then FS39_AppendLine( Concatenation( QA_OUT, ".txt" ), Concatenation( "# LZ ", String( FS39_LZ_Counts ) ) ); fi;
if IsBound( FS39_PT_Counts ) then FS39_AppendLine( Concatenation( QA_OUT, ".txt" ), Concatenation( "# PT ", String( FS39_PT_Counts ) ) ); fi;
FS39_AppendLine( Concatenation( QA_OUT, ".txt" ), Concatenation( "# timers ", String( FS38_Timers ) ) );
FS39_AppendLine( Concatenation( QA_OUT, ".txt" ), Concatenation( "# counts ", String( FS38_Counts ) ) );
FS39_AppendLine( Concatenation( QA_OUT, ".txt" ), Concatenation( "# EO ", String( FS39_EO_Counts ) ) );
if IsBound( PC_T ) then
    FS39_AppendLine( Concatenation( QA_OUT, ".txt" ), Concatenation( "# PC_T ", String( PC_T ) ) );
    FS39_AppendLine( Concatenation( QA_OUT, ".txt" ), Concatenation( "# PC_N ", String( PC_N ) ) );
fi;
QUIT;
