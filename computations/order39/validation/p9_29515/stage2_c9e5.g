# Stage 2 (FS39_Stage2, current defaults) with FS39_USE_C9E5 := true (scripts/c9e5.g) on one group given by its pc
# code: CODE (an integer), NAME, LOGFILE (a new log, so that no checkpoint of the runs without c9e5.g is reused).
# For p9.29515 and p9.29516 (13 December 2026, notes.md).
# (14 December 2026) FS39_C9E5Name := NAME names the stored candidates in G6 (the cache of scripts/c9e5.g, directory
# validation/p9_29515/c9e5_cache); InfoFusionSystems at level 2 shows the steps of FS_RadicalCandidates; the
# diagnostics FS39_C9E5Diag are printed at the end (#D lines).
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
if IsBound( C9E5FILE ) then Read( C9E5FILE ); fi;     # a newer scripts/c9e5.g (C9E5FILE set on the command line)
FS39_USE_C9E5 := true;
FS39_C9E5Name := NAME;
SetInfoLevel( InfoFusionSystems, 2 );
S := PcGroupCode( CODE, 3^9 );
t := Runtime();
res := FS39_Stage2( S, NAME, LOGFILE, Concatenation( LOGFILE, ".ckpt" ) );
Print( "#P ", NAME, ": ", Length( res.descriptions ), " systems, incomplete ", res.incomplete, ", ", Runtime() - t, " ms\n" );
for x in res.descriptions do Print( "#P   ", x, "\n" ); od;
for x in RecNames( FS39_C9E5Diag ) do Print( "#D ", x, " ", FS39_C9E5Diag.(x), "\n" ); od;
Print( "#P DONE\n" );
QUIT;
