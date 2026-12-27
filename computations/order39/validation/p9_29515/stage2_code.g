# Stage 2 (FS39_Stage2, current defaults) on one group given by its pc code: CODE (an integer), NAME, LOGFILE.
# Used for p9.29515 and p9.29516 (2187#5994, unit 24, helper A: INCOMPLETE there; 13 December 2026, notes.md).
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
S := PcGroupCode( CODE, 3^9 );
t := Runtime();
res := FS39_Stage2( S, NAME, LOGFILE, Concatenation( LOGFILE, ".ckpt" ) );
Print( "#P ", NAME, ": ", Length( res.descriptions ), " systems, incomplete ", res.incomplete, ", ", Runtime() - t, " ms\n" );
for x in res.descriptions do Print( "#P   ", x, "\n" ); od;
QUIT;
