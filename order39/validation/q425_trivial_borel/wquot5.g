#############################################################################
##
##  wquot5.g  (15 December 2026, 01:40 UTC)
##
##  wquot4.g with one more change in FS_BorelCompatibleCandidates: the three calls RepresentativeAction( W, X, Y )
##  (X = N_A(T) and Y a subgroup of a restriction group; X a class representative of N_A(T) and Y = Aut_B(P) in the
##  maxenough case; X = sw <= N_A(T) and Y = Aut_B(P) otherwise) are replaced by FS39_WQ5_Conjugator.  In all three
##  T = Aut_S(P) is a normal Sylow p-subgroup of X and of Y (or the function falls back to RepresentativeAction), and
##  W = N_M(T) is soluble here.  The conjugating element is then built as in the proof of the lemma of wquot.g:
##   * Q = O_p(W) in the pc group W^iso; H_X, H_Y Hall p'-subgroups of X, Y; a conjugating element bar(w) of their
##     images in W/Q (RepresentativeAction in the small pc group W/Q), or fail: then X and Y are not conjugate in W
##     (the lemma);
##   * w1 a preimage of bar(w); H_X^w1 and H_Y are complements of the normal p-subgroup Q of K = Q H_Y, so they are
##     conjugate by an element c of K (Schur-Zassenhaus), found by RepresentativeAction in the pc group K;
##   * w = (w1 c)^(iso^-1): H_X^w = H_Y and T^w = T, so X^w = T H_Y = Y.
##  Every element found is checked (X^w = Y, an Error otherwise), so a wrong element cannot pass.  The answer fail
##  is the one of the exact test of wquot.g.  With FS39_WQ5_CHECK = k > 0 (before reading), the first k calls also
##  run RepresentativeAction( W, X, Y ) and compare whether an element exists (an Error on a difference).
##
##  Why: p9.34830, Borel subgroup 19, second class of order 729 (|Aut_B(P)| = 18): for a candidate of order 2880 and
##  a subgroup sw of order 18 that the exact test found conjugate to Aut_B(P), RepresentativeAction( W, sw,
##  Aut_B(P) ) in the permutation group W (|W| = 3265173504) ran for minutes (the partition backtrack of
##  ConjugatorPermGroup), where the calls of the first class took 30 to 40 ms (validation/borel_split/notes.md).
##
##  The function is written by make_wquot5.py from the one of wquot4.g; only the three calls differ.
##  Read after scripts/stage2.g and scripts/stage2_wq.g (it reads wquot4.g if that was not read).
##
#############################################################################

if not IsBound( FS39_WQ4_BorelCompatibleCandidates ) then
    Read( FS39_Path( "validation/q425_trivial_borel/wquot4.g" ) );
fi;
if not IsBound( FS39_WQ5_CHECK ) then FS39_WQ5_CHECK := 0; fi;
FS39_WQ5_STATS := rec( calls := 0, pc := 0, notconj := 0, fallback := 0, checked := 0, ms := 0 );

# an element w of W = r.W with X^w = Y, or fail if X and Y are not conjugate in W (r = rec( T, W ) as in wquot.g)
FS39_WQ5_Conjugator := function( r, X, Y, p )
    local t, T, q, primes, HX, HY, a, b, wb, w1, Q, K, c, w, old;
    t := Runtime();
    FS39_WQ5_STATS.calls := FS39_WQ5_STATS.calls + 1;
    T := r.T;
    if Size( X ) <> Size( Y ) then return fail; fi;
    q := fail;
    if FS39_WQ_NormalSylow( T, X, p ) and FS39_WQ_NormalSylow( T, Y, p ) and IsSolvableGroup( X ) and IsSolvableGroup( Y ) then
        q := FS39_WQ_Quotient( r, p );
    fi;
    if q = fail then
        FS39_WQ5_STATS.fallback := FS39_WQ5_STATS.fallback + 1;
        return RepresentativeAction( r.W, X, Y );
    fi;
    primes := Filtered( PrimeDivisors( Size( X ) ), l -> l <> p );
    if Length( primes ) = 0 then
        # X = T = Y
        w := One( r.W );
    else
        HX := HallSubgroup( X, primes );
        HY := HallSubgroup( Y, primes );
        if HX = fail or HY = fail or Size( HX ) * Size( T ) <> Size( X ) or Size( HY ) * Size( T ) <> Size( Y ) then
            Error( "wquot5.g: no Hall p'-subgroup" );
        fi;
        HX := Image( q.iso, HX );
        HY := Image( q.iso, HY );
        a := Image( q.hom, HX );
        b := Image( q.hom, HY );
        wb := RepresentativeAction( q.Wbar, a, b );
        if wb = fail then
            FS39_WQ5_STATS.notconj := FS39_WQ5_STATS.notconj + 1;
            if FS39_WQ5_STATS.checked < FS39_WQ5_CHECK then
                FS39_WQ5_STATS.checked := FS39_WQ5_STATS.checked + 1;
                old := RepresentativeAction( r.W, X, Y );
                if old <> fail then Error( "wquot5.g: not conjugate in W/O_p(W), but conjugate in W" ); fi;
            fi;
            FS39_WQ5_STATS.ms := FS39_WQ5_STATS.ms + Runtime() - t;
            return fail;
        fi;
        w1 := PreImagesRepresentative( q.hom, wb );
        Q := KernelOfMultiplicativeGeneralMapping( q.hom );
        K := ClosureGroup( Q, HY );
        c := RepresentativeAction( K, ConjugateSubgroup( HX, w1 ), HY );
        if c = fail then Error( "wquot5.g: two complements of O_p(W) in K are not conjugate" ); fi;
        w := PreImagesRepresentative( q.iso, w1 * c );
    fi;
    if ConjugateSubgroup( X, w ) <> Y then Error( "wquot5.g: the element found does not conjugate X to Y" ); fi;
    FS39_WQ5_STATS.pc := FS39_WQ5_STATS.pc + 1;
    if FS39_WQ5_STATS.checked < FS39_WQ5_CHECK then
        FS39_WQ5_STATS.checked := FS39_WQ5_STATS.checked + 1;
        old := RepresentativeAction( r.W, X, Y );
        if old = fail then Error( "wquot5.g: conjugate by the element found, but RepresentativeAction says no" ); fi;
    fi;
    FS39_WQ5_STATS.ms := FS39_WQ5_STATS.ms + Runtime() - t;
    return w;
end;

FS39_WQ5_BorelCompatibleCandidates := function( arg )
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
                    w := FS39_WQ5_Conjugator( h.closureNT, NA, Y, p );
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
                        wcs[ c.c ] := FS39_WQ5_Conjugator( h.closureNT, c.reg.reps[ c.c ], AutB, p );
                    fi;
                fi;
                if wcs[ c.c ] = fail then continue; fi;
                w := c.w * wcs[ c.c ];
            else
                # wquot2.g: the exact test of wquot.g first (T is a normal Sylow p-subgroup of sw and of Aut_B(P))
                if FS39_WQ2_Conj( h.closureNT, sw, AutB, p ) = false then continue; fi;
                w := FS39_WQ5_Conjugator( h.closureNT, sw, AutB, p );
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
if not IsBound( FS39_WQ5_Installed ) then
    FS39_WQ5_Installed := true;
    MakeReadWriteGlobal( "FS_BorelCompatibleCandidates" );
    FS_BorelCompatibleCandidates := FS39_WQ5_BorelCompatibleCandidates;
    MakeReadOnlyGlobal( "FS_BorelCompatibleCandidates" );
fi;
Print( "#I wquot5.g read: FS_BorelCompatibleCandidates with the conjugating elements from W/O_p(W) (FS39_WQ4_CHECK = ",
       FS39_WQ4_CHECK, ", FS39_WQ5_CHECK = ", FS39_WQ5_CHECK, ")\n" );
