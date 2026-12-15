#############################################################################
##
##  wquot4t.g  (15 December 2026)  diagnostic: wquot4.g with timers
##
##  The function of wquot4.g (FS39_WQ4_BorelCompatibleCandidates) with Runtime() timers around the steps of the
##  plain-list branch for each candidate A, written by make_wquot4t.py: the subgroups sw of N_A(T) (FS39_WQ3_Subs),
##  the exact W-conjugacy test (FS39_WQ2_Conj), RepresentativeAction( W, sw, Aut_B(P) ), Normalizer( N_W(Aut_B(P)),
##  A^w ) with its right transversal, and the loop over the conjugates.  One line per candidate at InfoFusionSystems
##  level 3 ("FS39_WQ4T: ..."), totals in FS39_WQ4T_TOTAL.  Nothing else changes: the statements of wquot4.g are
##  kept as they are; only the timers, the line and the totals are added.  With FS39_WQ4T_STEPS = true (set before
##  reading, or later), a line "#T4 c|r|n|l" before each exact test, RepresentativeAction, normalizer and loop,
##  so that a step that takes long can be seen while it runs (with time-stamped output).
##
##  Read after wquot4.g (it reads wquot4.g if that was not read), and before validation/borel_split/dbg_bcc.g.
##
#############################################################################

if not IsBound( FS39_WQ4_BorelCompatibleCandidates ) then
    Read( FS39_Path( "validation/q425_trivial_borel/wquot4.g" ) );
fi;
FS39_WQ4T_TOTAL := rec( cands := 0, subs := 0, conj := 0, repact := 0, norm := 0, loop := 0, nconj := 0 );
if not IsBound( FS39_WQ4T_STEPS ) then FS39_WQ4T_STEPS := false; fi;

FS39_WQ4T_BorelCompatibleCandidates := function( arg )
    local F0, P, classcands, maxenough, bound, S, p, h, M, T, W, AutB, res, A, NA, subs, sw, w, NW, n, cand, found, tr, fr,
          restr, Ykeys, Ybuckets, done, Res, cls, Y, key, pos, NY, inv, ninv, invB, wcs, c, NAc, NF, tt, tq, tm, ta, tk;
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
        ta := Runtime(); tm := rec( subs := 0, conj := 0, repact := 0, norm := 0, loop := 0, nconj := 0 );
        if maxenough then
            if Size( NA ) <> Size( AutB ) then continue; fi;
            subs := [ NA ];
        else
            # the subgroups of NA of order |AutB| containing T, up to NA-conjugacy (wquot3.g; the package takes all
            # of them): sw and sw^a, a in NA <= A, give the same candidates A^(w n), n in N_W(Aut_B(P))
            tt := Runtime(); subs := FS39_WQ3_Subs( NA, T, AutB ); tm.subs := tm.subs + Runtime() - tt;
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
                if FS39_WQ4T_STEPS then Print( "#T4 c ", Size( A ), "\n" ); fi;
                tt := Runtime(); tq := FS39_WQ2_Conj( h.closureNT, sw, AutB, p ); tm.conj := tm.conj + Runtime() - tt;
                if tq = false then continue; fi;
                if FS39_WQ4T_STEPS then Print( "#T4 r\n" ); fi;
                tt := Runtime(); w := RepresentativeAction( W, sw, AutB ); tm.repact := tm.repact + Runtime() - tt;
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
            if FS39_WQ4T_STEPS then Print( "#T4 n\n" ); fi;
            tt := Runtime(); tr := RightTransversal( NW, Normalizer( NW, cand ) ); tm.norm := tm.norm + Runtime() - tt;
            Info( InfoFusionSystems, 3, "FS_BorelCompatibleCandidates:   ", Length( tr ), " conjugates under N_W(Aut_B(P)), ", Length( res ), " candidates so far" );
            if FS39_WQ4T_STEPS then Print( "#T4 l ", Length( tr ), "\n" ); fi;
            tt := Runtime(); tm.nconj := tm.nconj + Length( tr );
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
            tm.loop := tm.loop + Runtime() - tt;
        od;
        Info( InfoFusionSystems, 3, "FS39_WQ4T: |A| = ", Size( A ), ": ", Runtime() - ta, " ms (subgroups sw ", tm.subs,
              ", exact test ", tm.conj, ", RepresentativeAction ", tm.repact, ", normalizer and transversal ", tm.norm,
              ", ", tm.nconj, " conjugates ", tm.loop, ")" );
        FS39_WQ4T_TOTAL.cands := FS39_WQ4T_TOTAL.cands + 1;
        for tk in RecNames( tm ) do FS39_WQ4T_TOTAL.(tk) := FS39_WQ4T_TOTAL.(tk) + tm.(tk); od;
    od;
    return res;
end;
if not IsBound( FS39_WQ4T_Installed ) then
    FS39_WQ4T_Installed := true;
    MakeReadWriteGlobal( "FS_BorelCompatibleCandidates" );
    FS_BorelCompatibleCandidates := FS39_WQ4T_BorelCompatibleCandidates;
    MakeReadOnlyGlobal( "FS_BorelCompatibleCandidates" );
fi;
Print( "#I wquot4t.g read: FS_BorelCompatibleCandidates of wquot4.g with timers (FS39_WQ4_CHECK = ", FS39_WQ4_CHECK, ")\n" );
