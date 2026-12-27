#############################################################################
##
##  wquot4.g  (15 December 2026, 01:06 UTC)
##
##  wquot3.g with one more change in FS_BorelCompatibleCandidates: the subgroup N_X(T) (T = Aut_S(P)) of each
##  conjugate X = A^(w n) that is tested is given to FS_CoreCompatible, which otherwise computes it as
##  Normalizer( X, T ) for every conjugate.  All the elements w and n of the function lie in W = N_M(T) (M the model
##  of Aut(P)): w conjugates a subgroup of N_A(T), or N_A(T) itself, into Aut_B(P) or into a subgroup Y of a
##  restriction group (RepresentativeAction in W, or a product of such elements in the maxenough case,
##  FS_SylowNormalizerClass), and n runs through a transversal in N_W(Aut_B(P)) or in N_W(Y).  As T^w = T and
##  T^n = T, N_(A^(w n))(T) = N_A(T)^(w n).  So the function sets the attribute FSSylowNormalizer of the conjugate to
##  N_A(T)^(w n) (with restriction groups: to Y, as N_A(T)^w = Y and n normalizes Y), which is the group that
##  FS_CoreCompatible would compute; it also uses this group in the extension-axiom test with large restriction
##  groups, where the package computes Normalizer( found, T ).  The candidates are the same.
##
##  Why: helper A's p9.34830 (149 Borel subgroups, 91 of them with two or three classes of order 729 that are not
##  maxenough, 311 candidates each).  In Borel subgroup 19, the first class of order 729 tests 81 to 972 conjugates
##  per candidate (|N_W(Aut_B(P))| = 4478976), about 10 ms each, most of it in Normalizer( X, T ) for groups X of
##  order up to 23040 and more, each a new subgroup of the model.
##
##  With FS39_WQ4_CHECK = k > 0 (before reading), the first k conjugates also compute Normalizer( X, T ) and compare
##  it with the group set here (an Error on a difference).  FS39_WQ4_STATS counts the conjugates and the checks.
##
##  Read after scripts/stage2.g and scripts/stage2_wq.g (it reads wquot3.g if that was not read).
##
#############################################################################

if not IsBound( FS39_WQ3_BorelCompatibleCandidates ) then
    Read( FS39_Path( "validation/q425_trivial_borel/wquot3.g" ) );
fi;
if not IsBound( FS39_WQ4_CHECK ) then FS39_WQ4_CHECK := 0; fi;
FS39_WQ4_STATS := rec( set := 0, had := 0, checked := 0 );

# give X its normalizer of T (the group NT, equal to N_X(T) by the argument above)
FS39_WQ4_SetNT := function( X, T, NT )
    if HasFSSylowNormalizer( X ) then
        FS39_WQ4_STATS.had := FS39_WQ4_STATS.had + 1;
        return;
    fi;
    if FS39_WQ4_STATS.checked < FS39_WQ4_CHECK then
        FS39_WQ4_STATS.checked := FS39_WQ4_STATS.checked + 1;
        if Normalizer( X, T ) <> NT then
            Error( "wquot4.g: N_X(T) differs from the conjugate of N_A(T)" );
        fi;
    fi;
    SetFSSylowNormalizer( X, NT );
    FS39_WQ4_STATS.set := FS39_WQ4_STATS.set + 1;
end;

# copy of FS39_WQ3_BorelCompatibleCandidates (wquot3.g) with N_X(T) given to the conjugates X (marked "wquot4.g")
FS39_WQ4_BorelCompatibleCandidates := function( arg )
    local F0, P, classcands, maxenough, bound, S, p, h, M, T, W, AutB, res, A, NA, subs, sw, w, NW, n, cand, found, tr, fr,
          restr, Ykeys, Ybuckets, done, Res, cls, Y, key, pos, NY, inv, ninv, invB, wcs, c, NAc, NF;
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
                        # wquot4.g: N_found(T) = Y, since N_A(T)^w = Y and w, n lie in W = N_M(T), n in N_W(Y)
                        FS39_WQ4_SetNT( found, T, Y );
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
            # wquot4.g: N_cand(T) = N_A(T)^w, since w lies in W = N_M(T)
            NAc := ConjugateSubgroup( NA, w );
            # all conjugates cand^n, n in NW, modulo the normalizer of cand
            if NW = fail then
                NW := Normalizer( W, AutB );
                Info( InfoFusionSystems, 3, "FS_BorelCompatibleCandidates: |N_W(Aut_B(P))| = ", Size( NW ) );
            fi;
            tr := RightTransversal( NW, Normalizer( NW, cand ) );
            Info( InfoFusionSystems, 3, "FS_BorelCompatibleCandidates:   ", Length( tr ), " conjugates under N_W(Aut_B(P)), ", Length( res ), " candidates so far" );
            for n in tr do
                found := ConjugateSubgroup( cand, n );
                # wquot4.g: N_found(T) = N_A(T)^(w n), since w and n lie in W = N_M(T)
                NF := ConjugateSubgroup( NAc, n );
                FS39_WQ4_SetNT( found, T, NF );
                # large restriction groups: test the extension axiom directly
                if restr <> fail and not ForAny( restr, X -> IsSubset( X, NF ) ) then continue; fi;
                if ForAny( res, K -> K = found ) then continue; fi;
                if FS_CoreCompatible( F0, P, found ) then Add( res, found ); fi;
            od;
        od;
    od;
    return res;
end;
if not IsBound( FS39_WQ4_Installed ) then
    FS39_WQ4_Installed := true;
    MakeReadWriteGlobal( "FS_BorelCompatibleCandidates" );
    FS_BorelCompatibleCandidates := FS39_WQ4_BorelCompatibleCandidates;
    MakeReadOnlyGlobal( "FS_BorelCompatibleCandidates" );
fi;
Print( "#I wquot4.g read: FS_BorelCompatibleCandidates gives N_X(T) to the conjugates (FS39_WQ4_CHECK = ", FS39_WQ4_CHECK, ")\n" );
