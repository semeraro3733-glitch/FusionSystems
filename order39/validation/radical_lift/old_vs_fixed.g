# For a group S and its non-elementary-abelian candidates P of index >= 9 (Stage 1a), the automizer candidates
# of Out(P) by radical reduction with the lifting of FusionSystems <= 1.2.8 (SylowSubgroup of the complement) and
# with the fixed lifting of 1.2.9 (the Sylow subgroup over Tbar), compared up to N_{Out(P)}(Tbar)-conjugacy.
FS_RadicalLiftCompare := function( G, p, T )
    local R, nat, Gbar, Tbar, Abars, A, CA, tr, aj, reps, resOld, resNew, Abar, OK, comps, Kc, TK, TK2, j, y, K, W, upto;
    R := PCore( G, p );
    if Size( R ) = 1 then return fail; fi;
    nat := NaturalHomomorphismByNormalSubgroup( G, R );
    Gbar := Image( nat );
    Tbar := Image( nat, T );
    if Size( Tbar ) < Size( T ) then return rec( abars := 0, old := 0, new := 0 ); fi;
    Abars := FS_CandidatesInGroup( Gbar, p, Tbar, false, rec() );
    if Length( Abars ) = 0 then return rec( abars := 0, old := 0, new := 0 ); fi;
    A := PreImage( nat, Normalizer( Gbar, Tbar ) );
    CA := Normalizer( A, T );
    tr := RightTransversal( A, ClosureGroup( CA, R ) );
    aj := List( tr, a -> a );
    reps := List( aj, a -> T^a );
    resOld := []; resNew := [];
    for Abar in Abars do
        OK := PreImage( nat, Abar );
        comps := ComplementClassesRepresentatives( OK, R );
        for Kc in comps do
            for TK in [ SylowSubgroup( Kc, p ), Intersection( Kc, PreImage( nat, Tbar ) ) ] do
                for j in [ 1 .. Length( reps ) ] do
                    y := RepresentativeAction( R, TK, reps[j] );
                    if y = fail then continue; fi;
                    K := ( Kc^y )^( aj[j]^-1 );
                    if not IsSubset( K, T ) then Error( "T not in the lifted candidate" ); fi;
                    if IsIdenticalObj( TK, TK ) and Size( TK ) > 0 then fi;
                    if TK = Intersection( Kc, PreImage( nat, Tbar ) ) then
                        if not ForAny( resNew, X -> Size( X ) = Size( K ) and X = K ) then Add( resNew, K ); fi;
                    fi;
                    if TK = SylowSubgroup( Kc, p ) then
                        if not ForAny( resOld, X -> Size( X ) = Size( K ) and X = K ) then Add( resOld, K ); fi;
                    fi;
                od;
            od;
        od;
    od;
    W := Normalizer( G, T );
    upto := function( L ) local out, H; out := []; for H in L do if not ForAny( out, X -> Size( X ) = Size( H ) and RepresentativeAction( W, X, H ) <> fail ) then Add( out, H ); fi; od; return out; end;
    return rec( abars := Length( Abars ), old := Length( upto( resOld ) ), new := Length( upto( resNew ) ) );
end;
FS_RadicalAuditGroup := function( label, S )
    local cheap, c, P, h, outd, Mbar, T, Tbar, r, t, u;
    cheap := FS38_Cheap( S );
    if cheap.status <> "survive" then Print( "#A ", label, ": Stage 1a rejects\n" ); return; fi;
    for c in cheap.cands do
        P := c.E;
        if c.elab or c.index < 9 then continue; fi;
        t := Runtime();
        u := FS39_Stage2Candidates( S, P );
        if u <> fail then
            if IsRecord( u ) then
                Print( "#A ", label, ": |P| = ", Size( P ), " ", c.type, " abelian ", c.abelian, ": the 3^9 candidates function gives ", Length( u.closures ), " closures and ", Length( u.extra ), " extra\n" );
            else
                Print( "#A ", label, ": |P| = ", Size( P ), " ", c.type, " abelian ", c.abelian, ": the 3^9 candidates function gives ", Length( u ), " candidates\n" );
            fi;
            if ( IsList( u ) and Length( u ) = 0 ) or ( IsRecord( u ) and Length( u.closures ) + Length( u.extra ) = 0 ) then continue; fi;
        fi;
        if FS38_Stage2Candidates( S, P ) <> fail then Print( "#A ", label, ":   (also handled by the 3^8 candidates function)\n" ); fi;
        h := FS_AutHandle( P );
        outd := FS_OutData( P );
        Mbar := outd.Mbar;
        T := FS_AutSubgroup( h, FS_AutomizerGenerators( S, P ) );
        Tbar := Image( outd.q, T );
        if Size( Mbar ) <= FS_Options.perfectBound or FS_LatticeFeasible( Mbar, 3, Size( Tbar ) ) or ( IsCyclic( Tbar ) and Size( Tbar ) = 3 ) then
            Print( "#A ", label, ": |P| = ", Size( P ), " ", c.type, " abelian ", c.abelian, ": |Out(P)| = ", Size( Mbar ), ", not the radical path\n" ); continue;
        fi;
        r := FS_RadicalLiftCompare( Mbar, 3, Tbar );
        Print( "#A ", label, ": |P| = ", Size( P ), " ", c.type, " abelian ", c.abelian, ": |Out(P)| = ", Size( Mbar ), ", radical path: ", r, " (", Runtime() - t, " ms)",
               function() if r <> fail and r.old <> r.new then return "  DIFFERENT"; fi; return ""; end(), "\n" );
    od;
end;
