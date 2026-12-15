# lift_timed.g (15 Dec 2026, 02:13 UTC, scratch): FS_LiftClosures of the package with a line per step (time, sizes),
# to find the slow step in the setup of the second class of order 6561 of p3.5988.  Changes no result.
FS39_LT_Line := function( t0, s )
    local st, l;
    st := InputTextFile( "/proc/self/status" ); l := ReadAll( st ); CloseStream( st );
    st := Filtered( SplitString( l, "\n" ), l -> StartsWith( l, "VmRSS" ) );
    Print( "#LT ", s, " (", Runtime() - t0, " ms, ", st, ")\n" );
end;
MakeReadWriteGlobal( "FS_LiftClosures" );
FS_LiftClosures := function( G, R, nat, Kbars, t )
    local p, Gbar, x, A, CA, tr, reps, aj, res, Kbar, OK, comps, Kc, rm, tc, j, y, K, t0, Ds, D, OD, Dt, N, C, nc, ny;
    t0 := Runtime();
    p := Order( t );
    Gbar := Image( nat );
    x := ImageElm( nat, t );
    A := PreImage( nat, Centralizer( Gbar, x ) );
    CA := Centralizer( A, t );
    tr := RightTransversal( A, ClosureGroup( CA, R ) );
    aj := List( tr, a -> a );
    reps := List( aj, a -> t^a );
    FS39_LT_Line( t0, Concatenation( "start: |G| = ", String( Size( G ) ), ", |R| = ", String( Size( R ) ), ", ", String( Length( Kbars ) ),
                  " Kbar of orders ", String( List( Kbars, Size ) ), ", ", String( Length( reps ) ), " conjugates t_j" ) );
    res := [];
    for Kbar in Kbars do
        if Size( Kbar ) = p then continue; fi;
        OK := PreImage( nat, Kbar );
        FS39_LT_Line( t0, Concatenation( "Kbar of order ", String( Size( Kbar ) ), " (", StructureDescription( Kbar ), "), |OK| = ", String( Size( OK ) ) ) );
        K := FS_ClosuresOverKbarDirect( OK, R, nat, Kbar, p, reps, aj, t );
        if K <> fail then Append( res, K ); FS39_LT_Line( t0, Concatenation( "direct: ", String( Length( K ) ), " closures" ) ); continue; fi;
        FS39_LT_Line( t0, "direct method not applicable" );
        Ds := Filtered( NormalSubgroups( Kbar ), X -> Size( X ) mod p <> 0 );
        D := Ds[ PositionMaximum( List( Ds, Size ) ) ];
        FS39_LT_Line( t0, Concatenation( "|O_p'(Kbar)| = ", String( Size( D ) ) ) );
        if Size( D ) = 1 then
            comps := ComplementClassesRepresentatives( OK, R );
            FS39_LT_Line( t0, Concatenation( "ComplementClassesRepresentatives( OK, R ): ", String( Length( comps ) ), " classes" ) );
        else
            OD := PreImage( nat, D );
            Dt := ComplementClassesRepresentatives( OD, R );
            FS39_LT_Line( t0, Concatenation( "complements of R in OD: ", String( Length( Dt ) ) ) );
            Dt := Dt[1];
            N := Normalizer( OK, Dt );
            C := Intersection( N, R );
            FS39_LT_Line( t0, Concatenation( "N = N_OK(Dt): |N| = ", String( Size( N ) ), ", |C| = ", String( Size( C ) ), ", C abelian ", String( IsAbelian( C ) ) ) );
            comps := ComplementClassesRepresentatives( N, C );
            FS39_LT_Line( t0, Concatenation( "ComplementClassesRepresentatives( N, C ): ", String( Length( comps ) ), " classes" ) );
        fi;
        nc := 0; ny := 0;
        for Kc in comps do
            nc := nc + 1;
            rm := RestrictedMapping( nat, Kc );
            tc := PreImagesRepresentative( rm, x );
            for j in [ 1 .. Length( reps ) ] do
                y := RepresentativeAction( R, tc, reps[j] );
                if y = fail then continue; fi;
                ny := ny + 1;
                K := ( Kc^y )^( aj[j]^-1 );
                if not t in K then Error( "FS_LiftClosures: t not in the lifted closure" ); fi;
                if FS_PPart( Size( K ), p ) = p and Size( NormalClosure( K, Group( t ) ) ) = Size( K ) then Add( res, K ); fi;
            od;
            if nc mod 100 = 0 then FS39_LT_Line( t0, Concatenation( String( nc ), " of ", String( Length( comps ) ), " complements, ", String( ny ), " conjugate" ) ); fi;
        od;
        FS39_LT_Line( t0, Concatenation( "done: ", String( nc ), " complements, ", String( ny ), " with a conjugate of t, ", String( Length( res ) ), " closures so far" ) );
    od;
    return res;
end;
MakeReadOnlyGlobal( "FS_LiftClosures" );
Print( "#I lift_timed.g read\n" );
