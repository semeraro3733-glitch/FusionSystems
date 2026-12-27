# Fine timers inside the chain, Frattini and Aut steps of FS38_Cheap (analysis copy of its loop,
# same tests in the same order; outcome per candidate recorded)
FS39_FineAcc := function()
    return rec( n := 0, t_norm := 0, t_type := 0, t_phi := 0, t_centric := 0, t_faith := 0, t_key := 0,
                t_idg := 0, t_charlist := 0, t_pairs := 0, t_kernel := 0, t_extra := 0, t_aut := 0, t_rad := 0,
                n_type := 0, n_phi := 0, n_centric := 0, n_faith := 0, n_class := 0, n_cached := 0, n_cacherej := 0,
                n_chain := 0, n_chainrej := 0, n_extrarej := 0, n_aut := 0, n_autrej := 0, n_kept := 0,
                sizes_chain := [], idx_chain := [], lens := [] );
end;
FS39_Fine := function( S, acc )
    local cands, seenkeys, pcgsS, E, N, idx, type, q, Q, Phi, key, g, t, charsE, pairs, C, asize, idE, a, rt, elab;
    if Index( S, Centre( S ) ) <= 9 then return; fi;
    acc.n := acc.n + 1;
    cands := FS38_Candidates( S );
    seenkeys := []; pcgsS := Pcgs( S );
    for E in cands do
        if Size( E ) <= 3 or IsCyclic( E ) then continue; fi;
        elab := IsElementaryAbelian( E );
        t := Runtime(); N := Normalizer( S, E ); acc.t_norm := acc.t_norm + Runtime() - t;
        if N = E then continue; fi;
        t := Runtime();
        idx := Index( N, E );
        if idx = 3 then type := "C3"; Q := fail; else q := NaturalHomomorphismByNormalSubgroup( N, E ); Q := Image( q ); type := FS38_SylowType( Q ); fi;
        acc.t_type := acc.t_type + Runtime() - t;
        if type = fail then continue; fi;
        acc.n_type := acc.n_type + 1;
        t := Runtime(); Phi := FrattiniSubgroup( E ); acc.t_phi := acc.t_phi + Runtime() - t;
        if Index( E, Phi ) < idx^2 then continue; fi;
        acc.n_phi := acc.n_phi + 1;
        t := Runtime(); C := Centralizer( S, E ); acc.t_centric := acc.t_centric + Runtime() - t;
        if not IsSubset( E, C ) then continue; fi;
        acc.n_centric := acc.n_centric + 1;
        if not elab then
            t := Runtime(); C := FS38_FaithfulOnFrattiniQuotient( N, E, Phi ); acc.t_faith := acc.t_faith + Runtime() - t;
            if not C then continue; fi;
        fi;
        acc.n_faith := acc.n_faith + 1;
        t := Runtime();
        key := FS38_SubgroupKey( pcgsS, E );
        if key in seenkeys then acc.t_key := acc.t_key + Runtime() - t; continue; fi;
        for g in RightTransversal( S, N ) do AddSet( seenkeys, FS38_SubgroupKey( pcgsS, ConjugateSubgroup( E, g ) ) ); od;
        acc.t_key := acc.t_key + Runtime() - t;
        acc.n_class := acc.n_class + 1;
        if elab then continue; fi;      # the table tests (not timed here)
        asize := fail;
        if Size( E ) <= 729 then
            t := Runtime();
            idE := IdGroup( E );
            key := Concatenation( "g", String( idE[1] ), "_", String( idE[2] ) );
            acc.t_idg := acc.t_idg + Runtime() - t;
            if IsBound( FS38_AutSizeCache.( key ) ) then
                acc.n_cached := acc.n_cached + 1;
                asize := FS38_AutSizeCache.( key );
                if asize = 3^LogInt( asize, 3 ) or asize mod FS38_RequiredDivisor( type ) <> 0 then acc.n_cacherej := acc.n_cacherej + 1; continue; fi;
            fi;
        fi;
        acc.n_chain := acc.n_chain + 1;
        Add( acc.sizes_chain, LogInt( Size( E ), 3 ) ); Add( acc.idx_chain, idx );
        t := Runtime(); charsE := FS38_CharList( E ); acc.t_charlist := acc.t_charlist + Runtime() - t;
        Add( acc.lens, Length( charsE ) );
        t := Runtime(); pairs := FS38_CoveringPairs( E, charsE ); acc.t_pairs := acc.t_pairs + Runtime() - t;
        t := Runtime(); C := FS38_StabilityKernel( N, pairs, E ); acc.t_kernel := acc.t_kernel + Runtime() - t;
        if not IsSubset( E, C ) then acc.n_chainrej := acc.n_chainrej + 1; continue; fi;
        if FS38_ExtraRadicalTest <> false then
            t := Runtime(); C := FS38_ExtraRadicalTest( N, E, charsE ); acc.t_extra := acc.t_extra + Runtime() - t;
            if C then acc.n_extrarej := acc.n_extrarej + 1; continue; fi;
        fi;
        acc.n_aut := acc.n_aut + 1;
        t := Runtime();
        a := fail;
        if asize = fail then a := AutomorphismGroupPGroup( E ); asize := a.size; fi;
        acc.t_aut := acc.t_aut + Runtime() - t;
        if asize = 3^LogInt( asize, 3 ) or asize mod FS38_RequiredDivisor( type ) <> 0 then acc.n_autrej := acc.n_autrej + 1; continue; fi;
        t := Runtime();
        if a = fail then a := AutomorphismGroupPGroup( E ); fi;
        rt := FS38_RadicalTestGL( E, N, Phi, a );
        acc.t_rad := acc.t_rad + Runtime() - t;
        if not rt[1] then continue; fi;
        if type <> "C3" and not IsCyclic( Q ) and IsSolvableGroup( rt[2] ) then continue; fi;
        acc.n_kept := acc.n_kept + 1;
    od;
end;
out := FS39_PROF_OUT; PrintTo( out, "" );
for p in FS39_PROF_PICKS do
    x := GRPS39_CLASS_MATRIX[ p[2] ][ p[3] ][ p[4] ];
    desc := FS39_ParentDescendants( x );
    rng := [ p[5] .. Minimum( p[5] + p[6] - 1, Length( desc ) ) ];
    acc := FS39_FineAcc();
    t0 := Runtime();
    for i in rng do FS39_Fine( desc[i], acc ); od;
    t0 := Runtime() - t0;
    AppendTo( out, "r", p[2], "c", p[3], " u", p[1], " parent ", p[4], " descendants ", rng[1], "-", rng[Length(rng)], ": ", Int( t0 / Length( rng ) ), " ms per group (this loop)\n" );
    for nm in RecNames( acc ) do
        if nm in [ "sizes_chain", "idx_chain", "lens" ] then AppendTo( out, "  ", nm, " ", Collected( acc.( nm ) ), "\n" );
        elif Length( nm ) >= 2 and nm{[1..2]} = "t_" then AppendTo( out, "  ", nm, " ", Int( acc.( nm ) / Length( rng ) ), " ms/group\n" );
        else AppendTo( out, "  ", nm, " ", Int( 10 * acc.( nm ) / Length( rng ) ) / 10.0, " per group\n" ); fi;
    od;
od;
QUIT;
