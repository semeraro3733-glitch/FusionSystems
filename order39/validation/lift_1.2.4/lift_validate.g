# Stage 2 again for groups whose candidates use FS_LiftClosures, every call compared old/new (work/diag/lift_new.g)
FS_LIFT_COMPARE := true;
FS39_USE_UTEST := false;
labels := Filtered( SplitString( StringFile( FS39_Path( "work/diag/lift_test_groups.txt" ) ), "\n" ), l -> Length( l ) > 0 );
for L in labels do
    w := SplitString( L, "." );
    rc := SplitString( w[1]{[ 2 .. Length( w[1] ) ]}, "c" );
    S := FS39_Group( Int( rc[1] ), Int( rc[2] ), Int( w[2] ) );
    old := SplitString( StringFile( FS39_Path( "logs/stage2_", L, "_result.log" ) ), ";" )[2];
    r := FS39_Stage2( S, Concatenation( "lift check ", L ), FS39_Path( "work/diag/lift/", L, ".log" ), FS39_Path( "work/diag/lift/", L, "_ckpt.txt" ) );
    Print( "#V ", L, ": ", Length( r.descriptions ), " systems (stored ", old, "), incomplete ", r.incomplete, "; ", FS_LIFT_STATS, "\n" );
od;
Print( "#V done ", FS_LIFT_STATS, "\n" );
QUIT;
