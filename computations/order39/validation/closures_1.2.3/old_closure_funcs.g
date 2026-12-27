# the versions of HEAD (before the change of 19 November 2026), for the comparison harness

FS_OLD_FS_MaxenoughClosureCandidates := function( F0, P, closures )
    local p, h, M, T, AutB, W, res, K, d, imgs, i, w, A;
    p := F0!.p;
    h := FS_AutHandle( P );
    M := h.model;
    T := FS_AutSubgroup( h, FS_AutSGenerators( F0, P ) );
    AutB := FS_AutSubgroup( h, FS_AutBGenerators( F0, P ) );
    if IsBound( h.closureNT ) and h.closureNT.T = T then
        W := h.closureNT.W;
    else
        W := Normalizer( M, T );
        h.closureNT := rec( T := T, W := W );
    fi;
    for K in closures do
        if Size( K ) = Size( T ) then continue; fi;
        if not IsSubset( K, T ) then Error( "FS_MaxenoughClosureCandidates: T is not contained in the closure" ); fi;
        if HasFSClosureData( K ) then
            d := FSClosureData( K );
        else
            d := rec( R := Normalizer( W, K ), Qs := rec() );
            SetFSClosureData( K, d );
        fi;
        if not IsBound( d.NKT ) then d.NKT := Normalizer( K, T ); fi;
        if Index( W, d.R ) > FS_Options.closureCosetBound then return fail; fi;
        if not IsBound( d.cosets ) then
            d.cosets := rec( tr := RightTransversal( W, d.R ) );
            d.cosets.hom := ActionHomomorphism( W, d.cosets.tr, OnRight );
        fi;
        if not IsBound( d.cosets.conj ) then d.cosets.conj := []; d.cosets.nkt := []; d.cosets.nconj := 0; d.cosets.nnkt := 0; fi;
    od;
    res := [];
    for K in closures do
        if Size( K ) = Size( T ) then continue; fi;
        d := FSClosureData( K );
        if Size( AutB ) mod Size( d.NKT ) <> 0 then continue; fi;
        imgs := List( GeneratorsOfGroup( AutB ), g -> ImagesRepresentative( d.cosets.hom, g ) );
        for i in [ 1 .. Length( d.cosets.tr ) ] do
            if not ForAll( imgs, g -> i^g = i ) then continue; fi;
            w := d.cosets.tr[i];
            # (the conjugates are cached, but only a bounded number of them:
            # a group with many Borel subgroups would otherwise accumulate a
            # stabilizer chain for every coset)
            if not IsBound( d.cosets.nkt[i] ) then
                if d.cosets.nnkt >= 16 * FS_Options.closureConjCache then d.cosets.nkt := []; d.cosets.nnkt := 0; fi;
                d.cosets.nkt[i] := List( GeneratorsOfGroup( d.NKT ), g -> g^w );
                d.cosets.nnkt := d.cosets.nnkt + 1;
            fi;
            if not ForAll( d.cosets.nkt[i], g -> g in AutB ) then continue; fi;
            if not IsBound( d.cosets.conj[i] ) then
                if d.cosets.nconj >= FS_Options.closureConjCache then d.cosets.conj := []; d.cosets.nconj := 0; fi;
                d.cosets.conj[i] := ConjugateGroup( K, w );
                d.cosets.nconj := d.cosets.nconj + 1;
            fi;
            A := ClosureGroup( d.cosets.conj[i], AutB );
            if Size( A ) * Size( d.NKT ) <> Size( K ) * Size( AutB ) then
                Error( "FS_MaxenoughClosureCandidates: |K^w Aut_B(P)| is not |K| |Aut_B(P)| / |N_K(T)|" );
            fi;
            if ForAny( res, X -> Size( X ) = Size( A ) and X = A ) then continue; fi;
            if not HasFSSylowNormalizer( A ) then SetFSSylowNormalizer( A, AutB ); fi;
            Add( res, A );
        od;
    od;
    Info( InfoFusionSystems, 2, "FS_MaxenoughClosureCandidates: ", Length( closures ), " closures, ", Length( res ), " candidates with N_A(T) = Aut_B(P)" );
    return res;
end;

FS_OLD_FS_CandidatesFromClosures := function( arg )
    local F0, P, closures, maxenough, bound, h, M, T, W, AutB, m, p, res, K, R, lat, Qs, Q, A, d, key, restr, Res, G2, Q0, cos, w, doneK, As, pos, NA;
    F0 := arg[1]; P := arg[2]; closures := arg[3]; maxenough := arg[4];
    # optional bound on |Q| (when N_S(P) lies in another proto-essential
    # subgroup P', every element of N_{Aut_F(P)}(T) extends to Aut_F(P') by
    # the extension axiom, so |N_{Aut_F(P)}(T)| <= |Aut_F(P')|)
    bound := fail;
    if Length( arg ) > 4 and arg[5] <> fail then bound := arg[5]; fi;
    p := F0!.p;
    h := FS_AutHandle( P );
    M := h.model;
    T := FS_AutSubgroup( h, FS_AutSGenerators( F0, P ) );
    AutB := FS_AutSubgroup( h, FS_AutBGenerators( F0, P ) );
    # the overgroups P' of N_S(P) among the proto-essentials with their
    # (Borel compatible) candidates A': N_{Aut_F(P)}(T) lies in the
    # restriction to P of N_{A'}(P) for the true A' = Aut_F(P'), so the
    # p'-parts Q lie in these restrictions (small groups)
    restr := fail;
    if IsRecord( bound ) and IsBound( bound.kind ) and bound.kind = "restrictions" then
        restr := bound.restr;
        bound := fail;
    elif IsRecord( bound ) and IsBound( bound.kind ) and bound.kind in [ "overgroups", "normaliser" ] then
        restr := FS_OvergroupRestrictions( F0, P, bound );
        bound := fail;
    elif IsRecord( bound ) then
        bound := fail;
    fi;
    # N_{Aut(P)}(T) is the same for every Borel subgroup: cache it in the handle
    if IsBound( h.closureNT ) and h.closureNT.T = T then
        W := h.closureNT.W;
    else
        Info( InfoFusionSystems, 3, "FS_CandidatesFromClosures: N_{Aut(P)}(T) for |Aut(P)| = ", Size( M ) );
        W := Normalizer( M, T );
        h.closureNT := rec( T := T, W := W );
        Info( InfoFusionSystems, 3, "FS_CandidatesFromClosures: |N_{Aut(P)}(T)| = ", Size( W ) );
    fi;
    m := Size( AutB ) / Size( T );
    res := []; doneK := [];
    for K in closures do
        if Size( K ) = Size( T ) then continue; fi;
        if not IsSubset( K, T ) then Error( "FS_CandidatesFromClosures: T is not contained in the closure" ); fi;
        # the normaliser and the p'-subgroups of K depend only on K (not on the Borel subgroup)
        if HasFSClosureData( K ) then
            d := FSClosureData( K );
        else
            d := rec( R := Normalizer( W, K ), Qs := rec() );
            SetFSClosureData( K, d );
        fi;
        R := d.R;
        # For a p'-subgroup Q of N(T) normalizing K (or a conjugate K^w, w in
        # N(T)) the group A = K Q has N_A(T) = N_K(T) Q, of order
        # |N_K(T)| |A| / |K|: if T^(kq) = T then T^k = T.  So N_K(T) is
        # computed once for K, instead of a normalizer for each of the
        # hundreds of groups K Q.
        if not IsBound( d.NKT ) then d.NKT := Normalizer( K, T ); fi;
        if maxenough then key := Concatenation( "m", String( m ) );
        elif bound <> fail then key := Concatenation( "b", String( bound ) );
        else key := "all"; fi;
        if restr <> fail then
            # The true automizer is A = K^w Q* (w in W) with N_A(T) = T Q*
            # W-conjugate into a restriction group, so Q = Q*^(w^-1) ranges
            # over the p'-subgroups of R = N_W(K) for which T Q is
            # W-conjugate into some Res (not only those inside Res meet R:
            # Res is not invariant under W).  For each p'-subgroup Q' of a
            # Res and each coset R w of R in W with w Q' w^-1 <= R, take
            # Q = w Q' w^-1; if there are too many cosets, all p'-subgroups of
            # R whose order is compatible with some Res (the Borel
            # compatibility test checks the W-conjugacy into Res).  The
            # p'-subgroups are collected up to R-conjugacy: R-conjugate Q give
            # R-conjugate candidates K Q, and the Borel compatibility test
            # considers all W-conjugates anyway.
            Qs := [];
            if Index( W, R ) <= FS_Options.closureCosetBound then
                cos := List( RightCosets( W, R ), Representative );
                for Res in restr do
                    # the p'-subgroups of Res up to Res-conjugacy (in a Hall
                    # p'-subgroup if Res is soluble)
                    if Size( Res ) <= 10000 then
                        lat := List( ConjugacyClassesSubgroups( Res ), Representative );
                    elif IsSolvableGroup( Res ) then
                        lat := List( ConjugacyClassesSubgroups( HallSubgroup( Res, Difference( PrimeDivisors( Size( Res ) ), [ p ] ) ) ), Representative );
                    else
                        lat := List( ConjugacyClassesSubgroups( LatticeByCyclicExtension( Res, function( U ) return Size( U ) mod p <> 0; end ) ), Representative );
                    fi;
                    for Q0 in lat do
                        if Size( Q0 ) mod p = 0 then continue; fi;
                        for w in cos do
                            if not ForAll( GeneratorsOfGroup( Q0 ), g -> w * g * w^-1 in R ) then continue; fi;
                            Q := ConjugateGroup( Q0, w^-1 );
                            if not ForAny( Qs, X -> Size( X ) = Size( Q ) and ( X = Q or IsConjugate( R, X, Q ) ) ) then Add( Qs, Q ); fi;
                        od;
                    od;
                od;
            else
                if IsSolvableGroup( R ) then
                    if not IsBound( d.hall ) then
                        d.hall := HallSubgroup( R, Difference( PrimeDivisors( Size( R ) ), [ p ] ) );
                        d.hallcls := List( ConjugacyClassesSubgroups( d.hall ), Representative );
                    fi;
                    lat := d.hallcls;
                else
                    lat := List( ConjugacyClassesSubgroups( LatticeByCyclicExtension( R, function( U ) return Size( U ) mod p <> 0
                               and ForAny( restr, Res -> Size( Res ) mod ( Size( T ) * Size( U ) ) = 0 ); end ) ), Representative );
                fi;
                for Q in lat do
                    if Size( Q ) mod p = 0 then continue; fi;
                    if not ForAny( restr, Res -> Size( Res ) mod ( Size( T ) * Size( Q ) ) = 0 ) then continue; fi;
                    if not ForAny( Qs, X -> Size( X ) = Size( Q ) and ( X = Q or IsConjugate( R, X, Q ) ) ) then Add( Qs, Q ); fi;
                od;
            fi;
        elif IsBound( d.Qs.( key ) ) then
            Qs := d.Qs.( key );
        else
            Info( InfoFusionSystems, 3, "FS_CandidatesFromClosures: |K| = ", Size( K ), ", |N_{N(T)}(K)| = ", Size( R ), ", maxenough = ", maxenough );
            if IsSolvableGroup( R ) then
                # every p'-subgroup lies in a Hall p'-subgroup (all conjugate):
                # the subgroups of one Hall p'-subgroup suffice (up to
                # conjugacy in R; W-conjugates are considered by the caller)
                if not IsBound( d.hall ) then
                    d.hall := HallSubgroup( R, Difference( PrimeDivisors( Size( R ) ), [ p ] ) );
                    d.hallcls := List( ConjugacyClassesSubgroups( d.hall ), Representative );
                fi;
                if maxenough then
                    Qs := Filtered( d.hallcls, Q -> Size( Q ) = m );
                elif bound <> fail then
                    Qs := Filtered( d.hallcls, Q -> Size( Q ) <= bound );
                else
                    Qs := d.hallcls;
                fi;
            elif maxenough and m = 1 then
                Qs := [ TrivialSubgroup( R ) ];
            elif maxenough and Index( W, R ) <= FS_Options.closureCosetBound then
                # non-soluble R: in the maxenough case N_A(T) = Aut_B(P) for the
                # true A, so Q is a complement to T in Aut_B(P); with a fixed
                # complement Q0, A = < K^w, Q0 > for the w in W with Q0 <= N_W(K^w),
                # i.e. the Q0-fixed cosets R w of R = N_W(K) in W (the lattice of
                # R, which may contain large classical groups, is not needed)
                Qs := fail;
            elif maxenough then
                lat := LatticeByCyclicExtension( R, function( U ) return Size( U ) mod p <> 0 and m mod Size( U ) = 0; end );
                Qs := Filtered( List( ConjugacyClassesSubgroups( lat ), Representative ), Q -> Size( Q ) = m );
            elif bound <> fail then
                Info( InfoFusionSystems, 2, "FS_CandidatesFromClosures: p'-subgroups of order <= ", bound, " of N_{N(T)}(K) of order ", Size( R ) );
                lat := LatticeByCyclicExtension( R, function( U ) return Size( U ) mod p <> 0 and Size( U ) <= bound; end );
                Qs := List( ConjugacyClassesSubgroups( lat ), Representative );
            else
                Info( InfoFusionSystems, 2, "FS_CandidatesFromClosures: all p'-subgroups of N_{N(T)}(K) of order ", Size( R ) );
                lat := LatticeByCyclicExtension( R, function( U ) return Size( U ) mod p <> 0; end );
                Qs := List( ConjugacyClassesSubgroups( lat ), Representative );
            fi;
            if Qs <> fail then d.Qs.( key ) := Qs; fi;
        fi;
        if Qs = fail then
            Q0 := ComplementClassesRepresentatives( AutB, T )[1];
            Info( InfoFusionSystems, 3, "FS_CandidatesFromClosures: complement Q0 of order ", Size( Q0 ), " acting on the ", Index( W, R ), " cosets of N_{N(T)}(K) in N(T)" );
            for cos in RightCosets( W, R ) do
                w := Representative( cos );
                if not ForAll( GeneratorsOfGroup( Q0 ), g -> w * g * w^-1 in R ) then continue; fi;
                A := ClosureGroup( ConjugateGroup( K, w ), Q0 );
                if FS_PPart( Size( A ), p ) <> Size( T ) then continue; fi;
                if Size( d.NKT ) * Size( A ) / Size( K ) <> Size( AutB ) then continue; fi;
                if ForAny( res, X -> Size( X ) = Size( A ) and X = A ) then continue; fi;
                Add( res, A );
            od;
            continue;
        fi;
        if restr <> fail then
            for Q in Qs do
                A := ClosureGroup( K, Q );
                if FS_PPart( Size( A ), p ) <> Size( T ) then continue; fi;
                if maxenough and Size( d.NKT ) * Size( A ) / Size( K ) <> Size( AutB ) then continue; fi;
                if ForAny( res, X -> Size( X ) = Size( A ) and X = A ) then continue; fi;
                Add( res, A );
            od;
            continue;
        fi;
        # without restriction groups the groups K Q depend only on K and the
        # key: they are kept in the closure data, with their N_A(T)
        # (FSSylowNormalizer), so that the later Borel subgroups find them
        # ready (forming and comparing them took minutes per Borel subgroup
        # for some groups of order 3^8).  Groups from different closures are
        # different (O^{p'}(K Q) = K), so only a closure equal to an earlier
        # one is skipped.
        if ForAny( doneK, X -> Size( X ) = Size( K ) and X = K ) then continue; fi;
        Add( doneK, K );
        # (for the FS_Options.closureKeyCache keys used last only: the Borel
        # subgroups come in increasing order, and the groups of all keys
        # together can fill the memory; but one Borel subgroup needs several
        # keys when the S-classes of an Aut(S)-class are treated at its
        # representative, FS_BorelCompatibleCandidatesAtRep, with different
        # |Aut_B(P)| for different S-classes)
        if not IsBound( d.As ) then d.As := rec( keys := [], lists := [] ); fi;
        pos := Position( d.As.keys, key );
        if pos = fail then
            As := [];
            for Q in Qs do
                A := ClosureGroup( K, Q );
                if FS_PPart( Size( A ), p ) <> Size( T ) then continue; fi;
                if ForAny( As, X -> Size( X ) = Size( A ) and X = A ) then continue; fi;
                # N_A(T) = N_K(T) Q
                if not HasFSSylowNormalizer( A ) then
                    NA := ClosureGroup( d.NKT, Q );
                    if Size( NA ) <> Size( d.NKT ) * Size( A ) / Size( K ) then
                        Error( "FS_CandidatesFromClosures: N_A(T) <> N_K(T) Q" );
                    fi;
                    SetFSSylowNormalizer( A, NA );
                fi;
                Add( As, A );
            od;
            Add( d.As.keys, key ); Add( d.As.lists, As );
            if Length( d.As.keys ) > FS_Options.closureKeyCache then
                Remove( d.As.keys, 1 ); Remove( d.As.lists, 1 );
            fi;
        else
            As := d.As.lists[pos];
            if pos < Length( d.As.keys ) then
                # the most recently used key goes last
                Remove( d.As.keys, pos ); Remove( d.As.lists, pos );
                Add( d.As.keys, key ); Add( d.As.lists, As );
            fi;
        fi;
        for A in As do
            if maxenough then
                if not HasFSSylowNormalizer( A ) then SetFSSylowNormalizer( A, Normalizer( A, T ) ); fi;
                if Size( FSSylowNormalizer( A ) ) <> Size( AutB ) then continue; fi;
            fi;
            Add( res, A );
        od;
    od;
    Info( InfoFusionSystems, 2, "FS_CandidatesFromClosures: ", Length( closures ), " closures, ", Length( res ), " candidates (maxenough = ", maxenough, ")" );
    return res;
end;
