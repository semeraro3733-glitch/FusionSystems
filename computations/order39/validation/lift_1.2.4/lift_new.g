# FS_LiftClosures through the p'-core of the closure (test version, 19 November 2026), and a harness
# comparing it with the package version on every call
FS_ComplementsThroughPPrimeCore := function( OK, R, nat, Kbar, p )
    local Ds, D, OD, Dt, N, C, comps;
    Ds := Filtered( NormalSubgroups( Kbar ), X -> Size( X ) mod p <> 0 );
    D := Ds[ PositionMaximum( List( Ds, Size ) ) ];
    if Size( D ) = 1 then return ComplementClassesRepresentatives( OK, R ); fi;
    OD := PreImage( nat, D );
    Dt := ComplementClassesRepresentatives( OD, R );
    if Length( Dt ) <> 1 then Error( "FS_ComplementsThroughPPrimeCore: complements of R in the preimage of O_p'(Kbar) not conjugate" ); fi;
    Dt := Dt[1];
    N := Normalizer( OK, Dt );
    C := Intersection( N, R );
    if Size( N ) / Size( C ) <> Size( Kbar ) then Error( "FS_ComplementsThroughPPrimeCore: |N_OK(D)/C_R(D)| <> |Kbar|" ); fi;
    comps := ComplementClassesRepresentatives( N, C );
    return comps;
end;
FS_LiftClosuresNew := function( G, R, nat, Kbars, t )
    local p, Gbar, x, A, CA, tr, reps, aj, res, Kbar, OK, comps, Kc, rm, tc, j, y, K;
    p := Order( t );
    Gbar := Image( nat );
    x := ImageElm( nat, t );
    A := PreImage( nat, Centralizer( Gbar, x ) );
    CA := Centralizer( A, t );
    tr := RightTransversal( A, ClosureGroup( CA, R ) );
    aj := List( tr, a -> a );
    reps := List( aj, a -> t^a );
    res := [];
    for Kbar in Kbars do
        if Size( Kbar ) = p then continue; fi;
        OK := PreImage( nat, Kbar );
        comps := FS_ComplementsThroughPPrimeCore( OK, R, nat, Kbar, p );
        for Kc in comps do
            rm := RestrictedMapping( nat, Kc );
            tc := PreImagesRepresentative( rm, x );
            for j in [ 1 .. Length( reps ) ] do
                y := RepresentativeAction( R, tc, reps[j] );
                if y = fail then continue; fi;
                K := ( Kc^y )^( aj[j]^-1 );
                if not t in K then Error( "FS_LiftClosures: t not in the lifted closure" ); fi;
                if FS_PPart( Size( K ), p ) = p and Size( NormalClosure( K, Group( t ) ) ) = Size( K ) then Add( res, K ); fi;
            od;
        od;
    od;
    return res;
end;
if not IsBound( FS_LIFT_COMPARE ) then FS_LIFT_COMPARE := false; fi;
FS_LiftOld := FS_LiftClosures;
MakeReadWriteGlobal( "FS_LiftClosures" ); UnbindGlobal( "FS_LiftClosures" );
FS_LIFT_STATS := rec( calls := 0, mismatches := 0, oldms := 0, newms := 0 );
BindGlobal( "FS_LiftClosures", function( G, R, nat, Kbars, t )
    local rnew, rold, C, a, b, t1, ok;
    FS_LIFT_STATS.calls := FS_LIFT_STATS.calls + 1;
    t1 := Runtime();
    rnew := FS_LiftClosuresNew( G, R, nat, Kbars, t );
    FS_LIFT_STATS.newms := FS_LIFT_STATS.newms + Runtime() - t1;
    if FS_LIFT_COMPARE then
        t1 := Runtime();
        rold := FS_LiftOld( G, R, nat, Kbars, t );
        FS_LIFT_STATS.oldms := FS_LIFT_STATS.oldms + Runtime() - t1;
        C := Centralizer( G, t );
        a := FS_DedupConjugates( Concatenation( [ Group( t ) ], rnew ), C );
        b := FS_DedupConjugates( Concatenation( [ Group( t ) ], rold ), C );
        ok := Length( a ) = Length( b ) and ForAll( a, K -> ForAny( b, L -> Size( K ) = Size( L ) and RepresentativeAction( C, K, L ) <> fail ) );
        if not ok then FS_LIFT_STATS.mismatches := FS_LIFT_STATS.mismatches + 1; Print( "#LIFT MISMATCH: ", Length( a ), " new vs ", Length( b ), " old\n" ); fi;
    fi;
    return rnew;
end );
