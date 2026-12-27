# an instrumented copy of FS_LiftClosures of FusionSystems 1.2.4 (diagnostics only)
MakeReadWriteGlobal( "FS_LiftClosures" ); UnbindGlobal( "FS_LiftClosures" );
BindGlobal( "FS_LiftClosures", function( G, R, nat, Kbars, t )
    local p, Gbar, x, A, CA, tr, reps, aj, res, Kbar, OK, comps, Kc, rm, tc, j, y, K, pr, t0, Ds, D, OD, Dt, N, C, ntests, nhit, tr2, cnt;
    t0 := Runtime();
    pr := function( arg ) Print( "#L ", Runtime() - t0, " ms, live ", GasmanStatistics().full.livekb, " kB: " ); CallFuncList( Print, arg ); Print( "\n" ); end;
    p := Order( t );
    Gbar := Image( nat );
    pr( "|G| = ", Size( G ), " |R| = ", Size( R ), " |Gbar| = ", Size( Gbar ), " Kbars ", List( Kbars, Size ) );
    x := ImageElm( nat, t );
    A := PreImage( nat, Centralizer( Gbar, x ) );
    CA := Centralizer( A, t );
    tr := RightTransversal( A, ClosureGroup( CA, R ) );
    aj := List( tr, a -> a );
    reps := List( aj, a -> t^a );
    pr( "|A| = ", Size( A ), " |CA| = ", Size( CA ), " ", Length( reps ), " reps" );
    res := [];
    for Kbar in Kbars do
        if Size( Kbar ) = p then continue; fi;
        OK := PreImage( nat, Kbar );
        Ds := Filtered( NormalSubgroups( Kbar ), X -> Size( X ) mod p <> 0 );
        D := Ds[ PositionMaximum( List( Ds, Size ) ) ];
        pr( "Kbar of order ", Size( Kbar ), ": |O_p'(Kbar)| = ", Size( D ) );
        if Size( D ) = 1 then
            comps := ComplementClassesRepresentatives( OK, R );
        else
            OD := PreImage( nat, D );
            Dt := ComplementClassesRepresentatives( OD, R );
            pr( "  ", Length( Dt ), " complements of R in the preimage of D" );
            Dt := Dt[1];
            N := Normalizer( OK, Dt );
            C := Intersection( N, R );
            pr( "  |N| = ", Size( N ), " |C| = ", Size( C ) );
            # direct count: the R-conjugates Dt^r (r in a transversal of C in R) normalized by reps[j]
            tr2 := RightTransversal( R, C );
            pr( "  |R : C| = ", Length( tr2 ), "; Kbar = O_p'(Kbar) <x>: ", Size( Kbar ) = Size( D ) * p );
            for j in [ 1 .. Length( reps ) ] do
                cnt := Number( tr2, r -> reps[j]^( r^-1 ) in N );
                pr( "    rep ", j, ": ", cnt, " conjugates of Dt normalized by t_j" );
            od;
            Error( "FS39_DIAG_STOP" );
        fi;
        pr( "  ", Length( comps ), " complements" );
        ntests := 0; nhit := 0;
        for Kc in comps do
            rm := RestrictedMapping( nat, Kc );
            tc := PreImagesRepresentative( rm, x );
            for j in [ 1 .. Length( reps ) ] do
                ntests := ntests + 1;
                y := RepresentativeAction( R, tc, reps[j] );
                if y = fail then continue; fi;
                nhit := nhit + 1;
                K := ( Kc^y )^( aj[j]^-1 );
                if FS_PPart( Size( K ), p ) = p and Size( NormalClosure( K, Group( t ) ) ) = Size( K ) then Add( res, K ); fi;
            od;
            if ntests mod 50 = 0 then pr( "    ", ntests, " tests, ", nhit, " conjugate, ", Length( res ), " closures" ); fi;
        od;
        pr( "  done: ", ntests, " tests, ", nhit, " conjugate, ", Length( res ), " closures so far" );
    od;
    return res;
end );
