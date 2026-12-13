# Stage 2 (FS39_Stage2, current defaults) with FS39_USE_C9E5 := true (scripts/c9e5.g) on one group given by its pc
# code: CODE (an integer), NAME, LOGFILE (a new log, so that no checkpoint of the runs without c9e5.g is reused).
# For p9.29515 and p9.29516 (13 December 2026, notes.md).
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../order39/scripts/stage2.g" ) );
FS39_USE_C9E5 := true;
S := PcGroupCode( CODE, 3^9 );
t := Runtime();
res := FS39_Stage2( S, NAME, LOGFILE, Concatenation( LOGFILE, ".ckpt" ) );
Print( "#P ", NAME, ": ", Length( res.descriptions ), " systems, incomplete ", res.incomplete, ", ", Runtime() - t, " ms\n" );
for x in res.descriptions do Print( "#P   ", x, "\n" ); od;
QUIT;
