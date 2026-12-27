# Borel subgroup 167 of pc2fibre.294 with InfoLevel 2 (diagnostics): the checkpoint holds Borel subgroups 1..166
P := "<scratch>/b167/";
FS39_B167FFB := FS_FusionSystemsForBorel;
FS39_B167N := 0;
MakeReadWriteGlobal( "FS_FusionSystemsForBorel" );
FS_FusionSystemsForBorel := function( arg )
    local r;
    FS39_B167N := FS39_B167N + 1;
    if FS39_B167N > 1 then return []; fi;
    SetInfoLevel( InfoFusionSystems, 3 );
    Print( "#B start, live ", GasmanStatistics().full.livekb, " kB\n" );
    r := CallFuncList( FS39_B167FFB, arg );
    Print( "#B end, live ", GasmanStatistics().full.livekb, " kB\n" );
    SetInfoLevel( InfoFusionSystems, 1 );
    return r;
end;
S := FS39_Group( "pc2fibre", 0, 294 );
FS39_Stage2( S, "pc2fibre.294 Borel 167 (diagnostics)", Concatenation( P, "log.txt" ), Concatenation( P, "ckpt.txt" ) );
