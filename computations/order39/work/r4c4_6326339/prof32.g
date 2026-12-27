# Profile of FS39_Closures32 on the class P = 3^{1+2}_+ x 3^4 of r4c4.6326339 (1 December 2026; to be run if the
# Stage 2 rerun of 06:59 UTC times out): the same steps as scripts/closures32.g with a timing line after each.
SetPrintFormattingStatus( "*stdout*", false );
FS39_Closures32Prof := function( S, P )
    local p, h, outd, Mbar, T, Tbar, R, nat, Gbar, Tb, Abars, Wb, Kbars, Abar, Kb, A, CA, tr, aj, reps,
          WM, lifted, OK, comps, Kc, TK, j, y, K, t0;
        if IsAbelian( P ) then return fail; fi;
    t0 := Runtime();
    p := 3;
    h := FS_AutHandle( P );
    outd := FS_OutData( P );
    Print( "#P ", "Out(P) of order ", Size( outd.Mbar ), " (", Runtime() - t0, " ms)\n" );
    Mbar := outd.Mbar;
    T := FS_AutSubgroup( h, FS_AutomizerGenerators( S, P ) );
    Tbar := Image( outd.q, T );
    if Size( Tbar ) <> 9 or not IsElementaryAbelian( Tbar ) then return fail; fi;
    if Size( Mbar ) <= FS_Options.perfectBound or FS_LatticeFeasible( Mbar, p, 9 ) then return fail; fi;
    R := PCore( Mbar, p );
    Print( "#P ", "|R| = ", Size( R ), " (", Runtime() - t0, " ms)\n" );
    if Size( R ) = 1 then return fail; fi;
    nat := NaturalHomomorphismByNormalSubgroup( Mbar, R );
    Gbar := Image( nat );
    Tb := Image( nat, Tbar );
    if Size( Tb ) < 9 then
        Info( InfoFusionSystems, 1, "closures32.g: Out_S(P) meets O_3(Out(P)): no automizer candidate" );
        return rec( kind := "closures", closures := [], extra := [] );
    fi;
    FS_Diagnostics.incomplete := FS_Diagnostics.incomplete;      # (FS_CandidatesInGroup sets it if incomplete)
    Abars := FS_CandidatesInGroup( Gbar, p, Tb, false, rec() );
    Print( "#P ", Length( Abars ), " candidates in Gbar of order ", Size( Gbar ), " (", Runtime() - t0, " ms)\n" );
    Wb := Normalizer( Gbar, Tb );
    Kbars := [];
    for Abar in Abars do
        Kb := NormalClosure( Abar, Tb );
        if not ForAny( Kbars, L -> Size( L ) = Size( Kb ) and RepresentativeAction( Wb, L, Kb ) <> fail ) then Add( Kbars, Kb ); fi;
    od;
    Print( "#P ", Length( Kbars ), " closures Kbar of orders ", List( Kbars, Size ), " (", Runtime() - t0, " ms)\n" );
    # the lifts of Tb up to R-conjugacy among the conjugates of Tbar under the preimage of N_Gbar(Tb)
    A := PreImage( nat, Wb );
    CA := Normalizer( A, Tbar );
    tr := RightTransversal( A, ClosureGroup( CA, R ) );
    aj := List( tr, a -> a );
    reps := List( aj, a -> Tbar^a );
    WM := Normalizer( Mbar, Tbar );
    lifted := [];
    for Kb in Kbars do
        OK := PreImage( nat, Kb );
        comps := ComplementClassesRepresentatives( OK, R );
        Print( "#P Kbar of order ", Size( Kb ), ": ", Length( comps ), " complement classes, ", Length( reps ), " reps (", Runtime() - t0, " ms)\n" );
        for Kc in comps do
            TK := Intersection( Kc, PreImage( nat, Tb ) );
            if Size( TK ) <> 9 then Error( "closures32.g: no Sylow subgroup of the complement over Tbar" ); fi;
            for j in [ 1 .. Length( reps ) ] do
                y := RepresentativeAction( R, TK, reps[j] );
                if y = fail then continue; fi;
                K := ( Kc^y )^( aj[j]^-1 );
                if not IsSubset( K, Tbar ) then Error( "closures32.g: Tbar not in the lifted closure" ); fi;
                if not ForAny( lifted, L -> Size( L ) = Size( K ) and RepresentativeAction( WM, L, K ) <> fail ) then Add( lifted, K ); fi;
                Print( "#P   lifted so far ", Length( lifted ), " (", Runtime() - t0, " ms)\n" );
            od;
        od;
    od;
    Info( InfoFusionSystems, 1, "closures32.g: |P| = ", Size( P ), ", Out_S(P) = 3^2, |Out(P)/O_3(Out(P))| = ", Size( Gbar ), ": ", Length( Abars ),
          " candidates there, ", Length( Kbars ), " closures O^{3'} of orders ", List( Kbars, Size ), ", ", Length( lifted ), " closures in Out(P) (", Runtime() - t0, " ms)" );
    return rec( kind := "closures", closures := List( lifted, K -> PreImage( outd.q, K ) ), extra := [] );
end;
S := PcGroupCode( 907279851954808665498987318711764616555833127880668451233480056372774557859595, 3^9 );
r := FS38_Cheap( S );
P := First( r.cands, c -> Size( c.E ) = 2187 ).E;
res := FS39_Closures32Prof( S, P );
Print( "#P result: ", Length( res.closures ), " closures\n" );
QUIT;
