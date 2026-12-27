# The r4c3 sample of README.md: FS39_RunUnit( 4, 3, PR_SEGS, ... ) with counters for autpgrp and, for PR_POINT = true,
# the point test inside FS38_ExtraEarlyOrderTest before the cheap-chain test.  Run with
#   gap -q -b -o 3g -l ";<repo>/gap" scripts/unit1a.g -c 'PR_POINT := true; PR_SEGS := [ [ 3666, 363, 402 ], [ 2840, 1, 40 ] ];
#       PR_OUT := "out";' validation/stage1a_points/r4c3_var.g
# counters for autpgrp, and (PR_POINT = true) the point test inside FS38_ExtraEarlyOrderTest, before the cheap chain
Read( FS39_Path( "validation/stage1a_points/pointfn.g" ) );
PR_Aut := rec( calls := 0, ms := 0 );
PR_AutOrig := AutomorphismGroupPGroup;
if IsReadOnlyGlobal( "AutomorphismGroupPGroup" ) then MakeReadWriteGlobal( "AutomorphismGroupPGroup" ); fi;
AutomorphismGroupPGroup := function( arg ) local t, r;
    t := Runtime(); r := CallFuncList( PR_AutOrig, arg );
    PR_Aut.calls := PR_Aut.calls + 1; PR_Aut.ms := PR_Aut.ms + Runtime() - t; return r; end;
PR_Early := FS38_ExtraEarlyOrderTest;
PR_PT := rec( calls := 0, rejected := 0, ms := 0 );
if PR_POINT then
    FS38_ExtraEarlyOrderTest := function( E, type ) local t, r;
        if Size( E ) > 729 then
            t := Runtime(); PR_PT.calls := PR_PT.calls + 1;
            r := PR_PointTest( E, FrattiniSubgroup( E ), type );
            PR_PT.ms := PR_PT.ms + Runtime() - t;
            if r then PR_PT.rejected := PR_PT.rejected + 1; return true; fi;
        fi;
        return PR_Early <> false and PR_Early( E, type );
    end;
fi;
PR_T0 := Runtime();
FS39_RunUnit( 4, 3, PR_SEGS, Concatenation( PR_OUT, ".txt" ), Concatenation( PR_OUT, "_codes.txt" ) );
FS39_AppendLine( Concatenation( PR_OUT, ".txt" ), Concatenation( "# total ms ", String( Runtime() - PR_T0 ) ) );
FS39_AppendLine( Concatenation( PR_OUT, ".txt" ), Concatenation( "# aut ", String( PR_Aut ), " PT ", String( PR_PT ), " pointfn ", String( PR_Counts ) ) );
FS39_AppendLine( Concatenation( PR_OUT, ".txt" ), Concatenation( "# timers ", String( FS38_Timers ) ) );
FS39_AppendLine( Concatenation( PR_OUT, ".txt" ), Concatenation( "# counts ", String( FS38_Counts ) ) );
QUIT;
