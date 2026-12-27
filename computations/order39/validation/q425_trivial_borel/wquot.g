#############################################################################
##
##  wquot.g  (14 December 2026)
##
##  An exact W-conjugacy test, in W/O_p(W), for the conjugacy tests of the package in W = N_{Aut(P)}(T) between
##  subgroups X, Y of the model of Aut(P) in which T is a normal Sylow p-subgroup (N_K(T) for closures K, N_A(T)
##  for candidates A, Aut_B(P) and its subgroups T C0).
##
##  Lemma.  Let T be a normal Sylow p-subgroup of X and of Y, X, Y <= M (the model of Aut(P)), W = N_M(T),
##  Q = O_p(W), and H_X, H_Y Hall p'-subgroups of X, Y (Schur-Zassenhaus; X, Y soluble).  Then:
##   (a) X and Y are conjugate in M if and only if they are conjugate in W: if X^m = Y, then T^m is a normal Sylow
##       p-subgroup of Y, so T^m = T and m is in W.
##   (b) X and Y are conjugate in W if and only if |X| = |Y| and the images of H_X and H_Y in W/Q are conjugate:
##       if X^w = Y, then H_X^w is a Hall p'-subgroup of Y, conjugate to H_Y in Y <= W; if bar(H_X)^bar(w) =
##       bar(H_Y), then H_X^w <= H_Y Q, so H_X^w and H_Y are complements of the normal p-subgroup Q of H_Y Q and
##       H_X^(w q) = H_Y for some q in Q; then X^(w q) = T H_X^(w q) = T H_Y = Y, as w q normalizes T.
##  So the test is exact, and W/Q is small.
##
##  Uses in the package (all of them tests whose negative answer means "not conjugate"):
##   * FS_SameLayerInvariant( h, Y1, Y2 ) (candidates.gi): "false if they cannot be conjugate in the model"; it
##     precedes RepresentativeAction( W, ., . ) in FS_ClosureMeetsAutB, FS_SylowNormalizerClass and
##     FS_BorelCompatibleCandidates.  Replaced by: the package test, and then, if T = h.closureNT.T is a normal
##     Sylow p-subgroup of Y1 and Y2, the exact test above.  So these RepresentativeAction calls run only for
##     conjugate pairs (a search that has to fail can take very long: p9.30641, validation/p9_30641/probe7.out).
##   * FS_ClosureMeetsAutB( h, NKT, T, AutB ): a boolean; replaced by the same function with the exact test in
##     place of RepresentativeAction, after the package's invariant test (the RepresentativeAction path is kept
##     where the exact test does not apply).
##  The positive answers still go to RepresentativeAction in the package (it needs the conjugating element); a
##  search that succeeds is usually short, one that has to fail enumerates an orbit of W.
##
##  FS39_WQ_CHECK (validation): a non-negative integer c; the first c applications of the exact test are compared
##  with RepresentativeAction( W, Y1, Y2 ) (Error on a difference).  Counters in FS39_WQ_STATS.
##
#############################################################################

if not IsBound( FS39_WQ_CHECK ) then FS39_WQ_CHECK := 0; fi;
FS39_WQ_STATS := rec( applied := 0, conj := 0, notconj := 0, notapplicable := 0, checked := 0, ms := 0 );

# the quotient W -> W/O_p(W) for r = rec( T, W ), kept in r.wq (fail if W is not soluble)
FS39_WQ_Quotient := function( r, p )
    local iso, Wpc, Q, hom;
    if IsBound( r.wq ) then return r.wq; fi;
    if not IsSolvableGroup( r.W ) then r.wq := fail; return fail; fi;
    iso := IsomorphismPcGroup( r.W );
    Wpc := Image( iso );
    Q := PCore( Wpc, p );
    hom := NaturalHomomorphismByNormalSubgroup( Wpc, Q );
    r.wq := rec( iso := iso, hom := hom, Wbar := Image( hom ), sizeQ := Size( Q ), cache := [] );
    return r.wq;
end;

# whether T is a normal Sylow p-subgroup of X
FS39_WQ_NormalSylow := function( T, X, p )
    return Size( X ) mod Size( T ) = 0 and Gcd( Size( X ) / Size( T ), p ) = 1 and IsSubset( X, T ) and IsNormal( X, T );
end;

# the image in W/O_p(W) of a Hall p'-subgroup of X (T a normal Sylow p-subgroup of X), or fail; the images of
# the last 256 groups X (as objects) are kept in q.cache
FS39_WQ_HallImage := function( q, T, X, p )
    local pos, primes, H, img;
    pos := PositionProperty( q.cache, e -> IsIdenticalObj( e[1], X ) );
    if pos <> fail then return q.cache[pos][2]; fi;
    if not IsSolvableGroup( X ) then
        img := fail;
    else
        primes := Filtered( PrimeDivisors( Size( X ) ), l -> l <> p );
        if Length( primes ) = 0 then
            H := TrivialSubgroup( X );
        else
            H := HallSubgroup( X, primes );
            if H <> fail and Size( H ) * Size( T ) <> Size( X ) then H := fail; fi;
        fi;
        if H = fail then img := fail; else img := Image( q.hom, Image( q.iso, H ) ); fi;
    fi;
    if Length( q.cache ) >= 256 then Remove( q.cache, 1 ); fi;
    Add( q.cache, [ X, img ] );
    return img;
end;

# exact W-conjugacy of X and Y for r = rec( T, W ) (W = N_M(T)): true, false, or fail if the lemma does not apply
FS39_WQ_Conj := function( r, X, Y, p )
    local T, q, a, b, res, t, old;
    t := Runtime();
    T := r.T;
    if not ( FS39_WQ_NormalSylow( T, X, p ) and FS39_WQ_NormalSylow( T, Y, p ) ) then
        FS39_WQ_STATS.notapplicable := FS39_WQ_STATS.notapplicable + 1;
        return fail;
    fi;
    if Size( X ) <> Size( Y ) then return false; fi;
    q := FS39_WQ_Quotient( r, p );
    if q = fail then FS39_WQ_STATS.notapplicable := FS39_WQ_STATS.notapplicable + 1; return fail; fi;
    a := FS39_WQ_HallImage( q, T, X, p );
    if a = fail then FS39_WQ_STATS.notapplicable := FS39_WQ_STATS.notapplicable + 1; return fail; fi;
    b := FS39_WQ_HallImage( q, T, Y, p );
    if b = fail then FS39_WQ_STATS.notapplicable := FS39_WQ_STATS.notapplicable + 1; return fail; fi;
    res := Size( a ) = Size( b ) and RepresentativeAction( q.Wbar, a, b ) <> fail;
    FS39_WQ_STATS.applied := FS39_WQ_STATS.applied + 1;
    if res then FS39_WQ_STATS.conj := FS39_WQ_STATS.conj + 1; else FS39_WQ_STATS.notconj := FS39_WQ_STATS.notconj + 1; fi;
    FS39_WQ_STATS.ms := FS39_WQ_STATS.ms + Runtime() - t;
    if FS39_WQ_STATS.checked < FS39_WQ_CHECK then
        FS39_WQ_STATS.checked := FS39_WQ_STATS.checked + 1;
        old := RepresentativeAction( r.W, X, Y ) <> fail;
        if old <> res then Error( "wquot.g: the quotient test differs from RepresentativeAction in W" ); fi;
    fi;
    return res;
end;

if not IsBound( FS39_WQ_OrigSameLayerInvariant ) then
    FS39_WQ_OrigSameLayerInvariant := FS_SameLayerInvariant;
    MakeReadWriteGlobal( "FS_SameLayerInvariant" );
    FS_SameLayerInvariant := function( h, Y1, Y2 )
        local r;
        if not FS39_WQ_OrigSameLayerInvariant( h, Y1, Y2 ) then return false; fi;
        if IsBound( h.closureNT ) and IsBound( h.closureNT.W ) and Size( h.closureNT.T ) > 1 then
            r := FS39_WQ_Conj( h.closureNT, Y1, Y2, PrimePGroup( h.closureNT.T ) );
            if r <> fail then return r; fi;
        fi;
        return true;
    end;
    MakeReadOnlyGlobal( "FS_SameLayerInvariant" );

    MakeReadWriteGlobal( "FS_ClosureMeetsAutB" );
    FS_ClosureMeetsAutB := function( h, NKT, T, AutB )
        local W, Zs, hom, Z, r;
        W := h.closureNT.W;
        if Size( AutB ) mod Size( NKT ) <> 0 then return false; fi;
        if Size( NKT ) = Size( T ) then return true; fi;
        if Size( NKT ) = Size( AutB ) then
            Zs := [ AutB ];
        else
            hom := NaturalHomomorphismByNormalSubgroup( AutB, T );
            Zs := Filtered( List( ConjugacyClassesSubgroups( Image( hom ) ), Representative ), U -> Size( U ) = Size( NKT ) / Size( T ) );
            Zs := List( Zs, U -> PreImage( hom, U ) );
        fi;
        for Z in Zs do
            # the package test first (so that in the check mode RepresentativeAction runs only where the package
            # itself would run it), then the exact test
            if not FS39_WQ_OrigSameLayerInvariant( h, NKT, Z ) then continue; fi;
            if h.closureNT.T = T and Size( T ) > 1 then
                r := FS39_WQ_Conj( h.closureNT, NKT, Z, PrimePGroup( T ) );
                if r = true then return true; elif r = false then continue; fi;
            fi;
            if RepresentativeAction( W, NKT, Z ) <> fail then return true; fi;
        od;
        return false;
    end;
    MakeReadOnlyGlobal( "FS_ClosureMeetsAutB" );
fi;
