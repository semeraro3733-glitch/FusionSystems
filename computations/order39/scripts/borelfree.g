#############################################################################
##
##  borelfree.g   A test of the automizer candidates which needs no list of
##                Borel subgroups.
##
##  Let F be a saturated fusion system on S and P a fully normalized
##  F-essential subgroup, N = N_S(P), T = Aut_S(P).  By the extension axiom
##  every element of N_{Aut_F(P)}(T) extends to an automorphism of N which
##  normalizes P, so
##        N_{Aut_F(P)}(T)  <=  X := the restriction to P of N_{Aut(N)}(P).
##  Aut_F(P) is W-conjugate (W = N_{Aut(P)}(T)) to one of the automizer
##  candidates A of P (both have T as Sylow 3-subgroup), or, for the
##  candidates given by t-closures K, contains a W-conjugate of K.  Since T
##  is normal in W and contained in X, a necessary condition is that the
##  3'-part L of N_A(T) (of N_K(T) for a closure) is W-conjugate into X.
##  (X contains T and lies in W: an automorphism of N normalizing P
##  normalizes Aut_N(P) = T.)
##
##  If no candidate of any proto-essential subgroup passes, F has no
##  essential subgroups, so O_3(F) = S <> 1 for every saturated F on S:
##  there is no system with O_3(F) = 1, and no Borel subgroup needs to be
##  considered.  (Every F-class of essential subgroups has a fully
##  normalized member, and the proto-essential subgroups contain a
##  representative of each S-class of possible essential subgroups; the test
##  is invariant under Aut(S), so the Aut(S)-class representatives suffice.)
##
##  FS39_BorelFreeSurvivors( S, P, cands ) returns the number of candidates
##  of P which pass (cands: a list of candidates, or a record of kind
##  "closures", as returned by ProtoEssentialAutomizerCandidates).
##  FS39_BorelFreeTest( S, autreps, classcands ) returns the list of the
##  numbers of passing candidates, one for each Aut(S)-class.
##

# is the p'-subgroup L of W conjugate in W to a subgroup of X?  (L^w <= X iff
# L fixes the coset X w^-1 in the action of W on the right cosets of X)
FS39_ConjugateInto := function( W, L, X )
    local tr, hom, imgs, i;
    if Size( L ) = 1 then return true; fi;
    if Size( X ) mod Size( L ) <> 0 then return false; fi;
    if ForAll( GeneratorsOfGroup( L ), g -> g in X ) then return true; fi;
    if Index( W, X ) <= 10^6 then
        tr := RightTransversal( W, X );
        hom := ActionHomomorphism( W, tr, OnRight );
        imgs := List( GeneratorsOfGroup( L ), g -> ImagesRepresentative( hom, g ) );
        for i in [ 1 .. Length( tr ) ] do
            if ForAll( imgs, g -> i^g = i ) then return true; fi;
        od;
        return false;
    fi;
    # (large index: the subgroups of X of order |L|, compared by conjugacy in W)
    return ForAny( Filtered( List( ConjugacyClassesSubgroups( LatticeByCyclicExtension( X,
                      U -> Size( L ) mod Size( U ) = 0 ) ), Representative ), U -> Size( U ) = Size( L ) ),
                   U -> IsConjugate( W, U, L ) );
end;

# the 3'-part of a group Y normalizing the Sylow p-subgroup T of Y (Y = T L)
FS39_PPrimePart := function( Y, p )
    local pr;
    pr := Difference( PrimeDivisors( Size( Y ) ), [ p ] );
    if Length( pr ) = 0 then return TrivialSubgroup( Y ); fi;
    return HallSubgroup( Y, pr );
end;

FS39_BorelFreeSurvivors := function( S, P, cands )
    local p, h, M, T, W, N, hN, St, X, list, n, A, NA, L;
    p := PrimePGroup( S );
    h := FS_AutHandle( P );
    M := h.model;
    T := FS_AutSubgroup( h, FS_AutomizerGenerators( S, P ) );
    if IsBound( h.closureNT ) and h.closureNT.T = T then
        W := h.closureNT.W;
    else
        W := Normalizer( M, T );
    fi;
    N := Normalizer( S, P );
    hN := FS_AutHandle( N );
    St := FS_AutStabilizer( hN, hN.model, P );
    X := SubgroupNC( M, List( GeneratorsOfGroup( St ), a -> h.to( FS_RestrictAut( hN.from( a ), P ) ) ) );
    if not IsSubset( X, T ) or not IsSubset( W, X ) then Error( "FS39_BorelFreeSurvivors: T <= X <= W fails" ); fi;
    if IsRecord( cands ) and IsBound( cands.kind ) and cands.kind = "closures" then
        list := Concatenation( cands.closures, cands.extra );
    elif IsRecord( cands ) then
        return fail;      # frame data: not treated here
    else
        list := cands;
    fi;
    n := 0;
    for A in list do
        if Size( A ) = Size( T ) then continue; fi;
        NA := Normalizer( A, T );
        L := FS39_PPrimePart( NA, p );
        if FS39_ConjugateInto( W, L, X ) then n := n + 1; fi;
    od;
    Info( InfoFusionSystems, 1, "FS39_BorelFreeSurvivors: |P| = ", Size( P ), ", |N_S(P)| = ", Size( N ), ", |W| = ", Size( W ),
          ", |X| = ", Size( X ), ": ", n, " of ", Length( list ), " candidates pass" );
    return n;
end;

FS39_BorelFreeTest := function( S, autreps, classcands )
    return List( [ 1 .. Length( autreps ) ], i -> FS39_BorelFreeSurvivors( S, autreps[i], classcands[i] ) );
end;
