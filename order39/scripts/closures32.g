#############################################################################
##
##  closures32.g   The closures O^{3'}(A) of the automizer candidates A of a
##                 proto-essential subgroup P which is not abelian, with
##                 Out_S(P) elementary abelian of order 9 and Out(P) beyond
##                 the lattice bound (20 November 2026; used in Stage 2 when
##                 FS39_USE_CLOSURES32 is true, the default since 22 November
##                 2026, after the check on known.5: the same 32 systems as
##                 with the candidates of pclass2_a2.g,
##                 validation/closures32/results.txt).
##
##  The package enumerates the candidates A themselves (FS_RadicalCandidates:
##  the candidates of Gbar = Out(P)/O_3(Out(P)) lifted through O_3(Out(P))).
##  For P = 3^{1+2}_+ x 3^4, where Gbar = GL_2(3) x GL_4(3), there are 311
##  of them for a single class (2.A6 extended by 2-groups, r5c4.374659), and
##  the q9302 family has many such classes.  Every candidate is A = K Q with
##  K = O^{3'}(A) = <T^A> (T = Out_S(P) a Sylow 3-subgroup of A) and Q a
##  3'-subgroup of N(T) normalizing K (Frattini argument), and the Borel
##  method of the package forms the groups K Q from the closures K
##  (FS_CandidatesFromClosures, FS_MaxenoughClosureCandidates), as for the
##  t-closures of cyclic Out_S(P).  So it suffices to list the possible K up
##  to N_{Out(P)}(T)-conjugacy:
##   - the candidates Abar of Gbar (FS_CandidatesInGroup, complete),
##   - their closures Kbar = <Tbar^Abar> (the normal closure of Tbar in Abar),
##     up to N_Gbar(Tbar)-conjugacy,
##   - the complements K of R = O_3(Out(P)) in the preimage of Kbar which
##     contain T (O_3(K) = 1 forces K meet R = 1, and K R / R = Kbar), up to
##     N_{Out(P)}(T)-conjugacy, as in FS_RadicalCandidates (FusionSystems
##     1.2.9: the Sylow subgroup of the complement over Tbar).
##  K is a closure in the sense of FS_CandidatesFromClosures: K = <T^K> and T
##  is a Sylow 3-subgroup of K.  (If Abar has a strongly 3-embedded subgroup,
##  so has Kbar = O^{3'}(Abar), and conversely the groups K Q with a strongly
##  3-embedded subgroup are tested by the package.)
##
if not IsBound( FS39_USE_CLOSURES32 ) then FS39_USE_CLOSURES32 := true; fi;

FS39_Closures32 := function( S, P )
    local p, h, outd, Mbar, T, Tbar, R, nat, Gbar, Tb, Abars, Wb, Kbars, Abar, Kb, A, CA, tr, aj, reps,
          WM, lifted, OK, comps, Kc, TK, j, y, K, t0;
    if not ( IsBoundGlobal( "FS39_USE_CLOSURES32" ) and ValueGlobal( "FS39_USE_CLOSURES32" ) = true ) then return fail; fi;
    if IsAbelian( P ) then return fail; fi;
    t0 := Runtime();
    p := 3;
    h := FS_AutHandle( P );
    outd := FS_OutData( P );
    Mbar := outd.Mbar;
    T := FS_AutSubgroup( h, FS_AutomizerGenerators( S, P ) );
    Tbar := Image( outd.q, T );
    if Size( Tbar ) <> 9 or not IsElementaryAbelian( Tbar ) then return fail; fi;
    if Size( Mbar ) <= FS_Options.perfectBound or FS_LatticeFeasible( Mbar, p, 9 ) then return fail; fi;
    R := PCore( Mbar, p );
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
    Wb := Normalizer( Gbar, Tb );
    Kbars := [];
    for Abar in Abars do
        Kb := NormalClosure( Abar, Tb );
        if not ForAny( Kbars, L -> Size( L ) = Size( Kb ) and RepresentativeAction( Wb, L, Kb ) <> fail ) then Add( Kbars, Kb ); fi;
    od;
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
        for Kc in comps do
            TK := Intersection( Kc, PreImage( nat, Tb ) );
            if Size( TK ) <> 9 then Error( "closures32.g: no Sylow subgroup of the complement over Tbar" ); fi;
            for j in [ 1 .. Length( reps ) ] do
                y := RepresentativeAction( R, TK, reps[j] );
                if y = fail then continue; fi;
                K := ( Kc^y )^( aj[j]^-1 );
                if not IsSubset( K, Tbar ) then Error( "closures32.g: Tbar not in the lifted closure" ); fi;
                if not ForAny( lifted, L -> Size( L ) = Size( K ) and RepresentativeAction( WM, L, K ) <> fail ) then Add( lifted, K ); fi;
            od;
        od;
    od;
    Info( InfoFusionSystems, 1, "closures32.g: |P| = ", Size( P ), ", Out_S(P) = 3^2, |Out(P)/O_3(Out(P))| = ", Size( Gbar ), ": ", Length( Abars ),
          " candidates there, ", Length( Kbars ), " closures O^{3'} of orders ", List( Kbars, Size ), ", ", Length( lifted ), " closures in Out(P) (", Runtime() - t0, " ms)" );
    return rec( kind := "closures", closures := List( lifted, K -> PreImage( outd.q, K ) ), extra := [] );
end;
