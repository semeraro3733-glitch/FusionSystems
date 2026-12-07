# Stage 1a profile on r4c3 (|P_2(S)| = 3) parents spread over the 670 units (2 December 2026): generation time per
# parent (FS39_ParentDescendants, the seeded generation of unit1a.g) and the Stage 1a timers on up to 20 descendants
plist := GRPS39_CLASS_MATRIX[4][3];
FS39_ProfR4c3 := function( ks, nmax )
    local k, x, t, desc, tg, n, i, S, res, t1, reasons, tot, totn;
    tot := rec(); totn := 0;
    for k in ks do
        x := plist[k];
        FS39_GenStats := rec( parents := 0, autcalls := 0, retries := 0, maxcalls := 0 );
        t := Runtime(); desc := FS39_ParentDescendants( x ); tg := Runtime() - t;
        n := Minimum( nmax, Length( desc ) );
        FS38_ResetTimers();
        reasons := [];
        t := Runtime();
        for i in [ 1 .. n ] do
            S := PcGroupCode( FS39_DescCode( desc[i] ), FS39_ORDER );
            res := FS38_Cheap( S );
            if res.status = "reject" then Add( reasons, res.reason ); else Add( reasons, "SURVIVE" ); fi;
        od;
        t1 := Runtime() - t;
        Print( "parent ", k, " (", x[1], "#", x[2], ", ", x[3], " descendants): generation ", tg, " ms (retries ", FS39_GenStats.retries, "), Stage 1a ", Int( t1 / n ), " ms per group on ", n, "\n" );
        Print( "   timers (ms per group): ", Filtered( List( RecNames( FS38_Timers ), nm -> [ nm, Int( FS38_Timers.( nm ) / n ) ] ), p -> p[2] > 0 ), "\n" );
        Print( "   outcomes: ", Collected( reasons ), "\n" );
    od;
end;
FS39_ProfR4c3( [ 306, 2121, 3623, 3757, 4448, 4891, 7256, 10663, 14530, 15151, 17087 ], 20 );
