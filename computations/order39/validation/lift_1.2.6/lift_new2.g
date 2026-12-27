# FS_LiftClosures with the direct method for closures Kbar = O_p'(Kbar) <x> (test version, 20 November 2026),
# and a harness comparing it with the installed version (1.2.4) on every call
FS_LiftClosuresDirect := function( G, R, nat, Kbars, t )
    local p, Gbar, x, A, CA, tr, reps, aj, res, Kbar, OK, comps, Kc, rm, tc, j, y, K, Ds, D, OD, Dt, N, C, trRC, r;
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
        Ds := Filtered( NormalSubgroups( Kbar ), X -> Size( X ) mod p <> 0 );
        D := Ds[ PositionMaximum( List( Ds, Size ) ) ];
        if Size( D ) > 1 and Size( Kbar ) = Size( D ) * p then
            OD := PreImage( nat, D );
            Dt := ComplementClassesRepresentatives( OD, R );
            if Length( Dt ) <> 1 then Error( "complements of R in the preimage of O_p'(Kbar) not conjugate" ); fi;
            Dt := Dt[1];
            N := Normalizer( OK, Dt );
            C := Intersection( N, R );
            if Size( N ) / Size( C ) <> Size( Kbar ) then Error( "|N_OK(D) : C_R(D)| <> |Kbar|" ); fi;
            if Index( R, C ) * Length( reps ) <= FS_LIFT_DIRECT_BOUND then
                trRC := RightTransversal( R, C );
                for j in [ 1 .. Length( reps ) ] do
                    for r in trRC do
                        if not reps[j]^( r^-1 ) in N then continue; fi;
                        K := ( ClosureGroup( Dt^r, reps[j] ) )^( aj[j]^-1 );
                        if not t in K then Error( "t not in the lifted closure" ); fi;
                        if FS_PPart( Size( K ), p ) = p and Size( NormalClosure( K, Group( t ) ) ) = Size( K ) then Add( res, K ); fi;
                    od;
                od;
                continue;
            fi;
            comps := ComplementClassesRepresentatives( N, C );
        else
            comps := FS_ComplementsThroughPPrimeCore( OK, R, nat, Kbar, p );
        fi;
        for Kc in comps do
            rm := RestrictedMapping( nat, Kc );
            tc := PreImagesRepresentative( rm, x );
            for j in [ 1 .. Length( reps ) ] do
                y := RepresentativeAction( R, tc, reps[j] );
                if y = fail then continue; fi;
                K := ( Kc^y )^( aj[j]^-1 );
                if not t in K then Error( "t not in the lifted closure" ); fi;
                if FS_PPart( Size( K ), p ) = p and Size( NormalClosure( K, Group( t ) ) ) = Size( K ) then Add( res, K ); fi;
            od;
        od;
    od;
    return res;
end;
if not IsBound( FS_LIFT_DIRECT_BOUND ) then FS_LIFT_DIRECT_BOUND := 10^8; fi;
if not IsBound( FS_LIFT_COMPARE ) then FS_LIFT_COMPARE := false; fi;
FS_LiftInstalled := FS_LiftClosures;
MakeReadWriteGlobal( "FS_LiftClosures" ); UnbindGlobal( "FS_LiftClosures" );
FS_LIFT_STATS := rec( calls := 0, mismatches := 0, oldms := 0, newms := 0 );
BindGlobal( "FS_LiftClosures", function( G, R, nat, Kbars, t )
    local rnew, rold, C, a, b, t1, ok;
    FS_LIFT_STATS.calls := FS_LIFT_STATS.calls + 1;
    t1 := Runtime();
    rnew := FS_LiftClosuresDirect( G, R, nat, Kbars, t );
    FS_LIFT_STATS.newms := FS_LIFT_STATS.newms + Runtime() - t1;
    if FS_LIFT_COMPARE then
        t1 := Runtime();
        rold := FS_LiftInstalled( G, R, nat, Kbars, t );
        FS_LIFT_STATS.oldms := FS_LIFT_STATS.oldms + Runtime() - t1;
        C := Centralizer( G, t );
        a := FS_DedupConjugates( Concatenation( [ Group( t ) ], rnew ), C );
        b := FS_DedupConjugates( Concatenation( [ Group( t ) ], rold ), C );
        ok := Length( a ) = Length( b ) and ForAll( a, K -> ForAny( b, L -> Size( K ) = Size( L ) and RepresentativeAction( C, K, L ) <> fail ) );
        if not ok then FS_LIFT_STATS.mismatches := FS_LIFT_STATS.mismatches + 1; Print( "#LIFT MISMATCH: ", Length( a ), " new vs ", Length( b ), " old\n" ); fi;
    fi;
    return rnew;
end );
