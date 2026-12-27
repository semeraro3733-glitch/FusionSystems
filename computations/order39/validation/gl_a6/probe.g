# For each group of JOBS (a list of [ family, index ]; family "o38" = SmallGroup(3^8, index), otherwise the 3^9
# family name for FS39_Group), the elementary abelian Stage 1a candidates E of rank 5 or 6 with N_S(E)/E = 3^2
# and the row of the GL_n(3) table of their T = Aut_S(E).  Rows that grew by the A6 correction (14 Dec 2026):
# GL_5: 3, 4; GL_6: 5, 7, 8, 9, 10.  Prints "#R family index [ n, row, affected ] ..." per group.
#   run: gap -q -b -o 4g -l ";/home/user/fusionsystems/order39/../gap" -c 'JOBS := [...];' validation/gl_a6/probe.g
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../order39/scripts/stage2.g" ) );
AFF := [ , , , , [ 3, 4 ], [ 5, 7, 8, 9, 10 ] ];
ProbeRow := function( S, E )
    local n, N, Tmat, k, r;
    n := RankPGroup( E );
    N := Normalizer( S, E );
    if Index( N, E ) <> 9 or not IsElementaryAbelian( N / E ) then return fail; fi;
    Tmat := FS38_AutSMatrices( S, E, N );
    if Size( Tmat ) <> 9 then return [ n, "T not faithful" ]; fi;
    for k in [ 1 .. Length( FS38_GLTables[n] ) ] do
        r := FS38_GLTables[n][k];
        if not IsList( r.cands ) or Size( r.T ) <> 9 then continue; fi;
        if FS38_ModuleConjugator( r.Tmats, GeneratorsOfGroup( Tmat ) ) <> fail then return [ n, k, k in AFF[n] ]; fi;
    od;
    return [ n, "no row" ];
end;
for job in JOBS do
    t := Runtime();
    if job[1] = "o38" then S := SmallGroup( 3^8, job[2] );
    elif job[1] = "r3c3" then S := FS39_Group( 3, 3, job[2] );
    else S := FS39_Group( job[1], 0, job[2] ); fi;
    cheap := FS38_Cheap( S );
    res := [];
    for c in cheap.cands do
        Ec := SubgroupNC( S, GeneratorsOfGroup( c.E ) );
        if IsElementaryAbelian( Ec ) and Size( Ec ) in [ 3^5, 3^6 ] then
            x := ProbeRow( S, Ec );
            if x <> fail then Add( res, x ); fi;
        fi;
    od;
    Print( "#R ", job[1], " ", job[2], " ", res, " (", Runtime() - t, " ms)\n" );
od;
Print( "#DONE\n" );
QUIT;
