# r6c3.52310 again, with the random seed 2 and in one run with the current code (30 November 2026).
# The first run (seed 1) found 20 systems; it was resumed several times under changing settings
# (layer_matrix.g, the GL(5,3) cache, FS_Options.subsystemBound 64 for the first 1101 Borel subgroups,
# then 256; logs/stage2_reseed.txt).  The same 20 systems must come out.  Output in work/r6c3_52310/,
# copied to this directory at the end.
FS39_SEED := 2;
SetInfoLevel( InfoFusionSystems, 1 );
S := FS39_Group( 6, 3, 52310 );
res := FS39_Stage2( S, "r6c3.52310 (seed 2)", FS39_Path( "work/r6c3_52310/seed2.log" ), FS39_Path( "work/r6c3_52310/seed2_ckpt.txt" ) );
FS39_AppendLine( FS39_Path( "work/r6c3_52310/seed2_result.txt" ), Concatenation( "r6c3.52310;", String( Length( res.descriptions ) ), ";", String( res.time ), ";", JoinStringsWithSeparator( res.descriptions, " | " ), function() if res.incomplete then return ";INCOMPLETE"; fi; return ""; end() ) );
o := OutputTextFile( FS39_Path( "work/r6c3_52310/seed2_systems.g" ), false ); SetPrintFormattingStatus( o, false );
AppendTo( o, "# the systems of the seed-2 run of r6c3.52310 (validation/r6c3_52310/seed2.g)\nFS39_SYSTEMS_SEED2 := [\n" );
for i in [ 1 .. Length( res.data ) ] do
    AppendTo( o, "rec( desc := \"", res.descriptions[i], "\",\n     data := ", res.data[i], " ),\n" );
od;
AppendTo( o, "];\n" );
CloseStream( o );
QUIT;
