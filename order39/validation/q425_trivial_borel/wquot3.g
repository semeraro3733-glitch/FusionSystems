#############################################################################
##
##  wquot3.g  (14 December 2026, 17:10 UTC)
##
##  wquot2.g with one more change in FS_BorelCompatibleCandidates, for a proto-essential P that is not "maxenough"
##  (candidates from a plain list): for each candidate A the package takes ALL subgroups sw of N_A(T) of order
##  |Aut_B(P)| containing T (T = Aut_S(P)), and for each sw with sw^w = Aut_B(P) for some w in W = N_{Aut(P)}(T) it
##  adds the conjugates A^(w n), n in N_W(Aut_B(P)), that pass FS_CoreCompatible.  Here only representatives of the
##  N_A(T)-classes of these subgroups are taken.  This gives the same candidates: if sw' = sw^a with a in N_A(T)
##  (a subgroup of A and of W), the elements w' of W with sw'^w' = Aut_B(P) are those of a^-1 w N_W(Aut_B(P)), and
##  A^(a^-1 w m n) = A^(w m n) because a lies in A; so sw' gives the same set { A^(w n) : n in N_W(Aut_B(P)) }.
##  p9.30807 (Borel 7, the class of order 729 with 311 candidates): up to 547 subgroups sw for one candidate A of
##  order 23040, about 1.5 minutes each (validation/p9_30807/run_hb5.out).
##
##  The representatives: T is normal in N_A(T), so these subgroups correspond to the subgroups of order
##  |Aut_B(P)|/|T| of Q = N_A(T)/T; for Q soluble they come from SubgroupsSolvableGroup with
##  ExactSizeConsiderFunction (representatives up to Q-conjugacy), otherwise from the classes of subgroups of N_A(T).
##  With FS39_WQ3_CHECK = k > 0 (before reading), the first k calls also compute the package's list and check that
##  each of its subgroups is N_A(T)-conjugate to exactly one representative (an Error otherwise).
##  FS39_WQ3_STATS counts the calls, the representatives and (check mode) the package's subgroups.
##
##  Read after scripts/stage2.g; reads wquot2.g (and so wquot.g) if it was not read.
##
#############################################################################

if not IsBound( FS39_WQ2_BorelCompatibleCandidates ) then
    Read( FS39_Path( "validation/q425_trivial_borel/wquot2.g" ) );
fi;
if not IsBound( FS39_WQ3_CHECK ) then FS39_WQ3_CHECK := 0; fi;
FS39_WQ3_STATS := rec( calls := 0, soluble := 0, lattice := 0, reps := 0, checked := 0, all := 0 );

FS39_WQ3_Subs := function( NA, T, AutB )
    local n, hom, Q, reps, old;
    FS39_WQ3_STATS.calls := FS39_WQ3_STATS.calls + 1;
    n := Size( AutB ) / Size( T );
    hom := NaturalHomomorphismByNormalSubgroupNC( NA, T );
    Q := ImagesSource( hom );
    if IsInt( n ) and IsSolvableGroup( Q ) then
        FS39_WQ3_STATS.soluble := FS39_WQ3_STATS.soluble + 1;
        reps := SubgroupsSolvableGroup( Q, rec( consider := ExactSizeConsiderFunction( n ) ) );
        reps := Filtered( reps, U -> Size( U ) = n );
        reps := List( reps, U -> PreImagesSet( hom, U ) );
    else
        FS39_WQ3_STATS.lattice := FS39_WQ3_STATS.lattice + 1;
        reps := Filtered( List( ConjugacyClassesSubgroups( NA ), Representative ),
                          U -> Size( U ) = Size( AutB ) and IsSubset( U, T ) );
    fi;
    FS39_WQ3_STATS.reps := FS39_WQ3_STATS.reps + Length( reps );
    if FS39_WQ3_STATS.checked < FS39_WQ3_CHECK then
        FS39_WQ3_STATS.checked := FS39_WQ3_STATS.checked + 1;
        # the package's list
        old := Filtered( List( ConjugacyClassesSubgroups( NA ), Representative ), U -> Size( U ) = Size( AutB ) );
        old := Concatenation( List( old, U -> AsList( ConjugacyClassSubgroups( NA, U ) ) ) );
        old := Filtered( old, U -> IsSubset( U, T ) );
        FS39_WQ3_STATS.all := FS39_WQ3_STATS.all + Length( old );
        if ForAny( reps, U -> Size( U ) <> Size( AutB ) or not IsSubset( U, T ) or not IsSubset( NA, U ) ) then
            Error( "wquot3.g: a representative of the wrong kind" );
        fi;
        if ForAny( old, U -> Number( reps, V -> IsConjugate( NA, U, V ) ) <> 1 ) then
            Error( "wquot3.g: the representatives do not match the package's subgroups" );
        fi;
    fi;
    return reps;
end;

# copy of FS_BorelCompatibleCandidates (FusionSystems 1.2.11) as in wquot2.g (the two tests marked "wquot2.g"), with
# the subgroups sw up to N_A(T)-conjugacy (marked "wquot3.g")
FS39_WQ3_BorelCompatibleCandidates := function( arg )
    local F0, P, classcands, maxenough, bound, S, p, h, M, T, W, AutB, res, A, NA, subs, sw, w, NW, n, cand, found, tr, fr,
          restr, Ykeys, Ybuckets, done, Res, cls, Y, key, pos, NY, inv, ninv, invB, wcs, c;
    F0 := arg[1]; P := arg[2]; classcands := arg[3]; maxenough := arg[4];
    bound := fail;
    if Length( arg ) > 4 then bound := arg[5]; fi;
    if maxenough then bound := fail; fi;
    if IsRecord( bound ) and IsBound( bound.kind ) and bound.kind in [ "overgroups", "normaliser" ] then
        restr := FS_OvergroupRestrictions( F0, P, bound );
        if restr = fail then bound := fail; else bound := rec( kind := "restrictions", restr := restr ); fi;
    fi;
    if IsRecord( classcands ) and IsBound( classcands.kind ) and classcands.kind = "closures" then
        fr := fail;
        if maxenough then
            fr := FS_MaxenoughClosureCandidates( F0, P, classcands.closures );
            if fr <> fail then fr := Filtered( fr, A -> FS_CoreCompatible( F0, P, A ) ); fi;
        fi;
        if not maxenough and IsRecord( bound ) and IsBound( bound.kind ) and bound.kind = "restrictions" then
            fr := FS_RestrictedClosureCandidates( F0, P, classcands.closures, bound.restr );
        fi;
        if fr = fail then
            fr := FS_BorelCompatibleCandidates( F0, P, FS_CandidatesFromClosures( F0, P, classcands.closures, maxenough, bound ), maxenough, bound );
        fi;
        if Length( classcands.extra ) > 0 then
            for A in FS_BorelCompatibleCandidates( F0, P, classcands.extra, maxenough, bound ) do
                if not ForAny( fr, K -> Size( K ) = Size( A ) and K = A ) then Add( fr, A ); fi;
            od;
        fi;
        return fr;
    fi;
    if IsRecord( classcands ) then
        fr := FS_BorelCompatibleFrameCandidates( F0, P, classcands, maxenough );
        if Length( classcands.extra ) > 0 then
            for A in FS_BorelCompatibleCandidates( F0, P, classcands.extra, maxenough ) do
                if not ForAny( fr, K -> Size( K ) = Size( A ) and K = A ) then Add( fr, A ); fi;
            od;
        fi;
        return fr;
    fi;
    restr := fail;
    if IsRecord( bound ) and IsBound( bound.kind ) and bound.kind = "restrictions" then restr := bound.restr; fi;
    S := F0!.S; p := F0!.p;
    h := FS_AutHandle( P );
    M := h.model;
    T := FS_AutSubgroup( h, FS_AutSGenerators( F0, P ) );
    AutB := FS_AutSubgroup( h, FS_AutBGenerators( F0, P ) );
    # N_{Aut(P)}(T) is the same for every Borel subgroup (cached in the handle)
    if IsBound( h.closureNT ) and h.closureNT.T = T then
        W := h.closureNT.W;
    else
        W := Normalizer( M, T );
        h.closureNT := rec( T := T, W := W );
    fi;
    NW := fail; invB := fail; wcs := [];
    res := [];
    # with restriction groups: the candidates found, by N_A(T) (sorted keys)
    Ykeys := []; Ybuckets := [];
    for A in classcands do
        if HasFSSylowNormalizer( A ) then
            NA := FSSylowNormalizer( A );
        else
            NA := Normalizer( A, T );
            SetFSSylowNormalizer( A, NA );
        fi;
        if Size( NA ) mod Size( AutB ) <> 0 then continue; fi;
        if restr <> fail and Size( NA ) <= 5000 and ForAll( restr, X -> Size( X ) <= 20000 ) then
            # the conjugates A^g, g in W, with Aut_B(P) <= N_{A^g}(T) <= Res for
            # some restriction group Res: for each subgroup Y of a Res with
            # Aut_B(P) <= Y and Y = NA^g, the conjugates of A^g under N_W(Y)
            # (subgroups Y are compared by their sorted element lists)
            inv := Collected( List( AsList( NA ), Order ) );
            done := [];
            ninv := 0;
            for Res in restr do
                if Size( Res ) mod Size( NA ) <> 0 then continue; fi;
                if Size( Res ) = Size( NA ) then
                    cls := [ Res ];
                else
                    cls := Filtered( List( ConjugacyClassesSubgroups( Res ), Representative ), U -> Size( U ) = Size( NA ) );
                    cls := Concatenation( List( cls, U -> AsList( ConjugacyClassSubgroups( Res, U ) ) ) );
                fi;
                for Y in cls do
                    if not IsSubset( Y, AutB ) then continue; fi;
                    key := AsSSortedList( Y );
                    if key in done then continue; fi;
                    AddSet( done, key );
                    if Collected( List( key, Order ) ) <> inv then continue; fi;
                    # wquot2.g: the exact test of wquot.g first (T is a normal Sylow p-subgroup of NA)
                    if FS39_WQ2_Conj( h.closureNT, NA, Y, p ) = false then continue; fi;
                    w := RepresentativeAction( W, NA, Y );
                    if w = fail then continue; fi;
                    ninv := ninv + 1;
                    cand := ConjugateSubgroup( A, w );
                    NY := Normalizer( W, Y );
                    tr := RightTransversal( NY, Normalizer( NY, cand ) );
                    pos := PositionSorted( Ykeys, key );
                    if pos > Length( Ykeys ) or Ykeys[pos] <> key then
                        Add( Ykeys, key, pos ); Add( Ybuckets, [], pos );
                    fi;
                    for n in tr do
                        found := ConjugateSubgroup( cand, n );
                        if ForAny( Ybuckets[pos], K -> K = found ) then continue; fi;
                        Add( Ybuckets[pos], found );
                        if FS_CoreCompatible( F0, P, found ) then Add( res, found ); fi;
                    od;
                od;
            od;
            Info( InfoFusionSystems, 3, "FS_BorelCompatibleCandidates: |A| = ", Size( A ), ", |N_A(T)| = ", Size( NA ), ": ", ninv,
                  " W-conjugates of N_A(T) in the ", Length( restr ), " restriction groups, ", Length( res ), " candidates so far" );
            continue;
        fi;
        if maxenough then
            if Size( NA ) <> Size( AutB ) then continue; fi;
            subs := [ NA ];
        else
            # the subgroups of NA of order |AutB| containing T, up to NA-conjugacy (wquot3.g; the package takes all
            # of them): sw and sw^a, a in NA <= A, give the same candidates A^(w n), n in N_W(Aut_B(P))
            subs := FS39_WQ3_Subs( NA, T, AutB );
        fi;
        Info( InfoFusionSystems, 3, "FS_BorelCompatibleCandidates: |A| = ", Size( A ), ", |N_A(T)| = ", Size( NA ), ", ", Length( subs ), " subgroups of N_A(T) of order |Aut_B(P)| = ", Size( AutB ), ", |W| = ", Size( W ) );
        for sw in subs do
            if maxenough then
                # (a group N_A(T) whose invariant differs from that of Aut_B(P)
                # is not W-conjugate to it: it is skipped without the conjugacy
                # tests of the registry, FS_LayerInvariant)
                if not FS_SameLayerInvariant( h, sw, AutB ) then continue; fi;
                # sw = N_A(T): its W-class is registered once for A
                # (FS_SylowNormalizerClass), so that one conjugacy test per
                # class and Borel subgroup suffices (instead of one per
                # candidate: hundreds of candidates, all Borel subgroups)
                c := FS_SylowNormalizerClass( h, A, sw );
                if not IsBound( wcs[ c.c ] ) then
                    if not FS_SameLayerInvariant( h, c.reg.reps[ c.c ], AutB ) then
                        wcs[ c.c ] := fail;
                    else
                        wcs[ c.c ] := RepresentativeAction( W, c.reg.reps[ c.c ], AutB );
                    fi;
                fi;
                if wcs[ c.c ] = fail then continue; fi;
                w := c.w * wcs[ c.c ];
            else
                # wquot2.g: the exact test of wquot.g first (T is a normal Sylow p-subgroup of sw and of Aut_B(P))
                if FS39_WQ2_Conj( h.closureNT, sw, AutB, p ) = false then continue; fi;
                w := RepresentativeAction( W, sw, AutB );
                if w = fail then continue; fi;
            fi;
            cand := ConjugateSubgroup( A, w );
            # all conjugates cand^n, n in NW, modulo the normalizer of cand
            if NW = fail then
                NW := Normalizer( W, AutB );
                Info( InfoFusionSystems, 3, "FS_BorelCompatibleCandidates: |N_W(Aut_B(P))| = ", Size( NW ) );
            fi;
            tr := RightTransversal( NW, Normalizer( NW, cand ) );
            Info( InfoFusionSystems, 3, "FS_BorelCompatibleCandidates:   ", Length( tr ), " conjugates under N_W(Aut_B(P)), ", Length( res ), " candidates so far" );
            for n in tr do
                found := ConjugateSubgroup( cand, n );
                # large restriction groups: test the extension axiom directly
                if restr <> fail and not ForAny( restr, X -> IsSubset( X, Normalizer( found, T ) ) ) then continue; fi;
                if ForAny( res, K -> K = found ) then continue; fi;
                if FS_CoreCompatible( F0, P, found ) then Add( res, found ); fi;
            od;
        od;
    od;
    return res;
end;
if not IsBound( FS39_WQ3_OrigBorelCompatibleCandidates ) then
    FS39_WQ3_OrigBorelCompatibleCandidates := FS_BorelCompatibleCandidates;
    MakeReadWriteGlobal( "FS_BorelCompatibleCandidates" );
    FS_BorelCompatibleCandidates := FS39_WQ3_BorelCompatibleCandidates;
    MakeReadOnlyGlobal( "FS_BorelCompatibleCandidates" );
fi;
