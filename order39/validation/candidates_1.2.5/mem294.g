D := "<scratch>/mem294/";
FS39_MemFFB := FS_FusionSystemsForBorel;
FS39_MemN := 0;
MakeReadWriteGlobal( "FS_FusionSystemsForBorel" );
FS_FusionSystemsForBorel := function( arg )
    local r, t;
    FS39_MemN := FS39_MemN + 1;
    if FS39_MemN > 60 then return []; fi;
    t := Runtime();
    r := CallFuncList( FS39_MemFFB, arg );
    GASMAN( "collect" );
    Print( "#M Borel ", 166 + FS39_MemN, ": ", Runtime() - t, " ms, live ", GasmanStatistics().full.livekb, " kB\n" );
    return r;
end;
S := FS39_Group( "pc2fibre", 0, 294 );
FS39_Stage2( S, "pc2fibre.294 memory test", Concatenation( D, "log.txt" ), Concatenation( D, "ckpt.txt" ) );
