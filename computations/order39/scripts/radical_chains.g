#############################################################################
##
##  radical_chains.g   A further necessary condition for essential subgroups in
##                     Stage 1a, tried before Aut(E) is computed (23 November 2026).
##
##  FS38_Cheap (../order38/scripts/reduce.g) tests a candidate E (not elementary
##  abelian) with the stability kernel of the characteristic subgroups of
##  FS38_CharList( E ) and then computes Aut(E) (autpgrp), for the order tests and for
##  the radical test "Aut_S(E) meets O_3(Aut(E)) in Inn(E)".  In the large families
##  r4c4 and r3c4 most candidates that reach Aut(E) fail the radical test, and Aut(E) is
##  the most expensive step of Stage 1a in parts of r4c4 (validation/profiles/).  This
##  file defines the hook FS38_ExtraRadicalTest of FS38_Cheap: a test along the maximal
##  chains of a larger set of characteristic subgroups of E, made before Aut(E).
##
##  Lemma.  Let 1 = E_0 < E_1 < ... < E_k = E be characteristic subgroups of a finite
##  p-group E.  The automorphisms of E acting trivially on every factor E_i/E_(i-1)
##  form a p-subgroup of Aut(E) (the stability group of a normal series of a p-group;
##  an automorphism of order prime to p acting trivially on all factors is trivial),
##  normal in Aut(E) since the E_i are characteristic.  So if n in N_S(E) \ E induces
##  such an automorphism, then c_n lies in O_p(Aut(E)) and is not inner (E is
##  S-centric), and E is not essential in a saturated fusion system on S (an essential
##  E has O_p(Aut_F(E)) = Inn(E), and O_p(Aut(E)) meets Aut_F(E) in a normal p-subgroup).
##
##  Such a candidate is rejected by the radical test of FS38_Cheap as well: N_S(E)/E acts
##  faithfully on E/Phi(E) (tested before), so the image of c_n in GL(E/Phi(E)) is
##  non-trivial and lies in O_3 of the image of Aut(E).  Hence the outcome of Stage 1a
##  (the list of kept candidates, the line of the group) is the same with and without
##  this file; only Aut(E) is not computed for the candidates rejected here.
##
##  The subgroups: those of FS38_CharList( E ), and Omega_1(X), Agemo_1(X) and the
##  preimage of Z(E/X) for each X of that list, closed once under intersections and
##  products; if no maximal chain rejects, Omega_1(E) is added, with its intersections and
##  products with the subgroups before the closure.  (On samples of r4c4 and r3c4 this
##  rejected 35 of 40, 89 of 114, 30 of 30 and 67 of 83 of the candidates reaching
##  Aut(E), never one that is kept; validation/radical_chains/.)
##
##  Only for |E| > 3^6 and |N_S(E):E| = 3 (see the function).  Read after reduce.g
##  (scripts/stage1a.g).  FS39_USE_RADICAL_CHAINS := false switches
##  the test off.
##
if not IsBound( FS39_USE_RADICAL_CHAINS ) then FS39_USE_RADICAL_CHAINS := true; fi;
# the maximal number of steps of the search through the chains (then no rejection)
if not IsBound( FS39_RC_MAXSTEPS ) then FS39_RC_MAXSTEPS := 5000; fi;
FS39_RC_Counts := rec( calls := 0, rejected1 := 0, rejected2 := 0, budget := 0 );

# add U to the list L of subgroups of E (keys: the canonical keys of L), unless trivial,
# equal to E or already there
FS39_RC_Add := function( E, L, keys, pcgs, U )
    local k;
    if Size( U ) = 1 or Size( U ) = Size( E ) then return false; fi;
    k := FS38_SubgroupKey( pcgs, U );
    if k in keys then return false; fi;
    AddSet( keys, k ); Add( L, U );
    return true;
end;

# Is there a maximal chain of the poset { 1 } u chars u { E } (subgroups normal in N) whose
# stability kernel in N is not contained in E?
FS39_RC_ChainsReject := function( N, E, chars )
    local L, n, i, j, k, up, between, steps, dfs;
    L := Concatenation( [ TrivialSubgroup( E ) ], chars, [ E ] );
    SortBy( L, Size );
    n := Length( L );
    up := List( [ 1 .. n ], i -> [] );        # the covering successors
    for i in [ 1 .. n ] do
        for j in [ i + 1 .. n ] do
            if Size( L[j] ) = Size( L[i] ) or not IsSubset( L[j], L[i] ) then continue; fi;
            between := false;
            for k in [ i + 1 .. j - 1 ] do
                if Size( L[k] ) > Size( L[i] ) and Size( L[k] ) < Size( L[j] )
                   and IsSubset( L[k], L[i] ) and IsSubset( L[j], L[k] ) then between := true; break; fi;
            od;
            if not between then Add( up[i], j ); fi;
        od;
    od;
    steps := 0;
    dfs := function( i, C )
        local j, H, q, C2;
        if i = n then return not IsSubset( E, C ); fi;
        for j in up[i] do
            steps := steps + 1;
            if steps > FS39_RC_MAXSTEPS then return false; fi;
            # the elements of C centralising L[j]/L[i] (both normal in N), in <C, L[j]>
            # (with FS39_KERNEL_CM of scripts/stage1a_shortcuts.g, from 24 November 2026: the
            # same subgroup through commutators of generators and CentralizerModulo)
            if IsBound( FS39_KERNEL_CM ) and FS39_KERNEL_CM = true then
                C2 := FS39_CentralizingPart( N, C, L[i], L[j] );
            else
                H := ClosureGroup( C, L[j] );
                q := NaturalHomomorphismByNormalSubgroup( H, L[i] );
                C2 := Intersection( C, PreImage( q, Centralizer( Image( q, C ), Image( q, L[j] ) ) ) );
            fi;
            if IsSubset( E, C2 ) then continue; fi;     # no rejection along this branch
            if dfs( j, C2 ) then return true; fi;
        od;
        return false;
    end;
    if dfs( 1, N ) then return true; fi;
    if steps > FS39_RC_MAXSTEPS then FS39_RC_Counts.budget := FS39_RC_Counts.budget + 1; fi;
    return false;
end;

FS38_ExtraRadicalTest := function( N, E, charsE )
    local pcgs, M, keys, X, nat, L, i, j, O, n0;
    if not FS39_USE_RADICAL_CHAINS then return false; fi;
    # only where it pays (validation/radical_chains/byshape.txt): for |E| <= 3^6 the order of
    # Aut(E) is cached by FS38_Cheap (by the library number), and a candidate rejected here would
    # not fill the cache; for |Out_S(E)| > 3 the candidates that reach Aut(E) are mostly rejected
    # by the order test (5 does not divide |Aut(E)|), and the test here rarely catches them
    if Size( E ) <= 729 or Index( N, E ) <> 3 then return false; fi;
    FS39_RC_Counts.calls := FS39_RC_Counts.calls + 1;
    pcgs := Pcgs( E ); M := []; keys := [];
    for X in charsE do FS39_RC_Add( E, M, keys, pcgs, X ); od;
    for X in charsE do
        FS39_RC_Add( E, M, keys, pcgs, Omega( X, 3 ) );
        FS39_RC_Add( E, M, keys, pcgs, Agemo( X, 3 ) );
        nat := NaturalHomomorphismByNormalSubgroup( E, X );
        FS39_RC_Add( E, M, keys, pcgs, PreImage( nat, Centre( Image( nat ) ) ) );
    od;
    # closed once under intersections and products
    L := ShallowCopy( M );
    for i in [ 1 .. Length( M ) ] do
        for j in [ i + 1 .. Length( M ) ] do
            FS39_RC_Add( E, L, keys, pcgs, Intersection( M[i], M[j] ) );
            FS39_RC_Add( E, L, keys, pcgs, ClosureGroup( M[i], M[j] ) );
        od;
    od;
    if FS39_RC_ChainsReject( N, E, L ) then
        FS39_RC_Counts.rejected1 := FS39_RC_Counts.rejected1 + 1;
        return true;
    fi;
    # second stage: Omega_1(E), and its intersections and products with the subgroups of M
    O := Omega( E, 3 );
    n0 := Length( L );
    if FS39_RC_Add( E, L, keys, pcgs, O ) then
        for X in M do
            FS39_RC_Add( E, L, keys, pcgs, Intersection( O, X ) );
            FS39_RC_Add( E, L, keys, pcgs, ClosureGroup( O, X ) );
        od;
    fi;
    if Length( L ) > n0 and FS39_RC_ChainsReject( N, E, L ) then
        FS39_RC_Counts.rejected2 := FS39_RC_Counts.rejected2 + 1;
        return true;
    fi;
    return false;
end;
