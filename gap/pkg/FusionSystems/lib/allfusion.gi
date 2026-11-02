#############################################################################
##
##  allfusion.gi           FusionSystems package
##
##  AllFusionSystems( S [, opts ] ) follows the strategy of Parker and
##  Semeraro [arXiv:2003.01600, Section 4]:
##
##   1. find the proto-essential subgroups of S (fast method of Gautam),
##      up to Aut(S)-conjugacy, and the candidates for their automizers up
##      to Aut(P)-conjugacy;
##   2. for each "Borel subgroup" Aut_F(S) = Inn(S) x| K, K a p'-subgroup
##      of Aut(S) up to conjugacy:
##        - expand the proto-essentials to B-classes (B = Aut_F(S) x| S),
##        - determine the automizer candidates compatible with Aut_F(S),
##        - run through the subsets of proto-essentials up to the action of
##          N_{Aut(S)}(Aut_F(S)) and through the assignments of automizers
##          up to the action of the stabilizer of the subset,
##        - test O^p(F) = F and O_p(F) = 1 (if requested) and saturation,
##        - remove isomorphic systems.
##
##  Options (components of opts, all optional):
##    OpTriv      (default true)  only systems with O_p(F) = 1,
##    pPerfect    (default true)  only systems with O^p(F) = F,
##    OutFSOrders (default fail)  restrict |Out_F(S)| to this list,
##    exhaustive  (default false) examine all S-centric subgroups as
##                proto-essential candidates instead of Gautam's candidates,
##    candidates  a function (S, P) supplying automizer candidates.
##

InstallGlobalFunction( FS_AsHom, function( a, P )
    local gens;
    gens := FS_PcgsOf( P );
    return GroupHomomorphismByImagesNC( P, P, gens, List( gens, x -> ImagesRepresentative( a, x ) ) );
end );

InstallGlobalFunction( FS_IsCharacteristicIn, function( X, W )
    local autrec, gensW;
    if Size( W ) = Size( X ) or Size( W ) = 1 then return true; fi;
    if HasFSAutHandle( X ) then
        return ForAll( GeneratorsOfGroup( FSAutHandle( X ).group ), a -> ImagesSet( a, W ) = W );
    fi;
    # without a model of Aut(X): the generators of the automorphism record
    # (glAutos and agAutos generate Aut(X)) applied to the generators of W
    autrec := FS_FrattiniActionData( X ).autrec;
    gensW := GeneratorsOfGroup( W );
    return ForAll( Concatenation( autrec.glAutos, autrec.agAutos ),
                   a -> ForAll( gensW, w -> ImagesRepresentative( a, w ) in W ) );
end );

#############################################################################
##
#F  FS_CharacteristicSubgroups( <S> )
##
##  The characteristic subgroups of the p-group S (cached in S), found as
##  the normal subgroups invariant under generators of Aut(S)
##  (SubgroupsSolvableGroup with the actions option, as in GAP's own
##  CharacteristicSubgroups; the result is filtered since that function
##  may return a few non-invariant subgroups).
##
InstallGlobalFunction( FS_CharacteristicSubgroups, function( S )
    local gens, subs;
    if HasFSCharSubgroups( S ) then return FSCharSubgroups( S ); fi;
    gens := GeneratorsOfGroup( FS_AutHandle( S ).group );
    subs := SubgroupsSolvableGroup( S, rec( normal := true, actions := gens ) );
    subs := Filtered( subs, W -> IsNormal( S, W ) and FS_IsCharacteristicIn( S, W ) );
    SetFSCharSubgroups( S, subs );
    return subs;
end );

#############################################################################
##
#F  FS_CharacteristicSubgroupTest( <protos>, <S> )
##
##  True if some non-trivial subgroup of the intersection of the members of
##  protos is characteristic in S and in every member of protos; then
##  O_p(F) <> 1 for every fusion system on S whose essential subgroups are
##  among (conjugates of) the protos.
##
InstallGlobalFunction( FS_CharacteristicSubgroupTest, function( protos, S )
    local Q, P, W;
    Q := S;
    for P in protos do Q := Intersection( Q, P ); od;
    if Size( Q ) = 1 then return false; fi;
    # a subgroup W which is characteristic in S and lies in Q is normal in
    # Q, so running through the characteristic subgroups of S (few) is the
    # same as running through the normal subgroups of Q (possibly many)
    for W in FS_CharacteristicSubgroups( S ) do
        if Size( W ) > 1 and IsSubset( Q, W ) and ForAll( protos, P -> FS_IsCharacteristicIn( P, W ) ) then
            return true;
        fi;
    od;
    return false;
end );

#############################################################################
##
#F  FS_IsConjugateInto( <S>, <X>, <Y> ) . . . . is X S-conjugate to a subgroup of Y?
##
InstallGlobalFunction( FS_IsConjugateInto, function( S, X, Y )
    local s;
    if Size( X ) > Size( Y ) then return false; fi;
    for s in RightTransversal( S, Normalizer( S, X ) ) do
        if IsSubset( Y, ConjugateSubgroup( X, s ) ) then return true; fi;
    od;
    return false;
end );

#############################################################################
##
#F  BorelSubgroups( <S>[, <orders>] )
##
##  The p'-subgroups K of Aut(S) up to conjugacy (optionally only those
##  with |K| in orders), as records rec( model, gens ) where model is the
##  subgroup of the model of Aut(S) and gens its generators as
##  automorphisms.  Inn(S) x| K runs through the possibilities for Aut_F(S).
##
InstallGlobalFunction( BorelSubgroups, function( arg )
    local S, orders, p, h, M, pr, cls, keep, K, O, q, Q, lat, Kbar, Khat, n, res, syl, r, X, y, gens;
    S := arg[1];
    orders := fail;
    if Length( arg ) > 1 then orders := arg[2]; fi;
    p := PrimePGroup( S );
    h := FS_AutHandle( S );
    M := h.model;
    pr := Difference( PrimeDivisors( Size( M ) ), [ p ] );
    keep := [];
    if Length( pr ) = 0 then
        keep := [ TrivialSubgroup( M ) ];
    else
        # K -> K O_p(M) / O_p(M) is a bijection between the classes of
        # p'-subgroups of M and of M / O_p(M) (Schur-Zassenhaus: two
        # p'-subgroups K, L with K O = L O are complements of O in K O, hence
        # conjugate), so the classes are found in the small quotient (the
        # pairwise conjugacy tests in M itself took hours for |M| = 3^17 2^8)
        O := PCore( M, p );
        q := NaturalHomomorphismByNormalSubgroup( M, O );
        Q := Image( q );
        if IsSolvableGroup( Q ) then
            cls := List( ConjugacyClassesSubgroups( Q ), Representative );
        else
            lat := LatticeByCyclicExtension( Q, function( H ) return Size( H ) mod p <> 0; end );
            cls := List( ConjugacyClassesSubgroups( lat ), Representative );
        fi;
        cls := Filtered( cls, H -> Size( H ) mod p <> 0 );
        # a Kbar of prime power order r^a lies in a conjugate of a fixed Sylow
        # r-subgroup Pbar of Q, Kbar^y <= Pbar; a Sylow r-subgroup L of the
        # preimage of Pbar is a complement of O (|O| is a power of p), q is
        # injective on L, and K = (q|_L)^-1( Kbar^y )^(z^-1) for a preimage z
        # of y in M.  This avoids the Hall subgroup of the preimage of each
        # class (about 3 seconds each for the 12 411 classes of
        # SmallGroup(6561,1395539), most of them 2-groups)
        syl := rec( primes := [], data := [] );
        for Kbar in cls do
            if orders <> fail and not Size( Kbar ) in orders then continue; fi;
            if Size( O ) > 1 and Size( Kbar ) = 1 then
                K := TrivialSubgroup( M );
            elif Size( O ) > 1 and IsPrimePowerInt( Size( Kbar ) ) then
                r := PrimeDivisors( Size( Kbar ) )[1];
                n := Position( syl.primes, r );
                if n = fail then
                    X := SylowSubgroup( Q, r );
                    K := SylowSubgroup( PreImage( q, X ), r );
                    Add( syl.primes, r );
                    Add( syl.data, rec( P := X, psi := GroupHomomorphismByImagesNC( X, M,
                        List( GeneratorsOfGroup( K ), x -> ImagesRepresentative( q, x ) ), GeneratorsOfGroup( K ) ) ) );
                    n := Length( syl.primes );
                fi;
                # a Sylow r-subgroup X of Q containing Kbar (normalizer chain)
                X := Kbar;
                while Size( X ) < Size( syl.data[n].P ) do
                    X := SylowSubgroup( Normalizer( Q, X ), r );
                od;
                y := RepresentativeAction( Q, X, syl.data[n].P );
                gens := List( GeneratorsOfGroup( Kbar ), x -> ImagesRepresentative( syl.data[n].psi, x^y ) );
                y := PreImagesRepresentative( q, y )^-1;
                K := SubgroupNC( M, List( gens, g -> g^y ) );
                SetSize( K, Size( Kbar ) );
            else
                Khat := PreImage( q, Kbar );
                if Size( O ) = 1 then
                    K := Khat;
                elif IsSolvableGroup( Khat ) then
                    K := HallSubgroup( Khat, pr );
                else
                    K := ComplementClassesRepresentatives( Khat, O )[1];
                fi;
            fi;
            # a new subgroup of M with the same generators: K has the preimage
            # Khat as its parent, and kept for every class the preimages (with
            # their stabilizer chains) filled the memory, beyond 10 GB for the
            # 12 411 classes of SmallGroup(6561,1395539)
            if Size( O ) > 1 then
                n := Size( K );
                K := SubgroupNC( M, GeneratorsOfGroup( K ) );
                SetSize( K, n );
            fi;
            Add( keep, K );
        od;
    fi;
    res := List( keep, K -> rec( model := K, gens := List( GeneratorsOfGroup( K ), x -> FS_AsHom( h.from( x ), S ) ) ) );
    SortBy( res, r -> Size( r.model ) );
    return res;
end );

#############################################################################
##
#F  FS_SubsystemRestrictions( <S>, <borel>, <P>, <N>, <Qs>, <cands> )
##
##  Restriction groups for the extension axiom at P (N = N_S(P)) when a
##  proto-essential subgroup larger than N contains a B-conjugate of N.
##  By Alperin's theorem every F-automorphism of N is a composite of
##  restrictions of automorphisms of S and of essential subgroups of order
##  at least |N|; so Aut_F(N) is the automizer of N in the system generated
##  by Aut_F(S) (borel) and the automizers of the essential subgroups among
##  Qs (the live proto-essentials of order >= |N|, with their Borel
##  compatible candidates cands).  For each choice (each member of Qs absent
##  or with one of its candidates) the restriction to P of the stabilizer of
##  P in that automizer is returned, as subgroups of the model of Aut(P).
##  Returns fail if there are more than FS_Options.subsystemBound choices or
##  a restriction group is all of N_{Aut(P)}(T) (no restriction).
##
InstallGlobalFunction( FS_SubsystemRestrictions, function( S, borel, P, N, Qs, cands )
    local hP, hN, choices, restr, c, ess, auts, k, Fc, G, St, Res, W, T, F0, autgens;
    choices := Product( List( cands, l -> Length( l ) + 1 ) );
    if choices > FS_Options.subsystemBound then
        Info( InfoFusionSystems, 2, "FS_SubsystemRestrictions: ", choices, " choices of overgroup automizers, bound not used" );
        return fail;
    fi;
    hP := FS_AutHandle( P ); hN := FS_AutHandle( N );
    F0 := FusionSystem( S, borel.gens, [], [] );
    T := FS_AutSubgroup( hP, FS_AutSGenerators( F0, P ) );
    if IsBound( hP.closureNT ) and hP.closureNT.T = T then
        W := hP.closureNT.W;
    else
        W := Normalizer( hP.model, T );
        hP.closureNT := rec( T := T, W := W );
    fi;
    restr := [];
    for c in Cartesian( List( cands, l -> [ 0 .. Length( l ) ] ) ) do
        ess := []; auts := [];
        for k in [ 1 .. Length( Qs ) ] do
            if c[k] = 0 then continue; fi;
            Add( ess, Qs[k] );
            Add( auts, List( GeneratorsOfGroup( cands[k][ c[k] ] ), x -> FS_AsHom( FS_AutHandle( Qs[k] ).from( x ), Qs[k] ) ) );
        od;
        Fc := FusionSystem( S, borel.gens, ess, auts );
        autgens := Concatenation( FS_AutSGenerators( Fc, N ), FS_AutFGenerators( Fc, N ) );
        G := SubgroupNC( hN.model, Concatenation( [ One( hN.model ) ], List( autgens, a -> hN.to( FS_AsHom( a, N ) ) ) ) );
        St := Stabilizer( G, P, function( X, a ) return ImagesSet( hN.from( a ), X ); end );
        Res := SubgroupNC( hP.model, Concatenation( [ One( hP.model ) ], List( GeneratorsOfGroup( St ), a -> hP.to( FS_RestrictAut( hN.from( a ), P ) ) ) ) );
        if Size( Res ) = Size( W ) then
            Info( InfoFusionSystems, 2, "FS_SubsystemRestrictions: a restriction group is N_{Aut(P)}(T), bound not used" );
            return fail;
        fi;
        if not ForAny( restr, X -> Size( X ) = Size( Res ) and X = Res ) then Add( restr, Res ); fi;
    od;
    Info( InfoFusionSystems, 2, "FS_SubsystemRestrictions: ", choices, " choices, ", Length( restr ), " restriction groups, orders ", Collected( List( restr, Size ) ),
          ", |N_{Aut(P)}(T)| = ", Size( W ) );
    return restr;
end );

#############################################################################
##
#F  FS_TransportedCandidates( <proto>, <classcands>, <i> )
##
##  The automizer candidates of the Aut(S)-class representative
##  proto.autreps[ proto.label[i] ] transported to the S-class
##  representative proto.sreps[i].  They depend only on i, not on the Borel
##  subgroup, and are kept in proto (for these classcands), so that the data
##  cached in them (FSClosureData: N_{N(T)}(K), which can take a minute) is
##  computed once and not again for every Borel subgroup.
##
InstallGlobalFunction( FS_TransportedCandidates, function( proto, classcands, i )
    local l, A0, P, a, s, theta, cc, hP, hQ, res;
    if not IsBound( proto.transported ) or not IsIdenticalObj( proto.transported.classcands, classcands ) then
        proto.transported := rec( classcands := classcands, cands := [] );
    fi;
    if IsBound( proto.transported.cands[i] ) then return proto.transported.cands[i]; fi;
    l := proto.label[i]; A0 := proto.autreps[l]; P := proto.sreps[i]; cc := classcands[l];
    # theta: autrep -> P, x -> alpha(x)^s
    a := proto.path[i][1]; s := proto.path[i][2];
    theta := GroupHomomorphismByImagesNC( A0, P, FS_PcgsOf( A0 ), List( FS_PcgsOf( A0 ), x -> ImagesRepresentative( a, x )^s ) );
    if IsIdenticalObj( P, A0 ) and IsOne( theta ) then
        res := cc;
    else
        hP := FS_AutHandle( A0 );
        hQ := FS_AutHandle( P );
        if IsRecord( cc ) and IsBound( cc.kind ) and cc.kind = "closures" then
            res := rec( kind := "closures",
                        closures := List( cc.closures, A -> FS_TransportCandidate( A, hP, hQ, theta ) ),
                        extra := List( cc.extra, A -> FS_TransportCandidate( A, hP, hQ, theta ) ) );
        elif IsRecord( cc ) then
            res := FS_TransportFrameData( cc, theta );
            res.extra := List( cc.extra, A -> FS_TransportCandidate( A, hP, hQ, theta ) );
        else
            res := List( cc, A -> FS_TransportCandidate( A, hP, hQ, theta ) );
        fi;
    fi;
    proto.transported.cands[i] := res;
    return res;
end );

#############################################################################
##
#F  FS_BorelCompatibleCandidatesAtRep( <F0>, <borel>, <proto>, <classcands>, <i>, <maxenough> )
##
##  FS_BorelCompatibleCandidates for the S-class representative
##  P = proto.sreps[i] and its transported candidates, computed at the
##  Aut(S)-class representative A0 = proto.autreps[ proto.label[i] ]
##  instead: with beta in Aut(S) mapping A0 to P (proto.path[i]), the
##  candidates for P compatible with B are the beta-transports of the
##  candidates for A0 compatible with beta B beta^-1 (all the conditions are
##  Aut(S)-invariant).  So the data cached with the candidates of A0
##  (FSClosureData, the W-classes of FS_SylowNormalizerClass) serve all the
##  S-classes of the Aut(S)-class: kept for each S-class, they filled the
##  memory for SmallGroup(6561,1395495), with 8 S-classes of a 3^7 and
##  1.5 GB of closure data each.  No restriction bound (the caller uses
##  FS_BorelCompatibleCandidates with the transported candidates then).
##
InstallGlobalFunction( FS_BorelCompatibleCandidatesAtRep, function( F0, borel, proto, classcands, i, maxenough )
    local S, l, A0, P, a, s, pcS, beta, betainv, F1, res, theta;
    S := F0!.S;
    l := proto.label[i]; A0 := proto.autreps[l]; P := proto.sreps[i];
    a := proto.path[i][1]; s := proto.path[i][2];
    pcS := FS_PcgsOf( S );
    beta := GroupHomomorphismByImagesNC( S, S, pcS, List( pcS, x -> ImagesRepresentative( a, x )^s ) );
    if IsIdenticalObj( P, A0 ) and IsOne( beta ) then
        return FS_BorelCompatibleCandidates( F0, P, classcands[l], maxenough );
    fi;
    betainv := GroupHomomorphismByImagesNC( S, S, pcS, List( pcS, y -> PreImagesRepresentative( beta, y ) ) );
    F1 := FusionSystem( S, List( borel.gens, g -> FS_ComposeHoms( [ beta, g, betainv ] ) ), [], [] );
    res := FS_BorelCompatibleCandidates( F1, A0, classcands[l], maxenough );
    theta := GroupHomomorphismByImagesNC( A0, P, FS_PcgsOf( A0 ), List( FS_PcgsOf( A0 ), x -> ImagesRepresentative( beta, x ) ) );
    return List( res, A -> FS_TransportCandidate( A, FS_AutHandle( A0 ), FS_AutHandle( P ), theta ) );
end );

#############################################################################
##
#F  FS_ProtoClassAction( <S>, <proto> )
##
##  The action of Aut(S), on the model M of Aut(S), on the S-classes of the
##  proto-essential subgroups (the members of proto.sreps, a union of
##  Aut(S)-classes): a homomorphism from M to the symmetric group on
##  [ 1 .. Length( proto.sreps ) ], computed once and kept in the handle of
##  S (fail if the classes are not permuted).  For a Borel subgroup B with
##  complement C to Inn(S), the B-classes of proto-essentials are then the
##  orbits of C, and the elements of C fixing the S-class of P a stabilizer,
##  where FS_BClassPosition and FS_AutBGenerators ran through all the
##  elements of C, with a conjugacy test in S for each: 98% of the time of
##  a Borel subgroup of order 128 of SmallGroup(6561,1395539), and growing
##  with |C|.  Used when |C| >= FS_Options.classActionBound.
##
InstallGlobalFunction( FS_ProtoClassAction, function( S, proto )
    local h, reps, invs, gens, perms, x, a, img, i, pos, n;
    h := FS_AutHandle( S );
    if IsBound( h.protoClassAct ) and IsIdenticalObj( h.protoClassAct.reps, proto.sreps ) then
        return h.protoClassAct.act;
    fi;
    reps := proto.sreps; n := Length( reps );
    invs := List( reps, P -> FS_SubgroupInvariants( S, P ) );
    gens := GeneratorsOfGroup( h.model );
    perms := [];
    for x in gens do
        a := h.from( x );
        img := [];
        for i in [ 1 .. n ] do
            pos := FS_ClassPosition( S, reps, invs, ImagesSet( a, reps[i] ) );
            if pos = fail then img := fail; break; fi;
            img[i] := pos[1];
        od;
        if img = fail or not IsDuplicateFreeList( img ) then
            h.protoClassAct := rec( reps := reps, act := fail );
            return fail;
        fi;
        Add( perms, PermList( img ) );
    od;
    h.protoClassAct := rec( reps := reps, act := GroupHomomorphismByImagesNC( h.model, SymmetricGroup( n ), gens, perms ) );
    return h.protoClassAct.act;
end );

#############################################################################
##
#F  FS_ComplementClassPerms( <F>, <act> )
##
##  The images under act (FS_ProtoClassAction) of the generators of the
##  model of the complement C of F (FS_ComplementData), kept with C.
##
InstallGlobalFunction( FS_ComplementClassPerms, function( F, act )
    local cpl;
    cpl := FS_ComplementData( F );
    if not IsBound( cpl.classPerms ) or not IsIdenticalObj( cpl.classPerms.act, act ) then
        cpl.classPerms := rec( act := act, perms := List( GeneratorsOfGroup( cpl.model ), x -> ImagesRepresentative( act, x ) ) );
    fi;
    return cpl.classPerms.perms;
end );

#############################################################################
##
#F  FS_FusionSystemsForBorel( <S>, <borel>, <proto>, <classcands>, <opts> )
##
InstallGlobalFunction( FS_FusionSystemsForBorel, function( S, borel, proto, classcands, opts )
    local p, F0, hS, cplGens, clact, cperms, bcl, nrmgens, Pess, Pinv, Plabel, Pidx, i, j, k, pos, P, cand, candsrc, candmax, order, changed, maxenough, N, hP, hQ, theta,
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
    if Length( idx ) = 0 then return []; fi;
    Pess := Pess{ idx }; Pinv := Pinv{ idx }; cand := cand{ idx };
    if opts.OpTriv and Length( Pess ) = 1 and IsNormal( S, Pess[1] ) and ForAll( cplGens, c -> ImagesSet( c, Pess[1] ) = Pess[1] ) then
        return [];
    fi;
    # the normalizer of Aut_F(S) in Aut(S) acts on the B-classes
    Nrm := Normalizer( hS.model, A0 );
    nrmgens := GeneratorsOfGroup( Nrm );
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
        tuples := Cartesian( List( lists, l -> [ 1 .. Length( l ) ] ) );
        if prod <= FS_Options.tupleBound and Length( stabgens ) > 0 then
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
                        union( nt, Position( tuples, imgtup ) );
                    od;
                od;
                tuples := Filtered( [ 1 .. Length( tuples ) ], nt -> find( nt ) = nt );
                tuples := List( tuples, nt -> Cartesian( List( lists, l -> [ 1 .. Length( l ) ] ) )[ nt ] );
            fi;
        fi;
        Info( InfoFusionSystems, 1, "  essentials of orders ", List( Ess, Size ), ": ", Length( tuples ),
              " automizer assignments (of ", prod, ")" );
        for tup in tuples do
            total := total + 1;
            essauts := List( [ 1 .. Length( D ) ], j -> List( GeneratorsOfGroup( lists[j][ tup[j] ] ),
                           x -> FS_AsHom( FS_AutHandle( Ess[j] ).from( x ), Ess[j] ) ) );
            F := FusionSystem( S, borel.gens, Ess, essauts );
            if opts.pPerfect and not IsPPerfectFusionSystem( F ) then continue; fi;
            if opts.OpTriv and not IsOpFTrivial( F ) then continue; fi;
            r := FS_IsSaturatedWithReason( F );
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
    return kept;
end );

#############################################################################
##
#F  FS_AllFusionSystemsSetup( <S>[, <opts>] )
##
##  The first part of AllFusionSystems: the options, the proto-essential
##  subgroups, their automizer candidates and the Borel subgroups.  Returns
##  rec( systems := <list> ) if the answer is found before the Borel
##  subgroups are treated, otherwise rec( S, opts, proto, classcands, borels,
##  t0 ); AllFusionSystems then runs FS_FusionSystemsForBorel for each Borel
##  subgroup (a caller can do the same Borel subgroup by Borel subgroup, e.g.
##  with checkpoints, since the systems of different Borel subgroups are
##  never isomorphic).
##
InstallGlobalFunction( FS_AllFusionSystemsSetup, function( arg )
    local S, opts, p, h, proto, classcands, i, keep, borels, t0, x, copts;
    S := arg[1];
    opts := rec( OpTriv := true, pPerfect := true, OutFSOrders := fail, exhaustive := false );
    if Length( arg ) > 1 then
        for x in RecNames( arg[2] ) do opts.( x ) := arg[2].( x ); od;
    fi;
    if not IsPcGroup( S ) then
        Error( "<S> must be a pc group; use Image( IsomorphismPcGroup( S ) )" );
    fi;
    p := PrimePGroup( S );
    t0 := Runtime();
    borels := fail;
    if IsAbelian( S ) then
        if opts.OpTriv then return rec( systems := [] ); fi;
        borels := BorelSubgroups( S, opts.OutFSOrders );
        return rec( systems := List( borels, b -> FusionSystem( S, b.gens, [], [] ) ) );
    fi;
    # Parker-Semeraro Lemma 7.1: no saturated F with O_p(F) = 1 if |S:Z(S)| <= p^2 and |S| >= p^4
    if opts.OpTriv and Index( S, Center( S ) ) <= p^2 and Size( S ) >= p^4 then return rec( systems := [] ); fi;
    h := FS_AutHandle( S );
    # Diaz-Glesser-Mazza-Park, Corollary 6.2
    if opts.OpTriv and p >= 5 and IsPrimePowerInt( Size( h.model ) ) and PrimePGroup( h.model ) = p then
        return rec( systems := [] );
    fi;
    copts := rec( exhaustive := opts.exhaustive );
    if IsBound( opts.protoCandidates ) then copts.candidates := opts.protoCandidates; fi;
    proto := ProtoEssentialSubgroups( S, copts );
    Info( InfoFusionSystems, 1, Length( proto.autreps ), " Aut(S)-classes of proto-essential subgroups of orders ",
          List( proto.autreps, Size ), " (", Runtime() - t0, " ms)" );
    if Length( proto.sreps ) = 0 then
        if opts.OpTriv then return rec( systems := [] ); fi;
        borels := BorelSubgroups( S, opts.OutFSOrders );
        return rec( systems := List( borels, b -> FusionSystem( S, b.gens, [], [] ) ) );
    fi;
    if opts.OpTriv and FS_CharacteristicSubgroupTest( proto.sreps, S ) then
        Info( InfoFusionSystems, 1, "a characteristic subgroup lies in all proto-essentials: O_p(F) <> 1 always" );
        return rec( systems := [] );
    fi;
    if opts.pPerfect then
        x := ClosureGroup( FS_CommutatorWithAutomorphisms( S, GeneratorsOfGroup( h.group ) ),
                 Concatenation( List( proto.sreps, GeneratorsOfGroup ) ) );
        if Size( x ) < Size( S ) then
            Info( InfoFusionSystems, 1, "the proto-essentials and [S,Aut(S)] do not generate S: O^p(F) < F always" );
            return rec( systems := [] );
        fi;
    fi;
    # automizer candidates for the Aut(S)-class representatives
    classcands := [];
    copts := rec();
    if IsBound( opts.candidates ) then copts.candidates := opts.candidates; fi;
    for i in [ 1 .. Length( proto.autreps ) ] do
        classcands[i] := ProtoEssentialAutomizerCandidates( S, proto.autreps[i], copts );
        Info( InfoFusionSystems, 1, "proto-essential of order ", Size( proto.autreps[i] ), ": ",
              FS_CandCount( classcands[i] ), " classes of automizer candidates (", Runtime() - t0, " ms)" );
    od;
    keep := Filtered( [ 1 .. Length( proto.autreps ) ], i -> FS_CandCount( classcands[i] ) > 0 );
    if Length( keep ) = 0 then
        if opts.OpTriv then return rec( systems := [] ); fi;
        borels := BorelSubgroups( S, opts.OutFSOrders );
        return rec( systems := List( borels, b -> FusionSystem( S, b.gens, [], [] ) ) );
    fi;
    if Length( keep ) < Length( proto.autreps ) then
        i := Filtered( [ 1 .. Length( proto.sreps ) ], j -> proto.label[j] in keep );
        proto := rec( autreps := proto.autreps{ keep }, sreps := proto.sreps{ i },
                      label := List( proto.label{ i }, l -> Position( keep, l ) ), path := proto.path{ i } );
        classcands := classcands{ keep };
        if opts.OpTriv and FS_CharacteristicSubgroupTest( proto.sreps, S ) then return rec( systems := [] ); fi;
    fi;
    borels := BorelSubgroups( S, opts.OutFSOrders );
    Info( InfoFusionSystems, 1, Length( borels ), " Borel subgroups, |Out_F(S)| in ", List( borels, b -> Size( b.model ) ),
          " (", Runtime() - t0, " ms)" );
    return rec( S := S, opts := opts, proto := proto, classcands := classcands, borels := borels, t0 := t0 );
end );

#############################################################################
##
#F  AllFusionSystems( <S>[, <opts>] )
##
InstallGlobalFunction( AllFusionSystems, function( arg )
    local d, res, b;
    d := CallFuncList( FS_AllFusionSystemsSetup, arg );
    if IsBound( d.systems ) then return d.systems; fi;
    res := [];
    for b in d.borels do
        Append( res, FS_FusionSystemsForBorel( d.S, b, d.proto, d.classcands, d.opts ) );
        Info( InfoFusionSystems, 1, Length( res ), " fusion systems so far (", Runtime() - d.t0, " ms)" );
    od;
    if not d.opts.OpTriv then
        # the systems without essential subgroups
        Append( res, List( d.borels, b -> FusionSystem( d.S, b.gens, [], [] ) ) );
    fi;
    return res;
end );
