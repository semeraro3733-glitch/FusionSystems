#############################################################################
##
##  debug_candidate_stage.g
##
##  A copy of the candidate stage of FS_FusionSystemsForBorel (package file
##  lib/allfusion.gi, up to the Borel compatible candidates cand[j] of the
##  B-classes of proto-essential subgroups Pess[j]), returning Pess and
##  cand, for tracing where a known saturated system is lost
##  (scripts/debug_798624.g).
##
FS38_CandidateStage := function( S, borel, proto, classcands, opts )
    local p, F0, hS, cplElts, Pess, Pinv, Plabel, Ptheta, i, j, k, pos, P, cand, candsrc, candmax, order, changed, maxenough, N, hP, hQ, theta,
          A0, Nrm, nrmauts, perms, perm, a, img, Pi, subsets, D, results, Ess, lists, stabgens, alpha, sig, act,
          tuples, nt, idx, t, orbrep, uf, find, union, tup, imgtup, c, s, Aimg, F, essauts, r, kept, iso, t0, total, nsat,
          prod, ok, SdS, deferred, progress, bound, over, L, restr;
    p := PrimePGroup( S );
    hS := FS_AutHandle( S );
    F0 := FusionSystem( S, borel.gens, [], [] );
    A0 := FS_ComplementData( F0 ).autF;
    if p >= 5 and Size( borel.model ) = 1 and opts.pPerfect then
        Info( InfoFusionSystems, 1, "Borel with Aut_F(S) = Inn(S) skipped (p >= 5, O^p(F) < F)" );
        return [];
    fi;
    cplElts := FS_ComplementElements( F0 );
    # B-classes of the proto-essential S-classes
    Pess := []; Pinv := []; Plabel := []; Ptheta := [];
    for i in [ 1 .. Length( proto.sreps ) ] do
        P := proto.sreps[i];
        if FS_BClassPosition( F0, Pess, Pinv, P ) <> fail then continue; fi;
        Add( Pess, P ); Add( Pinv, FS_SubgroupInvariants( S, P ) ); Add( Plabel, proto.label[i] );
        # theta: autrep -> P, x -> alpha(x)^s
        a := proto.path[i][1]; s := proto.path[i][2];
        Add( Ptheta, GroupHomomorphismByImagesNC( proto.autreps[ proto.label[i] ], P, FS_PcgsOf( proto.autreps[ proto.label[i] ] ),
                 List( FS_PcgsOf( proto.autreps[ proto.label[i] ] ), x -> ImagesRepresentative( a, x )^s ) ) );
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
        if IsIdenticalObj( Pess[j], proto.autreps[ Plabel[j] ] ) and IsOne( Ptheta[j] ) then
            candsrc[j] := classcands[ Plabel[j] ];
        elif IsRecord( classcands[ Plabel[j] ] ) and IsBound( classcands[ Plabel[j] ].kind ) and classcands[ Plabel[j] ].kind = "closures" then
            hP := FS_AutHandle( proto.autreps[ Plabel[j] ] );
            hQ := FS_AutHandle( Pess[j] );
            candsrc[j] := rec( kind := "closures",
                               closures := List( classcands[ Plabel[j] ].closures, A -> FS_TransportCandidate( A, hP, hQ, Ptheta[j] ) ),
                               extra := List( classcands[ Plabel[j] ].extra, A -> FS_TransportCandidate( A, hP, hQ, Ptheta[j] ) ) );
        elif IsRecord( classcands[ Plabel[j] ] ) then
            hP := FS_AutHandle( proto.autreps[ Plabel[j] ] );
            hQ := FS_AutHandle( Pess[j] );
            candsrc[j] := FS_TransportFrameData( classcands[ Plabel[j] ], Ptheta[j] );
            candsrc[j].extra := List( classcands[ Plabel[j] ].extra, A -> FS_TransportCandidate( A, hP, hQ, Ptheta[j] ) );
        else
            hP := FS_AutHandle( proto.autreps[ Plabel[j] ] );
            hQ := FS_AutHandle( Pess[j] );
            candsrc[j] := List( classcands[ Plabel[j] ], A -> FS_TransportCandidate( A, hP, hQ, Ptheta[j] ) );
        fi;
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
               and ForAll( cplElts, c -> ImagesSet( c, Pess[j] ) = Pess[j] )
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
                for c in cplElts do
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
                    if ForAny( cplElts, c -> FS_IsConjugateInto( S, ImagesSet( c, N ), Pess[k] ) ) then Add( over, k ); fi;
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
            cand[j] := FS_BorelCompatibleCandidates( F0, Pess[j], candsrc[j], maxenough, bound );
            candmax[j] := maxenough; progress := true;
            Info( InfoFusionSystems, 2, "  proto-essential of order ", Size( Pess[j] ), ": ", Length( cand[j] ),
                  " compatible automizer candidates (maxenough = ", maxenough, ")" );
            if Length( cand[j] ) = 0 then changed := true; fi;
        od;
    od;
    return rec( Pess := Pess, cand := cand, candsrc := candsrc, F0 := F0 );
end;
