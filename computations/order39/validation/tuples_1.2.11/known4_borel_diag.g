FS_FusionSystemsForBorel := function( S, borel, proto, classcands, opts )
    local p, F0, hS, cplGens, clact, cperms, bcl, nrmgens, Pess, Pinv, Plabel, Pidx, i, j, k, pos, P, cand, candsrc, candmax, order, changed, maxenough, N, hP, hQ, theta,
          A0, Nrm, nrmauts, perms, perm, a, img, Pi, subsets, D, results, Ess, lists, stabgens, alpha, sig, act,
          tuples, nt, idx, t, orbrep, uf, find, union, tup, imgtup, c, s, Aimg, F, essauts, r, kept, iso, t0, total, nsat,
          prod, ok, SdS, deferred, progress, bound, over, L, restr, X, auts, alltup, radix, ntest, t1, t2, t3, t4, t5, pp, ot, krec;
    krec := rec( nout := Size( borel.model ), subsets := [], times := [], ncand := fail );
    FS39K_BOREL := FS39K_BOREL + 1; Add( FS39K_ALL, krec );
    p := PrimePGroup( S );
    hS := FS_AutHandle( S );
    FS_RealizeBorel( borel );
    F0 := FusionSystem( S, borel.gens, [], [] );
    # borel.model is a complement to Inn(S) in Aut_F(S): it is used as the
    # complement of F0 and of every system built below (FS_ComplementData
    # would compute a Hall subgroup of Aut_F(S) for each of them)
    F0!.cpl := FS_ComplementDataOfBorel( S, borel );
    if p >= 5 and Size( borel.model ) = 1 and opts.pPerfect then
        Info( InfoFusionSystems, 1, "Borel with Aut_F(S) = Inn(S) skipped (p >= 5, O^p(F) < F)" );
        return [];
    fi;
    # C-invariance is tested on the generators of the complement C (its
    # elements are formed only where they are needed)
    cplGens := FS_ComplementData( F0 ).gens;
    # B-classes of the proto-essential S-classes; for a large complement C
    # the orbits of C on the S-classes (FS_ProtoClassAction), bcl[i] being
    # the B-class of proto.sreps[i]
    Pess := []; Pinv := []; Plabel := []; Pidx := [];
    clact := fail; bcl := fail;
    if Size( FS_ComplementData( F0 ).model ) >= FS_Options.classActionBound then
        clact := FS_ProtoClassAction( S, proto );
    fi;
    if clact <> fail then
        cperms := Group( FS_ComplementClassPerms( F0, clact ), () );
        bcl := List( proto.sreps, P -> 0 );
    fi;
    for i in [ 1 .. Length( proto.sreps ) ] do
        P := proto.sreps[i];
        if bcl <> fail then
            if bcl[i] <> 0 then continue; fi;
            for k in Orbit( cperms, i ) do bcl[k] := Length( Pess ) + 1; od;
        elif FS_BClassPosition( F0, Pess, Pinv, P ) <> fail then
            continue;
        fi;
        Add( Pess, P ); Add( Pinv, FS_SubgroupInvariants( S, P ) ); Add( Plabel, proto.label[i] ); Add( Pidx, i );
    od;
    Info( InfoFusionSystems, 1, "Borel with |Out_F(S)| = ", Size( borel.model ), ": ", Length( Pess ),
          " B-classes of proto-essential subgroups of orders ", List( Pess, Size ) );
    if opts.pPerfect then
        SdS := FS_CommutatorWithAutomorphisms( S, Concatenation( FS_InnerAutGenerators( S ), borel.gens ) );
        if Size( ClosureGroup( SdS, Concatenation( List( Pess, GeneratorsOfGroup ) ) ) ) < Size( S ) then
            Info( InfoFusionSystems, 1, "  focal subgroup cannot be S: Borel skipped" );
            return [];
        fi;
    fi;
    # transport the class candidates to the B-class representatives
    cand := []; candsrc := []; candmax := [];
    for j in [ 1 .. Length( Pess ) ] do
        candsrc[j] := FS_TransportedCandidates( proto, classcands, Pidx[j] );
        cand[j] := fail; candmax[j] := fail;
    od;
    # Borel compatible candidates, iterated until stable (the set of live
    # proto-essentials determines the "maxenough" condition)
    changed := true;
    # the proto-essentials in increasing order of the number of candidates
    order := ShallowCopy( [ 1 .. Length( Pess ) ] );
    SortBy( order, j -> FS_CandCount( candsrc[j] ) );
    deferred := false; progress := true;
    while changed or ( deferred and progress ) do
        changed := false; deferred := false; progress := false;
        for j in order do
            if cand[j] <> fail and Length( cand[j] ) = 0 then continue; fi;
            # with O_p(F) = 1 a proto-essential which is normal in B cannot be
            # the only essential subgroup
            if opts.OpTriv and cand[j] = fail and IsNormal( S, Pess[j] )
               and ForAll( cplGens, c -> ImagesSet( c, Pess[j] ) = Pess[j] )
               and ForAll( [ 1 .. Length( Pess ) ], k -> k = j or ( cand[k] <> fail and Length( cand[k] ) = 0 ) ) then
                cand[j] := []; candmax[j] := fail;
                Info( InfoFusionSystems, 2, "  proto-essential of order ", Size( Pess[j] ), " skipped (normal, O_p(F) = 1)" );
                continue;
            fi;
            N := Normalizer( S, Pess[j] );
            maxenough := true;
            for k in [ 1 .. Length( Pess ) ] do
                if cand[k] <> fail and Length( cand[k] ) = 0 then continue; fi;
                if Size( Pess[k] ) < Size( N ) then continue; fi;
                for c in FS_ComplementElements( F0 ) do
                    if FS_IsConjugateInto( S, ImagesSet( c, N ), Pess[k] ) then maxenough := false; break; fi;
                od;
                if not maxenough then break; fi;
            od;
            if cand[j] <> fail and candmax[j] = maxenough then continue; fi;
            # closure data and N = N_S(P) inside another proto-essential P':
            # by the extension axiom N_{Aut_F(P)}(T) lies in the restriction
            # to P of N_{Aut_F(N)}(P).  If every such P' is N itself, then
            # Aut_F(N) is a candidate of P' or Aut_B(N), so wait for the
            # candidates of P' and pass them; otherwise (an overgroup larger
            # than N, through which Aut_F(N) can receive further
            # automorphisms, or a B-conjugate of N other than N) Aut_F(N) is
            # the automizer of N in the subsystem generated by Aut_F(S) and
            # the essential subgroups of order >= |N| (Alperin)
            bound := fail;
            if not maxenough and IsRecord( candsrc[j] ) and IsBound( candsrc[j].kind ) and candsrc[j].kind = "closures" then
                over := [];
                for k in [ 1 .. Length( Pess ) ] do
                    if k = j or ( cand[k] <> fail and Length( cand[k] ) = 0 ) then continue; fi;
                    if Size( Pess[k] ) < Size( N ) then continue; fi;
                    if ForAny( FS_ComplementElements( F0 ), c -> FS_IsConjugateInto( S, ImagesSet( c, N ), Pess[k] ) ) then Add( over, k ); fi;
                od;
                # (the overgroups are larger than P, so waiting cannot cycle; once
                # their candidates are known, those without candidates drop out)
                if ForAny( over, k -> cand[k] = fail ) then deferred := true; continue; fi;
                if ForAll( over, k -> Pess[k] = N ) then
                    bound := rec( kind := "overgroups", list := List( over, k -> rec( P := Pess[k], cands := cand[k] ) ) );
                else
                    # Aut_F(N) from the automizers of the essential subgroups of
                    # order >= |N| (FS_SubsystemRestrictions), else Aut_F(N) <= Aut(N)
                    L := Filtered( [ 1 .. Length( Pess ) ], k -> k <> j and Size( Pess[k] ) >= Size( N )
                                   and not ( cand[k] <> fail and Length( cand[k] ) = 0 ) );
                    if ForAny( L, k -> cand[k] = fail ) then deferred := true; continue; fi;
                    if not IsBound( FS_Diagnostics.normaliserBounds ) then FS_Diagnostics.normaliserBounds := 0; fi;
                    FS_Diagnostics.normaliserBounds := FS_Diagnostics.normaliserBounds + 1;
                    Info( InfoFusionSystems, 2, "  proto-essential of order ", Size( Pess[j] ), ": overgroups of orders ",
                          List( over, k -> Size( Pess[k] ) ), " of N_S(P) of order ", Size( N ), ", bound from the subsystems" );
                    restr := FS_SubsystemRestrictions( S, borel, Pess[j], N, Pess{ L }, cand{ L } );
                    if restr = fail then
                        bound := rec( kind := "normaliser", N := N );
                    else
                        bound := rec( kind := "restrictions", restr := restr );
                    fi;
                fi;
            fi;
            if bound = fail and IsRecord( candsrc[j] ) and IsBound( candsrc[j].kind ) and candsrc[j].kind = "closures" then
                cand[j] := FS_BorelCompatibleCandidatesAtRep( F0, borel, proto, classcands, Pidx[j], maxenough );
            else
                cand[j] := FS_BorelCompatibleCandidates( F0, Pess[j], candsrc[j], maxenough, bound );
            fi;
            candmax[j] := maxenough; progress := true;
            Info( InfoFusionSystems, 2, "  proto-essential of order ", Size( Pess[j] ), ": ", Length( cand[j] ),
                  " compatible automizer candidates (maxenough = ", maxenough, ")" );
            if Length( cand[j] ) = 0 then changed := true; fi;
        od;
    od;
    idx := Filtered( [ 1 .. Length( Pess ) ], j -> Length( cand[j] ) > 0 );
    krec.ncand := List( cand, Length ); krec.orders := List( Pess, Size );
    AppendTo( FS39K_FILE, "BOREL ", FS39K_BOREL, " nout ", krec.nout, " orders ", krec.orders, " ncand ", krec.ncand, "\n" );
    if Length( idx ) = 0 then return []; fi;
    Pess := Pess{ idx }; Pinv := Pinv{ idx }; cand := cand{ idx };
    if opts.OpTriv and Length( Pess ) = 1 and IsNormal( S, Pess[1] ) and ForAll( cplGens, c -> ImagesSet( c, Pess[1] ) = Pess[1] ) then
        return [];
    fi;
    # necessary conditions on the classes which still have candidates
    # (the tests made for every candidate system below, applied once to all
    # candidates together): the focal subgroup of a system with essential
    # subgroups in these classes lies in < [S, Aut_F(S)], P_j >, and a
    # subgroup of the intersection of the cores of the P_j which is
    # invariant under Aut_F(S) and under all candidates of all classes is
    # normal in each of these systems
    if opts.pPerfect and Size( ClosureGroup( SdS, Concatenation( List( Pess, GeneratorsOfGroup ) ) ) ) < Size( S ) then
        Info( InfoFusionSystems, 1, "  focal subgroup cannot be S (classes with candidates): Borel skipped" );
        return [];
    fi;
    if opts.OpTriv then
        X := S;
        for P in Pess do X := Intersection( X, Core( S, P ) ); od;
        auts := Concatenation( FS_InnerAutGenerators( S ), borel.gens );
        X := FS_LargestInvariantSubgroup( X, auts );
        if Size( X ) > 1 then
            for j in [ 1 .. Length( Pess ) ] do
                hP := FS_AutHandle( Pess[j] );
                for A0 in cand[j] do Append( auts, List( GeneratorsOfGroup( A0 ), x -> FS_AsHom( hP.from( x ), Pess[j] ) ) ); od;
            od;
            X := FS_LargestInvariantSubgroup( X, auts );
        fi;
        if Size( X ) > 1 then
            Info( InfoFusionSystems, 1, "  a subgroup of order ", Size( X ), " is normal in every system with these candidates: Borel skipped" );
            return [];
        fi;
    fi;
    # the normalizer of Aut_F(S) in Aut(S) acts on the B-classes
    if IsPermGroup( hS.model ) and NrMovedPoints( hS.model ) > FS_Options.normalizerDegreeBound
       and not IsBound( F0!.cpl.normalizer ) then
        # In a permutation model of large degree the normalizer is expensive
        # (it did not finish in 15 minutes in degree 100 842).  It only
        # serves to treat the sets of B-classes and the assignments of
        # automizers up to symmetry, so it may be replaced by a subgroup;
        # here by Aut_F(S) itself: all sets and assignments are treated, and
        # isomorphic systems are removed at the end.
        nrmgens := [];
    else
        Nrm := FS_AutFSNormalizer( F0 );
        nrmgens := GeneratorsOfGroup( Nrm );
    fi;
    nrmauts := List( nrmgens, x -> FS_AsHom( hS.from( x ), S ) );
    perms := []; ok := true;
    for k in [ 1 .. Length( nrmauts ) ] do
        a := nrmauts[k];
        if bcl <> fail then sig := ImagesRepresentative( clact, nrmgens[k] ); fi;
        perm := [];
        for j in [ 1 .. Length( Pess ) ] do
            if bcl <> fail then
                # the B-class of a(Pess[j]), whose S-class is Pidx[ idx[j] ]^sig
                pos := Position( idx, bcl[ Pidx[ idx[j] ]^sig ] );
                if pos <> fail then pos := [ pos ]; fi;
            else
                pos := FS_BClassPosition( F0, Pess, Pinv, ImagesSet( a, Pess[j] ) );
            fi;
            if pos = fail then ok := false; break; fi;
            perm[j] := pos[1];
        od;
        if not ok then break; fi;
        Add( perms, PermList( perm ) );
    od;
    if not ok then perms := []; nrmauts := []; fi;
    Pi := Group( perms, () );
    subsets := Filtered( Combinations( [ 1 .. Length( Pess ) ] ), D -> Length( D ) > 0 );
    subsets := List( Orbits( Pi, subsets, OnSets ), o -> o[1] );
    SortBy( subsets, D -> -Length( D ) );
    results := [];
    total := 0; nsat := 0;
    for D in subsets do
        if opts.OpTriv and Length( D ) = 1 and IsNormal( S, Pess[ D[1] ] )
           and ForAll( cplGens, c -> ImagesSet( c, Pess[ D[1] ] ) = Pess[ D[1] ] ) then
            continue;
        fi;
        Ess := Pess{ D };
        lists := cand{ D };
        prod := Product( List( lists, Length ) );
        # the stabilizer of D acts on the tuples of candidates
        stabgens := [];
        if Length( perms ) > 0 then
            for i in [ 1 .. Length( perms ) ] do
                if OnSets( D, perms[i] ) = D then Add( stabgens, i ); fi;
            od;
            if Length( stabgens ) = 0 and Size( Pi ) > 1 then
                # use generators of the set stabilizer and express them as words? simpler: take elements of Stabilizer
                stabgens := [];
            fi;
        fi;
        t1 := Runtime();
        tuples := Cartesian( List( lists, l -> [ 1 .. Length( l ) ] ) );
        if prod <= FS39K_UFBOUND and Length( stabgens ) > 0 then
            # precompute the action of each stabilizing generator on candidate indices
            act := [];
            for i in stabgens do
                alpha := nrmauts[i]; sig := perms[i];
                act[i] := [];
                for j in [ 1 .. Length( D ) ] do
                    P := Ess[j];
                    k := Position( D, D[j]^sig );
                    pos := FS_BClassPosition( F0, Pess, Pinv, ImagesSet( alpha, P ) );
                    c := pos[2]; s := pos[3];
                    theta := GroupHomomorphismByImagesNC( P, Ess[k], FS_PcgsOf( P ),
                                 List( FS_PcgsOf( P ), x -> ImagesRepresentative( c, ImagesRepresentative( alpha, x ) )^s ) );
                    hP := FS_AutHandle( P ); hQ := FS_AutHandle( Ess[k] );
                    act[i][j] := List( lists[j], A -> Position( lists[k], FS_TransportCandidate( A, hP, hQ, theta ) ) );
                    if fail in act[i][j] then ok := false; fi;
                od;
            od;
            if ok then
                radix := List( [ 1 .. Length( D ) ], j -> Product( List( lists{ [ j + 1 .. Length( D ) ] }, Length ) ) );
                alltup := tuples;
                uf := [ 1 .. Length( tuples ) ];
                find := function( x ) while uf[x] <> x do uf[x] := uf[ uf[x] ]; x := uf[x]; od; return x; end;
                union := function( x, y ) x := find( x ); y := find( y ); if x <> y then uf[ Maximum( x, y ) ] := Minimum( x, y ); fi; end;
                for nt in [ 1 .. Length( tuples ) ] do
                    tup := tuples[ nt ];
                    for i in stabgens do
                        sig := perms[i];
                        imgtup := [];
                        for j in [ 1 .. Length( D ) ] do
                            k := Position( D, D[j]^sig );
                            imgtup[k] := act[i][j][ tup[j] ];
                        od;
                        union( nt, 1 + Sum( [ 1 .. Length( D ) ], j -> ( imgtup[j] - 1 ) * radix[j] ) );
                    od;
                od;
                tuples := Filtered( [ 1 .. Length( tuples ) ], nt -> find( nt ) = nt );
                tuples := alltup{ tuples };
            fi;
        fi;
        Info( InfoFusionSystems, 1, "  essentials of orders ", List( Ess, Size ), ": ", Length( tuples ),
              " automizer assignments (of ", prod, ")" );
        Add( krec.subsets, [ List( Ess, Size ), D, prod, Length( tuples ), Length( stabgens ), Size( Pi ) ] );
        AppendTo( FS39K_FILE, "  SUBSET ", FS39K_BOREL, " D ", D, " orders ", List( Ess, Size ), " prod ", prod, " reduced ", Length( tuples ), " stab ", Length( stabgens ), " |Pi| ", Size( Pi ), " ms ", Runtime() - t1, "\n" );
        if FS39K_MODE = "count" then continue; fi;
        ntest := 0;
        for tup in tuples do
            ntest := ntest + 1;
            if FS39K_MODE = "time" and ntest > FS39K_NT then break; fi;
            total := total + 1;
            t1 := Runtime();
            essauts := List( [ 1 .. Length( D ) ], j -> List( GeneratorsOfGroup( lists[j][ tup[j] ] ),
                           x -> FS_AsHom( FS_AutHandle( Ess[j] ).from( x ), Ess[j] ) ) );
            F := FusionSystem( S, borel.gens, Ess, essauts );
            F!.cpl := F0!.cpl;
            t2 := Runtime();
            pp := ( not opts.pPerfect ) or IsPPerfectFusionSystem( F );
            t3 := Runtime();
            if pp then ot := ( not opts.OpTriv ) or IsOpFTrivial( F ); else ot := fail; fi;
            t4 := Runtime();
            if pp = true and ot = true then r := FS_IsSaturatedWithReason( F ); else r := fail; fi;
            t5 := Runtime();
            AppendTo( FS39K_FILE, "    TUPLE ", FS39K_BOREL, " ", tup, " build ", t2 - t1, " pperf ", t3 - t2, " ", pp, " optriv ", t4 - t3, " ", ot, " sat ", t5 - t4, " ",
                      function() if r = fail then return "-"; elif r[1] then return "SAT"; else return r[2]; fi; end(), "\n" );
            if r = fail then continue; fi;
            if r[1] then
                nsat := nsat + 1;
                SetIsSaturated( F, true );
                Add( results, F );
            else
                Info( InfoFusionSystems, 3, "    not saturated: ", r[2] );
            fi;
        od;
    od;
    Info( InfoFusionSystems, 1, "  ", total, " candidate systems tested, ", nsat, " saturated" );
    # remove isomorphic systems
    kept := [];
    for F in results do
        if ForAny( kept, G -> IsIsomorphicFusionSystems( F, G ) ) then continue; fi;
        Add( kept, F );
    od;
    Info( InfoFusionSystems, 1, "  ", Length( kept ), " isomorphism classes" );
    if FS39K_MODE = "time" and total > 0 then
        AppendTo( FS39K_FILE, "STOP after the timed Borel ", FS39K_BOREL, "\n" );
        FORCE_QUIT_GAP( 0 );
    fi;
    return kept;
end;

#############################################################################
##
