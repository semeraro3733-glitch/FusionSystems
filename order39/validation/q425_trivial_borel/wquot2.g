#############################################################################
##
##  wquot2.g  (14 December 2026)
##
##  The exact W-conjugacy test of wquot.g (Lemma 4 of notes.md) also before the two calls of RepresentativeAction
##  in FS_BorelCompatibleCandidates that wquot.g does not reach:
##   * the candidates of a proto-essential P that is not "maxenough", from a plain list (not closures):
##     w := RepresentativeAction( W, sw, Aut_B(P) ) for every subgroup sw of N_A(T) of order |Aut_B(P)| containing
##     T, for every candidate A.  No invariant test precedes it.  T = Aut_S(P) is a normal Sylow p-subgroup of sw
##     (sw <= N_A(T), |sw| = |Aut_B(P)|) and of Aut_B(P).
##   * with restriction groups: w := RepresentativeAction( W, N_A(T), Y ), after a test of the element orders.
##  p9.30807 (Borel 7/34, |Out_F(S)| = 4, a proto-essential of order 729 with 311 classes of candidates, not
##  maxenough once the class of order 6561 has candidates) grew by about 100-150 MB a minute in that class, with no
##  output at InfoFusionSystems level 2 (validation/p9_30807/run_hb3.out, run_hb4.out); so did p9.42112 at helper C
##  (the same pattern, 311 and 0 classes of candidates for the two classes of order 729).  A RepresentativeAction in W
##  that has to fail enumerates a W-orbit.
##
##  FS39_WQ2_Conj( r, X, Y, p ), with r = rec( T, W ), T a normal Sylow p-subgroup of X:
##   * false if T is not a normal subgroup of Y: if X^w = Y with w in W = N(T), then T = T^w is normal in Y;
##   * otherwise the test of wquot.g (true, false, or fail where the lemma does not apply, e.g. W not soluble).
##  In the check mode of wquot.g (FS39_WQ_CHECK) the first answers are compared with RepresentativeAction( W, X, Y ).
##  FS_BorelCompatibleCandidates is replaced by a copy of the package function (FusionSystems 1.2.11,
##  lib/candidates.gi, sha256 prefix 9e3a7b8c0c047959) with the two tests added (lines marked "wquot2.g").  Only
##  negative answers are used: a positive one still goes to RepresentativeAction, which then succeeds.
##
##  Read after scripts/stage2.g; reads wquot.g if it was not read.
##
#############################################################################

if not IsBound( FS39_WQ_Conj ) then
    Read( FS39_Path( "validation/q425_trivial_borel/wquot.g" ) );
fi;
if PackageInfo( "FusionSystems" )[1].Version <> "1.2.11" then
    Error( "wquot2.g: the copy of FS_BorelCompatibleCandidates is from FusionSystems 1.2.11" );
fi;
FS39_WQ2_STATS := rec( calls := 0, notnormal := 0, exact := 0, notapplicable := 0 );

FS39_WQ2_Conj := function( r, X, Y, p )
    local T, res, old;
    T := r.T;
    FS39_WQ2_STATS.calls := FS39_WQ2_STATS.calls + 1;
    if FS39_WQ_NormalSylow( T, X, p ) and Size( X ) = Size( Y ) and not ( IsSubset( Y, T ) and IsNormal( Y, T ) ) then
        FS39_WQ2_STATS.notnormal := FS39_WQ2_STATS.notnormal + 1;
        if FS39_WQ_STATS.checked < FS39_WQ_CHECK then
            FS39_WQ_STATS.checked := FS39_WQ_STATS.checked + 1;
            old := RepresentativeAction( r.W, X, Y ) <> fail;
            if old then Error( "wquot2.g: T not normal in Y, but X and Y conjugate in W" ); fi;
        fi;
        return false;
    fi;
    res := FS39_WQ_Conj( r, X, Y, p );
    if res = fail then
        FS39_WQ2_STATS.notapplicable := FS39_WQ2_STATS.notapplicable + 1;
    else
        FS39_WQ2_STATS.exact := FS39_WQ2_STATS.exact + 1;
    fi;
    return res;
end;

# copy of FS_BorelCompatibleCandidates (FusionSystems 1.2.11, lib/candidates.gi), with the two tests marked "wquot2.g"
FS39_WQ2_BorelCompatibleCandidates := function( arg )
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
            # the subgroups of NA of order |AutB| containing T
            subs := Filtered( List( ConjugacyClassesSubgroups( NA ), Representative ), U -> Size( U ) = Size( AutB ) );
            subs := Concatenation( List( subs, U -> AsList( ConjugacyClassSubgroups( NA, U ) ) ) );
            subs := Filtered( subs, U -> IsSubset( U, T ) );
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
if not IsBound( FS39_WQ2_OrigBorelCompatibleCandidates ) then
    FS39_WQ2_OrigBorelCompatibleCandidates := FS_BorelCompatibleCandidates;
    MakeReadWriteGlobal( "FS_BorelCompatibleCandidates" );
    FS_BorelCompatibleCandidates := FS39_WQ2_BorelCompatibleCandidates;
    MakeReadOnlyGlobal( "FS_BorelCompatibleCandidates" );
fi;
