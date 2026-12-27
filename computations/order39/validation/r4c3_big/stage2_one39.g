# Stage 2 (FS39_Stage2) on one parametrised descendant of 729#PID (par39.g; P as 36 digits in PDIGITS); log to LOGFILE.
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
Read( FS39_Path( "validation/r4c3_big/par39.g" ) );
d := List( PDIGITS, c -> IntChar( c ) - 48 );
P := List( [ 0 .. 11 ], i -> d{[ 3 * i + 1 .. 3 * i + 3 ]} );
S := MakeS39( PID, P );
S := PcGroupCode( CodePcGroup( S ), 3^9 );
t := Runtime();
res := FS39_Stage2( S, Concatenation( "729#", String( PID ), " descendant ", PDIGITS ), LOGFILE, Concatenation( LOGFILE, ".ckpt" ) );
Print( "#P ", PDIGITS, ": ", Length( res.descriptions ), " systems, incomplete ", res.incomplete, ", ", Runtime() - t, " ms\n" );
for x in res.descriptions do Print( "#P   ", x, "\n" ); od;
QUIT;
