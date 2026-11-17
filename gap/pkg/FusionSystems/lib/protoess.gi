#############################################################################
##
##  protoess.gi            FusionSystems package
##

#############################################################################
##
#F  RefinedLowerCentralSeries( <S> )
##
##  A central series S = L_1 > L_2 > ... > L_m = 1 of the p-group S with
##  all factors of order p which refines the lower central series.
##
InstallGlobalFunction( RefinedLowerCentralSeries, function( S )
    local lcs, ser, i, U, V, q, Q, cs, j, H, x;
    lcs := LowerCentralSeriesOfGroup( S );
    ser := [];
    for i in [ 1 .. Length( lcs ) - 1 ] do
        U := lcs[i]; V := lcs[i+1];
        # every subgroup between V and U is normal in S since [S,U] <= V
        q := NaturalHomomorphismByNormalSubgroup( U, V );
        Q := Image( q );
        cs := CompositionSeries( Q );          # Q > ... > 1, factors of order p
        for j in [ 1 .. Length( cs ) - 1 ] do
            Add( ser, PreImage( q, cs[j] ) );
        od;
    od;
    Add( ser, lcs[ Length( lcs ) ] );
    return ser;
end );

#############################################################################
##
#F  CentralSeriesCentralizers( <S> )
##
##  The subgroups C_S(xA/A) where A runs through the terms of
##  RefinedLowerCentralSeries(S) contained in [S,S] (including A = 1) and
##  xA through representatives of the conjugacy classes of elements of
##  order p of S/A, without repetitions and without S itself.  By [Gautam,
##  Theorem 3.6] every essential subgroup E of a saturated fusion system F on
##  S is F-conjugate (not necessarily S-conjugate) to one of these, E0 say,
##  and E0 is proto-essential (it is essential in the saturated subsystem
##  SC_F(A)).  ProtoEssentialSubgroups therefore closes the proto-essential
##  members of this list under Aut(S) and under the automorphism groups of
##  proto-essential overgroups (FS_GautamClosure, [Gautam, Algorithm 3.9]).
##
InstallGlobalFunction( CentralSeriesCentralizers, function( S )
    local p, L, k, cands, i, q, Q, c, C, seenQ, x;
    p := PrimePGroup( S );
    L := RefinedLowerCentralSeries( S );
    k := Position( L, DerivedSubgroup( S ) );
    cands := [];
    # A = L[k] = S' only gives C_S(xA/A) = S; for the other terms the
    # centralizers are taken from the conjugacy classes of S/A (where the
    # class computation stores them) and duplicates are removed inside S/A
    for i in [ k + 1 .. Length( L ) ] do
        if Size( L[i] ) = 1 then
            Q := S; q := fail;
        else
            q := NaturalHomomorphismByNormalSubgroup( S, L[i] );
            Q := Image( q );
        fi;
        seenQ := [];
        for c in ConjugacyClasses( Q ) do
            x := Representative( c );
            if Order( x ) <> p then continue; fi;
            C := Centralizer( c );
            if Size( C ) = Size( Q ) or C in seenQ then continue; fi;
            Add( seenQ, C );
            if q = fail then Add( cands, C ); else Add( cands, PreImage( q, C ) ); fi;
        od;
    od;
    return cands;
end );

#############################################################################
##
#F  FS_AutOrbitsOnSubgroupClasses( <S>, <reps>, <invs>, <autgens> )
##
##  reps is a list of S-conjugacy class representatives of subgroups of S,
##  invs their invariants and autgens a list of automorphisms of S.
##  Returns a record with components
##    label  label[i] = number of the <autgens>-orbit containing reps[i],
##    dead   dead[k] = true if the k-th orbit contains subgroups not
##           S-conjugate to a member of reps,
##    reps   the positions of the orbit representatives,
##    path   path[i] = [ autos, s ]: an automorphism of S (a product of
##           members of autgens) and s in S with
##           reps[i] = Image( autos, reps[ orbitrep ] )^s.
##
InstallGlobalFunction( FS_AutOrbitsOnSubgroupClasses, function( S, reps, invs, autgens )
    local n, label, dead, orbreps, path, i, k, isdead, queue, j, a, img, pos, m, id;
    n := Length( reps );
    label := ListWithIdenticalEntries( n, 0 );
    dead := []; orbreps := []; path := [];
    id := IdentityMapping( S );
    for i in [ 1 .. n ] do
        if label[i] <> 0 then continue; fi;
        Add( orbreps, i ); k := Length( orbreps ); label[i] := k;
        path[i] := [ id, One( S ) ];
        isdead := false;
        queue := [ i ];
        while Length( queue ) > 0 do
            j := Remove( queue );
            for a in autgens do
                img := ImagesSet( a, reps[j] );
                pos := FS_ClassPosition( S, reps, invs, img );
                if pos = fail then
                    isdead := true;
                elif label[ pos[1] ] = 0 then
                    m := pos[1];
                    label[m] := k;
                    # reps[m] = Image(a, reps[j])^s = Image( path[j].autos * a, reps[i])^{path[j].s^a ...}
                    # we store the composite automorphism (path[j][1] then a) and the conjugator
                    path[m] := [ FS_ComposeHoms( [ path[j][1], a ] ),
                                 ImagesRepresentative( a, path[j][2] ) * pos[2] ];
                    Add( queue, m );
                fi;
            od;
        od;
        Add( dead, isdead );
    od;
    return rec( label := label, dead := dead, reps := orbreps, path := path );
end );

#############################################################################
##
#F  FS_CentricSubgroupClasses( <S> )
##
##  Representatives of the S-conjugacy classes of S-centric subgroups of S
##  (computed through the subgroup lattice of S/Z(S)).  Only used by the
##  exhaustive (slow) method.
##
InstallGlobalFunction( FS_CentricSubgroupClasses, function( S )
    local q, cls;
    q := NaturalHomomorphismByNormalSubgroup( S, Center( S ) );
    cls := List( ConjugacyClassesSubgroups( Image( q ) ), c -> PreImage( q, Representative( c ) ) );
    return Filtered( cls, P -> FS_IsCentricIn( S, P ) );
end );

#############################################################################
##
#F  FS_IsProtoEssentialByTests( <S>, <P> )
##
##  The necessary conditions used by ProtoEssentialSubgroups for a single
##  subgroup P of S: P is S-centric, not cyclic, P < N_S(P), the cheap tests,
##  the radical test, and Aut(P) is insoluble unless Out_S(P) is cyclic or
##  quaternion.
##
InstallGlobalFunction( FS_IsProtoEssentialByTests, function( S, P )
    local N;
    if P = S or IsCyclic( P ) or not FS_IsCentricIn( S, P ) then return false; fi;
    N := Normalizer( S, P );
    if N = P then return false; fi;
    if not FS_CheapProtoEssentialTest( S, P ) then return false; fi;
    if not FS_RadicalTest( S, P ) then return false; fi;
    if not FS_IsQuaternionOrCyclic( N / P ) and FS_AutIsSolvable( P ) then return false; fi;
    return true;
end );

#############################################################################
##
#F  FS_GautamClosure( <S>, <reps>, <autgens>[, <test>] )
##
##  [Gautam, Algorithm 3.9 and Corollary 3.10] on S-classes.  reps is a list
##  of S-class representatives containing, for every saturated fusion system
##  F on S and every essential subgroup E of F, a subgroup F-conjugate to E
##  (for instance the proto-essential members of CentralSeriesCentralizers,
##  [Gautam, Theorem 3.6]); autgens generates Aut(S).  The function returns
##  S-class representatives of a set C* of subgroups passing <test> (default
##  FS_IsProtoEssentialByTests) which contains every essential subgroup of
##  every saturated fusion system on S up to S-conjugacy:
##
##    while C is not empty: remove E0 of largest order from C; if E0 passes
##    the test, add the S-classes of its Aut(S)-orbit to C*; for every
##    non-abelian X in C* properly containing an S-conjugate Y of E0, add the
##    S-centric members of the Aut(X)-orbit of Y to C.
##
##  (Only S-centric subgroups are added, since an F-conjugate of an essential
##  subgroup is F-centric, and abelian X have no proper S-centric subgroups.)
##  The proof is that of [Gautam, Corollary 3.10]: by Alperin's theorem an
##  F-isomorphism E0 -> E is a composite of restrictions of automorphisms of
##  S and of essential subgroups, those of order |E| being automorphisms of
##  the intermediate image, and by induction on |S:E| the essential
##  subgroups of larger order are already in C*.
##
InstallGlobalFunction( FS_GautamClosure, function( arg )
    local S, reps, autgens, test, cls, add, queue, best, i, k, c, orb, j, a, img, pos, X, Nc, done, s, Y, AX,
          orbX, U;
    S := arg[1]; reps := arg[2]; autgens := arg[3];
    if Length( arg ) > 3 then test := arg[4]; else test := FS_IsProtoEssentialByTests; fi;
    cls := [];
    add := function( U )
        local q;
        q := FS_ClassPosition( S, List( cls, x -> x.E ), List( cls, x -> x.inv ), U );
        if q <> fail then return q[1]; fi;
        Add( cls, rec( E := U, inv := FS_SubgroupInvariants( S, U ), proto := fail, star := false, queued := false ) );
        return Length( cls );
    end;
    queue := [];
    for U in reps do
        k := add( U );
        if not cls[k].queued then cls[k].queued := true; Add( queue, k ); fi;
    od;
    while Length( queue ) > 0 do
        best := 1;
        for i in [ 2 .. Length( queue ) ] do
            if Size( cls[ queue[i] ].E ) > Size( cls[ queue[best] ].E ) then best := i; fi;
        od;
        k := Remove( queue, best );
        c := cls[k];
        if c.proto = fail then c.proto := test( S, c.E ); fi;
        if c.proto then
            orb := [ k ]; j := 1;
            while j <= Length( orb ) do
                for a in autgens do
                    img := ImagesSet( a, cls[ orb[j] ].E );
                    pos := add( img );
                    if not pos in orb then Add( orb, pos ); fi;
                od;
                j := j + 1;
            od;
            for pos in orb do
                cls[pos].star := true; cls[pos].proto := true; cls[pos].queued := true;
            od;
        fi;
        for X in Filtered( cls, x -> x.star and Size( x.E ) > Size( c.E ) and not IsAbelian( x.E ) ) do
            Nc := Normalizer( S, c.E );
            done := [];
            for s in RightTransversal( S, Nc ) do
                Y := ConjugateSubgroup( c.E, s );
                if not IsSubset( X.E, Y ) or Y in done then continue; fi;
                AX := FS_AutHandle( X.E ).group;
                orbX := Orbit( AX, Y, function( V, b ) return ImagesSet( b, V ); end );
                Append( done, orbX );
                for U in orbX do
                    if not FS_IsCentricIn( S, U ) then continue; fi;
                    pos := add( U );
                    if not cls[pos].queued then cls[pos].queued := true; Add( queue, pos ); fi;
                od;
            od;
        od;
    od;
    return List( Filtered( cls, x -> x.star ), x -> x.E );
end );

#############################################################################
##
#F  ProtoEssentialSubgroups( <S>[, <options>] )
##
##  The proto-essential subgroups of the p-group S: the subgroups P which
##  pass all the Parker-Semeraro tests for being an essential subgroup of a
##  saturated fusion system on S (S-centric, non-cyclic, |P/Phi(P)| >=
##  |Out_S(P)|^2, C_{N_S(P)}(P/Phi(P)) <= P, Out_S(P) a possible Sylow
##  p-subgroup of a group with a strongly p-embedded subgroup, Aut_S(P) meet
##  O_p(Aut(P)) = Inn(P), and Aut(P) insoluble unless Out_S(P) is cyclic or
##  quaternion).  By default the candidates are the subgroups of
##  CentralSeriesCentralizers(S) (Gautam, Theorem 3.6); with the option
##  exhaustive := true all S-centric subgroups are examined, and with the
##  option candidates := list the given S-class representatives (which must
##  already pass the cheap tests) are used instead.
##
##  Every test is invariant under Aut(S), so the tests needing Aut(P) are
##  only applied once per Aut(S)-orbit of S-classes.  By [Gautam, Theorem
##  3.6] an essential subgroup need only be F-conjugate, not S-conjugate, to
##  a member of CentralSeriesCentralizers(S); unless the option exhaustive
##  is set, the candidates passing the tests are therefore closed under
##  Aut(S) and under the automorphism groups of proto-essential overgroups
##  (FS_GautamClosure, [Gautam, Algorithm 3.9]; option closure := false
##  switches this off, which is only safe when the candidates are known to
##  be closed already).  The option test := func replaces the test
##  FS_IsProtoEssentialByTests which the closure applies to every subgroup
##  before admitting it; func( S, P ) must be a necessary condition for P
##  being essential in a saturated fusion system on S, invariant under
##  Aut(S), and at least as strong as the tests of this function (so that
##  the members of an Aut(S)-class are not discarded afterwards).
##
##  Returns a record with components
##    autreps   representatives of the Aut(S)-classes of proto-essentials,
##    sreps     representatives of the S-classes of proto-essentials,
##    label     label[i] = position in autreps of the Aut(S)-class of sreps[i],
##    path      path[i] = [ alpha, s ] with sreps[i] = Image( alpha, autreps[label[i]] )^s,
##    autgens   the generators of Aut(S) that were used.
##
InstallGlobalFunction( ProtoEssentialSubgroups, function( arg )
    local S, opts, p, exhaustive, cands, seen, seeninv, X, inv, x, pos, autgens, orb,
          autreps, sreps, label, path, k, i, keep, t, h, result, cheap;
    S := arg[1];
    opts := rec( exhaustive := false, autgens := fail, candidates := fail, closure := true, test := fail );
    if Length( arg ) > 1 then
        for x in RecNames( arg[2] ) do opts.( x ) := arg[2].( x ); od;
    fi;
    p := PrimePGroup( S );
    t := Runtime();
    if opts.candidates <> fail then
        # S-class representatives which already passed the cheap tests
        X := ShallowCopy( opts.candidates );
        inv := List( X, x -> FS_SubgroupInvariants( S, x ) );
        seen := X;
    else
        if opts.exhaustive then
            cands := FS_CentricSubgroupClasses( S );
        else
            cands := CentralSeriesCentralizers( S );
        fi;
        Info( InfoFusionSystems, 2, Length( cands ), " candidate subgroups (", Runtime() - t, " ms)" );
        # S-classes of S-centric candidates passing the cheap tests
        seen := []; seeninv := []; X := []; inv := [];
        for x in cands do
            if x = S or IsCyclic( x ) or Normalizer( S, x ) = x or not FS_IsCentricIn( S, x ) then continue; fi;
            if FS_ClassPosition( S, seen, seeninv, x ) <> fail then continue; fi;
            Add( seen, x ); Add( seeninv, FS_SubgroupInvariants( S, x ) );
            if FS_CheapProtoEssentialTest( S, x ) then
                Add( X, x ); Add( inv, seeninv[ Length( seeninv ) ] );
            fi;
        od;
    fi;
    Info( InfoFusionSystems, 2, Length( seen ), " S-classes of S-centric candidates, ",
          Length( X ), " pass the tests not requiring Aut(P) (", Runtime() - t, " ms)" );
    if opts.autgens <> fail then
        autgens := opts.autgens;
    else
        autgens := GeneratorsOfGroup( FS_AutHandle( S ).group );
    fi;
    if opts.closure and not opts.exhaustive then
        # [Gautam, Algorithm 3.9]: close under Aut(S) and Aut(X) for
        # proto-essential overgroups X (the result is closed under Aut(S))
        if opts.test <> fail then
            X := FS_GautamClosure( S, X, autgens, opts.test );
        else
            X := FS_GautamClosure( S, X, autgens );
        fi;
        inv := List( X, x -> FS_SubgroupInvariants( S, x ) );
        Info( InfoFusionSystems, 2, Length( X ), " S-classes after the closure (", Runtime() - t, " ms)" );
    fi;
    orb := FS_AutOrbitsOnSubgroupClasses( S, X, inv, autgens );
    Info( InfoFusionSystems, 2, Length( orb.reps ), " Aut(S)-classes, of which ",
          Number( orb.dead, d -> d ), " are not closed under Aut(S) (", Runtime() - t, " ms)" );
    autreps := []; sreps := []; label := []; path := [];
    for k in [ 1 .. Length( orb.reps ) ] do
        if orb.dead[k] then
            # cannot happen after the closure or in the exhaustive search; with
            # closure := false the orbit is discarded (the earlier behaviour,
            # correct only if every essential subgroup is S-conjugate to a
            # candidate)
            if opts.closure or opts.exhaustive then
                Error( "ProtoEssentialSubgroups: an Aut(S)-orbit leaves the closed candidate list" );
            fi;
            continue;
        fi;
        x := X[ orb.reps[k] ];
        if not FS_RadicalTest( S, x ) then continue; fi;
        if not FS_IsQuaternionOrCyclic( Normalizer( S, x ) / x ) then
            if FS_AutIsSolvable( x ) then continue; fi;
        fi;
        Add( autreps, x );
        for i in [ 1 .. Length( X ) ] do
            if orb.label[i] = k then
                Add( sreps, X[i] ); Add( label, Length( autreps ) ); Add( path, orb.path[i] );
            fi;
        od;
    od;
    Info( InfoFusionSystems, 1, Length( autreps ), " Aut(S)-classes and ", Length( sreps ),
          " S-classes of proto-essential subgroups (", Runtime() - t, " ms)" );
    return rec( autreps := autreps, sreps := sreps, label := label, path := path, autgens := autgens );
end );
