#############################################################################
##
##  stage2.g      Stage 2: the saturated fusion systems with O_p(F) = 1 and
##                O^p(F) = F on one group of order p^n (p = 7, n = 6), with a
##                description of each system and the systems themselves in
##                a form which can be read back.  (order38/scripts/stage2.g
##                and stage2_ckpt.g made independent of the prime.)
##
##  The Borel subgroups are treated one at a time (FS_AllFusionSystemsSetup,
##  then FS_FusionSystemsForBorel; systems of different Borel subgroups are
##  never isomorphic) and the systems of each Borel subgroup are appended to
##  a checkpoint file as soon as it is done.  A rerun recomputes the setup
##  and skips the Borel subgroups in the checkpoint.  The Borel subgroups are
##  identified by their position: the random sources are reset before the
##  setup, so that it runs exactly as in the first run, and the file records
##  the number of Borel subgroups and the order and abelian invariants of
##  each (a mismatch discards the checkpoint).
##
##  Checkpoint format: a header line "H <n> <hash>", then for each finished
##  Borel subgroup i a block "B <i> <order> <abelian invariants> <number of
##  systems> <incomplete 0/1> <ms>", for each system a line "F: <description>"
##  and a line "D: <data>" (a GAP record, see FS76_SystemData), and "E <i>";
##  an unterminated block (a run killed while writing) is ignored.
##
LoadPackage( "FusionSystems", false );
if not IsBound( FS76_ORDER ) then Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order76/scripts/common.g" ) ); fi;
Read( Concatenation( FS76_REPO, "/order76/scripts/reduce.g" ) );
Read( Concatenation( FS76_REPO, "/order76/scripts/aut_heisenberg.g" ) );
if not IsBound( FS76_PrepareGroup ) then
    FS76_PrepareGroup := function( S )
        if FS_IsHeisenbergOverSquareField( S ) then FS76_SetAutHandleHeisenberg( S ); fi;
    end;
    # (also for other group objects isomorphic to UT_3(p^2) met by the package)
    FS_Options.autHandleHook := function( X )
        if Size( X ) = FS76_P^6 and FS_IsHeisenbergOverSquareField( X ) then return FS76_SetAutHandleHeisenberg( X ); fi;
        return fail;
    end;
fi;

# a readable description of a subgroup E
FS76_SubgroupDesc := function( E )
    local p, s, n;
    p := FS76_P;
    n := LogInt( Size( E ), p );
    if IsElementaryAbelian( E ) then return Concatenation( String( p ), "^", String( n ) ); fi;
    if IsAbelian( E ) then return JoinStringsWithSeparator( List( AbelianInvariants( E ), String ), "x" ); fi;
    if n = 3 and Exponent( E ) = p then return Concatenation( String( p ), "^{1+2}_+" ); fi;
    if n = 3 then return Concatenation( String( p ), "^{1+2}_-" ); fi;
    s := Concatenation( String( p ), "^", String( n ), " (|Z|=", String( Size( Center( E ) ) ), ", cl ", String( NilpotencyClassOfGroup( E ) ),
                        ", exp ", String( Exponent( E ) ), ", rank ", String( RankPGroup( E ) ) );
    if n = 5 and Size( Center( E ) ) = p and Size( DerivedSubgroup( E ) ) = p and Size( FrattiniSubgroup( E ) ) = p then
        # extraspecial of order p^5
        if Exponent( E ) = p then s := Concatenation( String( p ), "^{1+4}_+ (" ); else s := Concatenation( String( p ), "^{1+4}_- (" ); fi;
        s := Concatenation( s, "extraspecial" );
    fi;
    # (the library number where the identification is available: it is not
    # for the orders 7^5 and 7^6)
    if IdGroupsAvailable( Size( E ) ) then
        s := Concatenation( s, ", #", String( IdGroup( E )[2] ) );
    else
        s := Concatenation( s, ", |E'|=", String( Size( DerivedSubgroup( E ) ) ), ", |Phi|=", String( Size( FrattiniSubgroup( E ) ) ) );
    fi;
    return Concatenation( s, ")" );
end;

# a description of the group Out_F(E) = A/Inn(E), A a subgroup of the model of Aut(E)
FS76_GroupDesc := function( O )
    local r, old, R, q;
    # (for a soluble group the description is computed in a pc group: in a
    # permutation group of degree some thousand it can take minutes for a
    # group with many normal subgroups)
    if Size( O ) <= 100000 and Size( O ) <> 1024 and IsSolvableGroup( O ) and not IsPcGroup( O ) then
        return StructureDescription( Image( IsomorphismPcGroup( O ) ) );
    fi;
    if Size( O ) <= 2000 and Size( O ) <> 1024 then return StructureDescription( O ); fi;
    # a large group (e.g. SL(2,49) extended by a group of order 96):
    # StructureDescription can take very long; the perfect residuum R and
    # the quotient are described instead, as "R . O/R"
    if Size( O ) > 200000 then
        R := PerfectResiduum( O );
        if Size( R ) > 1 and Size( R ) < Size( O ) and Size( R ) <= 200000 and Size( O ) / Size( R ) <= 2000 then
            q := NaturalHomomorphismByNormalSubgroup( O, R );
            return Concatenation( StructureDescription( R ), " . ", StructureDescription( Image( q ) ) );
        fi;
        return Concatenation( "order ", String( Size( O ) ) );
    fi;
    # (CALL_WITH_CATCH returns the error only if BreakOnError is false)
    old := BreakOnError; BreakOnError := false;
    r := CALL_WITH_CATCH( StructureDescription, [ O ] );
    BreakOnError := old;
    if r[1] then return r[2]; fi;
    return Concatenation( "order ", String( Size( O ) ) );
end;
FS76_OutDesc := function( A, E )
    return FS76_GroupDesc( Image( FS_OutData( E ).q, A ) );
end;
# the description of Out_F(E) = A/Inn(E) for A = < auts > (a subgroup A of
# the model of Aut(E), generated by the images of the automorphisms auts):
# if Inn(E) is the kernel of A on E/Phi(E) (as for an essential subgroup),
# Out_F(E) is described in its faithful action on E/Phi(E); the quotient by
# Inn(E) in a permutation model of Aut(E) of large degree took 10 seconds
FS76_OutDescOfAuts := function( A, E, auts )
    local Abar;
    if CanEasilyComputePcgs( E ) and Size( E ) > 1 then
        Abar := FS_FrattiniImage( E, auts );
        if Size( A ) = Size( Abar ) * Index( E, Center( E ) ) then return FS76_GroupDesc( Abar ); fi;
    fi;
    return FS76_OutDesc( A, E );
end;

# exponent vectors with respect to the pcgs of S
FS76_Exps := function( pcgsS, x ) return ExponentsOfPcElement( pcgsS, x ); end;

#############################################################################
##
##  FS76_SystemData( F ): the fusion system F on S as a record of integers
##    rec( autS := [ images of Pcgs(S) under the generators of a complement
##                   of Inn(S) in Aut_F(S), as exponent vectors ],
##         ess  := [ rec( gens := [ exponent vectors of generators of E ],
##                        auts := [ images of these generators under
##                                  generators of the stored automizer ] ) ] )
##  for the stored essential subgroups (one per B-class); FS76_SystemFromData
##  rebuilds the fusion system.
##
FS76_SystemData := function( F )
    local S, pcgsS, d, i, E, gens;
    S := F!.S; pcgsS := Pcgs( S );
    d := rec( autS := List( F!.autSgens, a -> List( pcgsS, x -> FS76_Exps( pcgsS, ImagesRepresentative( a, x ) ) ) ), ess := [] );
    for i in [ 1 .. Length( F!.ess ) ] do
        E := F!.ess[i];
        gens := FS_PcgsOf( E );
        Add( d.ess, rec( gens := List( gens, x -> FS76_Exps( pcgsS, x ) ),
                         auts := List( F!.essauts[i], a -> List( gens, x -> FS76_Exps( pcgsS, ImagesRepresentative( a, x ) ) ) ) ) );
    od;
    return d;
end;

FS76_SystemFromData := function( S, d )
    local pcgsS, el, autS, ess, auts, e, E, gens;
    pcgsS := Pcgs( S );
    el := v -> PcElementByExponentsNC( pcgsS, v );
    autS := List( d.autS, imgs -> GroupHomomorphismByImagesNC( S, S, AsList( pcgsS ), List( imgs, el ) ) );
    ess := []; auts := [];
    for e in d.ess do
        gens := List( e.gens, el );
        E := SubgroupNC( S, gens );
        Add( ess, E );
        Add( auts, List( e.auts, imgs -> GroupHomomorphismByImagesNC( E, E, gens, List( imgs, el ) ) ) );
    od;
    return FusionSystem( S, autS, ess, auts );
end;

FS76_DataString := function( d )
    local s;
    s := String( d );
    return Filtered( s, c -> c <> ' ' and c <> '\n' );
end;

#############################################################################
##
##  FS76_Describe( F ): Out_F(S), and for each F-class of essential
##  subgroups its isomorphism type, the number of S-classes in it,
##  |N_S(E):E| and Out_F(E) for the full automizer in the generated system.
##
FS76_Describe := function( F )
    local S, r, i, E, hE, A, cpl, comps, c, auts;
    S := F!.S;
    r := rec( OutFS := OutFSOrder( F ), OutFSdesc := "", ess := [] );
    cpl := FS_ComplementData( F );
    r.OutFSdesc := FS76_GroupDesc( cpl.model );
    # the essential subgroups up to F-conjugacy (the stored list may contain
    # several S-class representatives of one F-class); nS is the number of
    # S-classes in the F-class
    comps := []; r.nongenuine := [];
    for i in [ 1 .. Length( F!.ess ) ] do
        E := F!.ess[i];
        c := Set( FS_ComponentOf( F, FS_NodeOf( F, E )[1] ) );
        if c in comps then continue; fi;
        Add( comps, c );
        hE := FS_AutHandle( E );
        # the full automizer Aut_F(E) of the generated fusion system (the
        # stored generators may generate a proper subgroup of it)
        auts := Concatenation( FS_AutSGenerators( F, E ), FS_AutFGenerators( F, E ) );
        A := FS_AutSubgroup( hE, auts );
        # a stored subgroup whose full Out_F(E) has no strongly p-embedded
        # subgroup is not essential: it is only recorded in r.nongenuine
        if not FS_IsGenuineEssentialNode( F, c[1] ) then
            Add( r.nongenuine, Concatenation( FS76_SubgroupDesc( E ), " with Aut_F(E) of order ", String( Size( A ) ), " (not essential)" ) );
            continue;
        fi;
        Add( r.ess, rec( order := Size( E ), desc := FS76_SubgroupDesc( E ), index := Index( Normalizer( S, E ), E ),
                         nS := Length( c ),
                         OutFE := Size( A ) / Index( E, Center( E ) ), OutFEdesc := FS76_OutDescOfAuts( A, E, auts ) ) );
    od;
    return r;
end;

FS76_DescLine := function( d )
    local line;
    line := Concatenation( "|Out_F(S)| = ", String( d.OutFS ), " (", d.OutFSdesc, "); essentials: ",
              JoinStringsWithSeparator( List( d.ess, e -> Concatenation( e.desc, " [", String( e.nS ), " S-class(es), N:E=", String( e.index ), ", Out_F(E) = ", e.OutFEdesc, " of order ", String( e.OutFE ), "]" ) ), "; " ) );
    if IsBound( d.nongenuine ) and Length( d.nongenuine ) > 0 then
        line := Concatenation( line, " {generators also stored for: ", JoinStringsWithSeparator( d.nongenuine, "; " ), "}" );
    fi;
    return line;
end;

# the candidates function for Stage 2: the GL_n(p) tables for elementary
# abelian P; for the other P with |Out_S(P)| = p and a large Out(P) the
# closures from pairs of conjugates (closures_nonabelian.g); the package
# methods otherwise
Read( Concatenation( FS76_REPO, "/order76/scripts/closures_nonabelian.g" ) );
FS76_Stage2Candidates := function( S, P )
    if IsElementaryAbelian( P ) then return FS76_TableCandidates( S, P ); fi;
    return FS76_NonabelianClosures( S, P );
end;

# The key of a Borel subgroup in the checkpoint: its order, its abelian
# invariants and a fingerprint of its generators (the images of the pcgs of
# S).  A rerun identifies the Borel subgroups by their position, which is
# only valid if the setup produces the same list in the same order; the
# fingerprints make every deviation visible (the checkpoint is then
# discarded), where order and abelian invariants alone would not notice two
# classes of the same isomorphism type changing places.
FS76_BorelKey := function( S, b )
    local ai, pcgs, hash, a, x, e, G, size;
    # (computed in a copy of the group: the stabilizer chains of some
    # thousand Borel subgroups in the permutation model of Aut(S) would
    # otherwise stay in memory)
    if IsBound( b.fmats ) then
        # a class of a list kept in a file (FS76_PersistBorels): the
        # matrices on S/Phi(S) stored there, the same in every process
        hash := 13;
        for a in b.fmats do
            for x in a do for e in x do hash := ( hash * 1000003 + e + 1 ) mod 2305843009213693951; od; od;
            hash := ( hash * 1000003 + 12345 ) mod 2305843009213693951;
        od;
        return Concatenation( String( b.size ), " M", String( hash ) );
    elif IsBound( b.bar ) and not IsBound( b.gens ) then
        # a record which is not realized yet (FS_Options.lazyBorels): the
        # fingerprint of the generators of its image in Aut(S)/O_p(Aut(S))
        G := b.bar; size := Size( G );
        ai := AbelianInvariants( G );
        if Length( ai ) = 0 then ai := [ 1 ]; fi;
        hash := 11;
        for a in GeneratorsOfGroup( G ) do
            for e in ListPerm( a, LargestMovedPoint( G ) ) do hash := ( hash * 1000003 + e ) mod 2305843009213693951; od;
            hash := ( hash * 1000003 + 12345 ) mod 2305843009213693951;
        od;
        return Concatenation( String( size ), " ", JoinStringsWithSeparator( List( ai, String ), "," ), ":L", String( hash ) );
    elif IsBound( b.bar ) then
        # the isomorphic image in Aut(S)/O_p(Aut(S))
        G := b.bar; size := Size( G );
    else
        if HasSize( b.model ) then size := Size( b.model ); else size := fail; fi;
        G := Group( GeneratorsOfGroup( b.model ), One( b.model ) );
        if size = fail then size := Size( G ); else SetSize( G, size ); fi;
    fi;
    ai := AbelianInvariants( G );
    if Length( ai ) = 0 then ai := [ 1 ]; fi;
    pcgs := Pcgs( S );
    hash := 7;
    for a in b.gens do
        for x in pcgs do
            for e in ExponentsOfPcElement( pcgs, ImagesRepresentative( a, x ) ) do
                hash := ( hash * 1000003 + e + 1 ) mod 2305843009213693951;
            od;
        od;
        hash := ( hash * 1000003 + 12345 ) mod 2305843009213693951;
    od;
    return Concatenation( String( size ), " ", JoinStringsWithSeparator( List( ai, String ), "," ), ":", String( hash ) );
end;

FS76_ReadCheckpoint := function( ckfile, hdr, keys )
    local done, lines, k, w, i, n, blk, descs, data, j;
    done := [];
    if not IsReadableFile( ckfile ) then return fail; fi;
    lines := SplitString( StringFile( ckfile ), "\n" );
    if Length( lines ) = 0 or lines[1] <> hdr then return fail; fi;
    k := 2;
    while k <= Length( lines ) do
        w := SplitString( lines[k], " " );
        if Length( w ) <> 7 or w[1] <> "B" then break; fi;
        i := Int( w[2] );
        if i = fail or i > Length( keys ) or Concatenation( w[3], " ", w[4] ) <> keys[i] then return fail; fi;
        n := Int( w[5] );
        if k + 2 * n + 1 > Length( lines ) or lines[ k + 2 * n + 1 ] <> Concatenation( "E ", w[2] ) then break; fi;
        descs := []; data := [];
        for j in [ 1 .. n ] do
            if Length( lines[ k + 2 * j - 1 ] ) < 3 or lines[ k + 2 * j - 1 ]{ [ 1 .. 3 ] } <> "F: "
               or Length( lines[ k + 2 * j ] ) < 3 or lines[ k + 2 * j ]{ [ 1 .. 3 ] } <> "D: " then return done; fi;
            Add( descs, lines[ k + 2 * j - 1 ]{ [ 4 .. Length( lines[ k + 2 * j - 1 ] ) ] } );
            Add( data, lines[ k + 2 * j ]{ [ 4 .. Length( lines[ k + 2 * j ] ) ] } );
        od;
        done[i] := rec( descs := descs, data := data, incomplete := w[6] = "1", ms := Int( w[7] ) );
        k := k + 2 * n + 2;
    od;
    return done;
end;

#############################################################################
##
##  A restriction of the orders of Out_F(S) (optional, for groups with very
##  many classes of p'-subgroups of Aut(S)): if every proto-essential
##  subgroup of S is normal in S, then for an essential subgroup P of a
##  saturated fusion system F every element of N_{Aut_F(P)}(Aut_S(P)) is the
##  restriction of an element of Aut_F(S) (extension axiom, N_S(P) = S), so
##  the p'-part of |N_A(T)|, A = Aut_F(P), T = Aut_S(P), divides |Out_F(S)|;
##  it is a multiple of the p'-part of |N_K(T)| for the closure
##  K = O^{p'}(A).  Hence |Out_F(S)| is divisible by the greatest common
##  divisor g of the p'-parts of |N_K(T)| over all candidates K of all
##  classes of proto-essential subgroups (O_p(F) = 1 forces an essential
##  subgroup).  FS76_OutFSDivisor (default 1) may be set to a divisor of g
##  before the run; Stage 2 then only treats the Borel subgroups whose order
##  is a multiple of it, and stops with an error if it does not divide g
##  (FS76_SylowNormalizerGcd, computed after the setup).
##
if not IsBound( FS76_OutFSDivisor ) then FS76_OutFSDivisor := 1; fi;
FS76_SylowNormalizerGcd := function( S, d )
    local p, g, i, P, h, T, c, list, A, n;
    p := FS76_P; g := 0;
    if ForAny( d.proto.sreps, P -> not IsNormal( S, P ) ) then return 1; fi;
    if Length( d.classcands ) <> Length( d.proto.autreps ) then return 1; fi;
    for i in [ 1 .. Length( d.proto.autreps ) ] do
        P := d.proto.autreps[i];
        h := FS_AutHandle( P );
        T := FS_AutSubgroup( h, FS_AutomizerGenerators( S, P ) );
        c := d.classcands[i];
        if IsRecord( c ) then
            if IsBound( c.kind ) and c.kind = "closures" then
                list := Concatenation( c.closures, c.extra );
            else
                list := Concatenation( Concatenation( List( c.typedata, td -> td.cands ) ), c.extra );
            fi;
        else
            list := c;
        fi;
        for A in list do
            if not IsGroup( A ) then A := FS_AutSubgroup( h, A ); fi;
            if not IsSubset( A, T ) then return 1; fi;
            # (a candidate in which T is normal is not the automizer of an essential subgroup)
            if IsNormal( A, T ) then continue; fi;
            n := Size( Normalizer( A, T ) );
            while n mod p = 0 do n := n / p; od;
            g := Gcd( g, n );
        od;
    od;
    if g = 0 then return 1; fi;
    return g;
end;

#############################################################################
##
##  A filter for the Borel subgroups (optional, FS76_UseBorelFilter := true;
##  for groups where the classes of p'-subgroups of Aut(S) are too many).
##
##  Let F be saturated on S with O_p(F) = 1, V = S/Phi(S), and for a
##  subgroup E let W_E = E Phi(S)/Phi(S).
##
##  (G1) Let E be an essential subgroup of maximal order, T = Aut_S(E),
##  K = O^{p'}(Aut_F(E)) = <T^Aut_F(E)>, x a p'-element of N_K(T).  Then x is
##  the restriction of a p'-element beta of Aut_F(S) with beta(E) = E, and
##  the image of beta in Aut(S)/O_p(Aut(S)) has the order of x.  [x extends
##  to psi in Aut_F(N_S(E)) by the extension axiom; by Alperin's theorem psi
##  is a composite of restrictions of automorphisms of S and of essential
##  subgroups of order at least |N_S(E)| > |E|, of which there are none; so
##  psi is the restriction of some beta' in Aut_F(S), and beta is its
##  p'-part.  A p'-automorphism of S which is trivial on E is trivial
##  (Thompson's A x B lemma, C_S(E) <= E).]  beta acts on W_E as x does on
##  E/(E meet Phi(S)); if E is normal in S it acts on V/W_E = S/E Phi(S) as x
##  acts on Aut_S(E)/Inn(E) by conjugation (beta c_s beta^-1 = c_{beta(s)}).
##  K is conjugate under N_{Aut(E)}(T) to the closure K_0 of a candidate of
##  the class of E, and x may be taken conjugate to a fixed element x_0 of
##  maximal order in a Hall p'-subgroup of N_{K_0}(T).
##
##  (G2) If every proto-essential subgroup is normal in S, then F has at
##  least two essential subgroups (the only essential subgroup of F would be
##  invariant under Aut_F(S), hence normal in F), and the argument of (G1)
##  applies to each of them (N_S(E) = S).
##
##  So the image of Out_F(S) in Aut(S)/O_p(Aut(S)) contains, for at least
##  one (G1), respectively two (G2), proto-essential subgroups E an element
##  of the order of x_0 stabilising W_E whose characteristic polynomial on
##  W_E (and on V/W_E if E is normal in S) is that of the x_0 of a candidate
##  of the class of E.  Hypotheses (checked; otherwise there is no filter):
##  E meet Phi(S) is invariant under N_{Aut(E)}(T) (so that the polynomial of
##  x on E/(E meet Phi(S)) does not depend on the conjugate of K_0), for
##  normal E also Phi(S) <= E for (G2).  The test is made in a p'-subgroup
##  of the image of Aut(S) in GL(V) lifting the given subgroup of
##  Aut(S)/O_p(Aut(S)).  The function returns the test, or fail.
##
if not IsBound( FS76_UseBorelFilter ) then FS76_UseBorelFilter := false; fi;
if not IsBound( FS76_FilterTestMode ) then FS76_FilterTestMode := ""; fi;
# FS76_LazyBorels := true: the subgroups of the model of Aut(S) are formed
# only when a Borel subgroup is treated (for models of large degree)
if not IsBound( FS76_LazyBorels ) then FS76_LazyBorels := false; fi;

# FS76_PersistBorels := true: the list of the classes of 7'-subgroups of
# Aut(S)/O_7(Aut(S)) is written to logs/stage2_<id>_borels.g after the
# enumeration and read from there by a later run or by another process
# (FS_Options.borelListFile; only for a permutation model of Aut(S) and
# the enumeration from covers).  The enumeration is not reproducible from
# run to run, so this is what makes a run with such a model resumable, and
# it lets several processes share the list:
# FS76_Part := [ r, m ] (default [ 0, 1 ]): only the Borel subgroups number
# i with ( i - 1 ) mod m = r are treated, with the log and the checkpoint
# logs/stage2_<id>_part<r>of<m>.log, ..._ckpt.txt and without result files;
# scripts/merge_parts.py joins the checkpoints of the m parts, and a final
# run without parts writes the results from the joined checkpoint.
if not IsBound( FS76_PersistBorels ) then FS76_PersistBorels := false; fi;
if not IsBound( FS76_Part ) then FS76_Part := [ 0, 1 ]; fi;
FS76_BorelListFile := fail;
FS76_BorelFilterTwoEssentials := function( S, proto, classcands )
    local p, F, md, d, pcgsQ, k, vec, lines, typePairs, i, P, h, T, WT, Phi, c, list, A, K, N, pr, H, x, a, gensP, vecs, bas, sel, g, A1, A2,
          comp, phiP, ys, s, y, s2, v, pairs, one, charp, onquot, restr, ords, two, NP, PPhi, normal;
    p := FS76_P; F := GF( p );
    Phi := FrattiniSubgroup( S );
    # (G2) applies if all proto-essential subgroups are normal in S and contain Phi(S); otherwise (G1)
    two := ForAll( proto.sreps, P -> IsNormal( S, P ) and IsSubset( P, Phi ) );
    # (for tests of the two other branches on groups with known systems:
    # FS76_FilterTestMode = "one" uses (G1) although (G2) applies, "partial"
    # in addition only the polynomial on W_E)
    if FS76_FilterTestMode <> "" then two := false; fi;
    if Length( classcands ) <> Length( proto.autreps ) then Info( InfoFusionSystems, 1, "Borel filter: hypothesis 2 fails, no filter" ); return fail; fi;
    md := FS_AutModuloPCore( S );
    if not IsBound( md.liftToFrattiniAction ) then Info( InfoFusionSystems, 1, "Borel filter: hypothesis 3 fails, no filter" ); return fail; fi;
    d := FS_FrattiniActionData( S ); pcgsQ := d.pcgsQ; k := Length( pcgsQ );
    one := IdentityMat( k, F );
    vec := g -> ExponentsOfPcElement( pcgsQ, g ) * One( F );
    # the subspace W_P of V = S/Phi(S), as a triangulized basis
    lines := List( proto.sreps, function( P )
        local m;
        m := List( GeneratorsOfGroup( P ), vec );
        m := Filtered( m, v -> not IsZero( v ) );
        if Length( m ) = 0 then return []; fi;
        m := MutableCopyMat( BaseMat( m ) ); TriangulizeMat( m );
        return ImmutableMatrix( F, m );
    end );
    # the matrix of the linear map f on the subspace W (basis) and on V/W
    restr := function( W, f ) return List( W, w -> SolutionMat( W, f( w ) ) ); end;
    onquot := function( W, f )
        local comp, all;
        if Length( W ) = k then return []; fi;
        if Length( W ) = 0 then comp := one; else comp := BaseSteinitzVectors( one, W ).factorspace; fi;
        all := Concatenation( comp, W );
        return List( comp, c -> SolutionMat( all, f( c ) ){[ 1 .. Length( comp ) ]} );
    end;
    charp := function( m ) if Length( m ) = 0 then return One( F ); fi; return CharacteristicPolynomial( F, F, m * One( F ), 1 ); end;
    typePairs := []; ords := [];
    for i in [ 1 .. Length( proto.autreps ) ] do
        P := proto.autreps[i];
        h := FS_AutHandle( P );
        T := FS_AutSubgroup( h, FS_AutomizerGenerators( S, P ) );
        # P meet Phi(S) must be invariant under N_{Aut(P)}(T): it is if
        # P meet Phi(S) = [P,N_S(P)] Phi(P) (as [P,N_S(P)] = [P,T] and Phi(P)
        # are); otherwise the generators of the normalizer are tested
        NP := Normalizer( S, P );
        PPhi := Intersection( P, Phi );
        normal := Size( NP ) = Size( S ) and FS76_FilterTestMode <> "partial";
        if Size( ClosureGroup( CommutatorSubgroup( P, NP ), FrattiniSubgroup( P ) ) ) <> Size( PPhi ) then
            WT := Normalizer( h.model, T );
            if ForAny( GeneratorsOfGroup( WT ), w -> Image( h.from( w ), PPhi ) <> PPhi ) then Info( InfoFusionSystems, 1, "Borel filter: hypothesis 4 fails, no filter" ); return fail; fi;
        fi;
        # s -> c_s on P, as a homomorphism from N_S(P) to the model of Aut(P)
        if normal then
            ys := List( GeneratorsOfGroup( S ), s -> h.to( GroupHomomorphismByImagesNC( P, P, FS_PcgsOf( P ), List( FS_PcgsOf( P ), g -> g^s ) ) ) );
            phiP := GroupHomomorphismByImagesNC( S, h.model, GeneratorsOfGroup( S ), ys );
        fi;
        # elements of P giving a basis of W_P
        gensP := Filtered( FS_PcgsOf( P ), g -> not IsZero( vec( g ) ) );
        sel := [];
        for g in gensP do
            if RankMat( List( Concatenation( sel, [ g ] ), vec ) ) > Length( sel ) then Add( sel, g ); fi;
        od;
        bas := List( sel, vec );
        if Length( bas ) > 0 then comp := BaseSteinitzVectors( one, BaseMat( bas ) ).factorspace; else comp := one; fi;
        c := classcands[i];
        if IsRecord( c ) then
            if IsBound( c.kind ) and c.kind = "closures" then
                list := Concatenation( c.closures, c.extra );
            else
                list := Concatenation( Concatenation( List( c.typedata, td -> td.cands ) ), c.extra );
            fi;
        else
            list := c;
        fi;
        pairs := [];
        for A in list do
            if not IsGroup( A ) then A := FS_AutSubgroup( h, A ); fi;
            if not IsSubset( A, T ) then Info( InfoFusionSystems, 1, "Borel filter: hypothesis 5 fails, no filter" ); return fail; fi;
            K := NormalClosure( A, T );
            # (a candidate in which T is normal is not the automizer of an essential subgroup)
            if Size( K ) = Size( T ) then continue; fi;
            N := Normalizer( K, T );
            pr := Difference( PrimeDivisors( Size( N ) ), [ p ] );
            if Length( pr ) = 0 then Info( InfoFusionSystems, 1, "Borel filter: hypothesis 6 fails, no filter" ); return fail; fi;
            if not IsSolvableGroup( N ) then Info( InfoFusionSystems, 1, "Borel filter: hypothesis 7 fails, no filter" ); return fail; fi;
            H := HallSubgroup( N, pr );
            x := First( Elements( H ), e -> Order( e ) = Exponent( H ) );
            if x = fail then x := First( Elements( H ), e -> Order( e ) = Maximum( List( Elements( H ), Order ) ) ); fi;
            a := h.from( x );
            # x on W_P = P/Phi(S)
            A1 := List( sel, g -> SolutionMat( bas, vec( ImagesRepresentative( a, g ) ) ) );
            # x on S/P through the conjugation on Aut_S(P): c_{beta(s)} = x^-1 c_s x (automorphisms act from the right)
            A2 := [];
            if not normal then
                AddSet( pairs, [ charp( A1 ), fail ] );
                AddSet( ords, Order( x ) );
                continue;
            fi;
            for v in comp do
                s := PcElementByExponentsNC( pcgsQ, List( v, IntFFE ) );
                y := x^-1 * ImagesRepresentative( phiP, s ) * x;
                s2 := PreImagesRepresentative( phiP, y );
                if Length( bas ) > 0 then
                    Add( A2, SolutionMat( Concatenation( comp, bas ), vec( s2 ) ){[ 1 .. Length( comp ) ]} );
                else
                    Add( A2, SolutionMat( comp, vec( s2 ) ) );
                fi;
            od;
            AddSet( pairs, [ charp( A1 ), charp( A2 ) ] );
            AddSet( ords, Order( x ) );
        od;
        typePairs[i] := pairs;
    od;
    Info( InfoFusionSystems, 1, "Borel filter: ", Length( lines ), " proto-essential subgroups, ", List( typePairs, Length ), " types of elements of orders ", ords,
          "; elements for two proto-essential subgroups required: ", two );
    return function( S0, Kbar )
        local good, G, cl, b, m, j, W, pair, orb, w, gm, pos, g, v;
        # (an extension beta of x_0 of p'-order has the order of x_0)
        if ForAll( ords, o -> Size( Kbar ) mod o <> 0 ) then return false; fi;
        good := [];
        # a p'-subgroup of the image of Aut(S) in GL(V) lifting Kbar (the
        # image of the Borel subgroup is conjugate to it, and the condition
        # is invariant under conjugation)
        G := md.liftToFrattiniAction( Kbar );
        G := GroupByGenerators( GeneratorsOfGroup( G ), One( G ) );
        gm := fail;
        for cl in ConjugacyClasses( G ) do
            b := Representative( cl );
            if not Order( b ) in ords then continue; fi;
            if gm = fail then gm := List( GeneratorsOfGroup( G ), md.matrixOfFrattiniAction ); fi;
            m := md.matrixOfFrattiniAction( b );
            for j in [ 1 .. Length( lines ) ] do
                if j in good then continue; fi;
                W := lines[j];
                if Length( W ) = 0 or Length( W ) = k then continue; fi;
                if RankMat( Concatenation( W, W * m ) ) > Length( W ) then continue; fi;
                pair := [ charp( restr( W, w -> w * m ) ), charp( onquot( W, w -> w * m ) ) ];
                if pair in typePairs[ proto.label[j] ] or [ pair[1], fail ] in typePairs[ proto.label[j] ] then
                    if not two then return true; fi;
                    # with b also its conjugates: the orbit of W under Kbar
                    orb := [ W ];
                    for w in orb do
                        for g in gm do
                            v := MutableCopyMat( w * g ); TriangulizeMat( v ); v := ImmutableMatrix( F, v );
                            if not v in orb then Add( orb, v ); fi;
                        od;
                    od;
                    for w in orb do
                        pos := Position( lines, w );
                        if pos <> fail then AddSet( good, pos ); fi;
                    od;
                fi;
            od;
            if Length( good ) >= 2 then return true; fi;
        od;
        return two and Length( good ) >= 2;
    end;
end;

#############################################################################
##
##  FS76_Stage2( S, name, logfile, ckfile ): returns
##    rec( incomplete, descriptions, data (strings), time (ms), nborel,
##         rejectedByCompleteTest )
##
FS76_Stage2 := function( S, name, logfile, ckfile )
    local out, t, cheap, opts, d, inc, msgs, descs, data, keys, hdr, done, ck, i, b, tb, res, di, ms, k, log, rej, nb;
    log := function( arg )
        local out;
        out := OutputTextFile( logfile, true ); SetPrintFormattingStatus( out, false );
        CallFuncList( AppendTo, Concatenation( [ out ], arg, [ "\n" ] ) );
        CloseStream( out );
    end;
    PrintTo( logfile, "" );
    log( "# Stage 2 for ", name );
    t := Runtime();
    rej := 0;
    cheap := FS76_Cheap( S );
    if cheap.status <> "survive" then
        log( "# Stage 1a rejects the group: ", cheap.reason, "\n# 0 fusion systems\nDONE" );
        return rec( incomplete := false, descriptions := [], data := [], time := Runtime() - t, nborel := 0, rejectedByCompleteTest := 0 );
    fi;
    log( "# ", Length( cheap.cands ), " candidate essential subgroups from Stage 1a, orders ", List( cheap.cands, c -> c.order ) );
    opts := rec( protoCandidates := List( cheap.cands, c -> c.E ), protoTest := FS76_IsCandidate, candidates := FS76_Stage2Candidates );
    FS_Diagnostics.incomplete := false; FS_Diagnostics.messages := [];
    FS_Diagnostics.rejectedByCompleteTest := 0;
    Reset( GlobalMersenneTwister, 1 ); Reset( GlobalRandomSource, 1 );
    FS76_PrepareGroup( S );
    if FS76_OutFSDivisor > 1 then
        k := Size( FS_AutHandle( S ).model );
        while k mod FS76_P = 0 do k := k / FS76_P; od;
        opts.OutFSOrders := Filtered( DivisorsInt( k ), x -> x mod FS76_OutFSDivisor = 0 );
        log( "# only Borel subgroups with |Out_F(S)| divisible by ", FS76_OutFSDivisor, " are treated" );
    fi;
    if FS76_UseBorelFilter then
        opts.borelFilter := FS76_BorelFilterTwoEssentials;
        log( "# the Borel subgroups are filtered (FS76_BorelFilterTwoEssentials)" );
    fi;
    FS_Options.lazyBorels := FS76_LazyBorels;
    if FS76_PersistBorels and FS76_BorelListFile <> fail then
        FS_Options.borelListFile := FS76_BorelListFile;
        FS_Options.borelListTag := Concatenation( "DIV=", String( FS76_OutFSDivisor ), ",FILTER=", String( FS76_UseBorelFilter ) );
        log( "# the list of the Borel subgroups is kept in ", FS76_BorelListFile );
    else
        FS_Options.borelListFile := fail;
    fi;
    d := FS_AllFusionSystemsSetup( S, opts );
    if FS76_OutFSDivisor > 1 and not IsBound( d.systems ) then
        k := FS76_SylowNormalizerGcd( S, d );
        if k mod FS76_OutFSDivisor <> 0 then
            Error( "the restriction of |Out_F(S)| to the multiples of ", FS76_OutFSDivisor, " is not justified (gcd ", k, ")" );
        fi;
        log( "# the p'-parts of the |N_K(T)| of all automizer candidates have the gcd ", k, ", and all proto-essential subgroups are normal in S" );
    fi;
    inc := FS_Diagnostics.incomplete; msgs := ShallowCopy( FS_Diagnostics.messages );
    descs := []; data := [];
    if IsBound( d.systems ) then
        descs := List( d.systems, F -> FS76_DescLine( FS76_Describe( F ) ) );
        data := List( d.systems, F -> FS76_DataString( FS76_SystemData( F ) ) );
        ms := Runtime() - t;
        k := 0;
        log( "# the setup gives the answer: ", Length( descs ), " systems (", ms, " ms)" );
    else
        keys := List( d.borels, b -> FS76_BorelKey( S, b ) );
        k := Length( keys );
        hdr := Concatenation( "H ", String( Length( keys ) ), " ",
                   String( Sum( [ 1 .. Length( keys ) ], i -> i * Sum( List( keys[i], IntChar ) ) ) mod 1000000007 ) );
        done := FS76_ReadCheckpoint( ckfile, hdr, keys );
        if done = fail then
            done := [];
            PrintTo( ckfile, hdr, "\n" );
        fi;
        log( "# ", Length( d.proto.autreps ), " Aut(S)-classes (", Length( d.proto.sreps ), " S-classes) of proto-essential subgroups of orders ", List( d.proto.autreps, Size ),
             " with ", List( d.classcands, FS_CandCount ), " candidates/closures" );
        log( "# ", Length( d.borels ), " Borel subgroups, ", Number( done ), " of them in the checkpoint (setup ", Runtime() - t, " ms)" );
        ms := Runtime() - t;
        nb := Length( d.borels );
        if FS76_Part[2] > 1 then
            if not ForAll( d.borels, b -> IsBound( b.fmats ) ) then
                Error( "parts need a list of Borel subgroups kept in a file (FS76_PersistBorels)" );
            fi;
            log( "# part ", FS76_Part[1], " of ", FS76_Part[2], ": the Borel subgroups number i with ( i - 1 ) mod ", FS76_Part[2], " = ", FS76_Part[1] );
        fi;
        for i in [ 1 .. nb ] do
            if ( i - 1 ) mod FS76_Part[2] <> FS76_Part[1] then
                Unbind( d.borels[i] );
                continue;
            fi;
            if IsBound( done[i] ) then
                di := done[i];
            else
                b := d.borels[i];
                FS_Diagnostics.incomplete := false;
                tb := Runtime();
                res := FS_FusionSystemsForBorel( d.S, b, d.proto, d.classcands, d.opts );
                di := rec( descs := List( res, F -> FS76_DescLine( FS76_Describe( F ) ) ),
                           data := List( res, F -> FS76_DataString( FS76_SystemData( F ) ) ),
                           incomplete := FS_Diagnostics.incomplete, ms := Runtime() - tb );
                ck := OutputTextFile( ckfile, true ); SetPrintFormattingStatus( ck, false );
                AppendTo( ck, "B ", i, " ", keys[i], " ", Length( di.descs ), " ", function() if di.incomplete then return 1; else return 0; fi; end(), " ", di.ms, "\n" );
                for k in [ 1 .. Length( di.descs ) ] do AppendTo( ck, "F: ", di.descs[k], "\n", "D: ", di.data[k], "\n" ); od;
                AppendTo( ck, "E ", i, "\n" );
                CloseStream( ck );
                ms := ms + di.ms;
                log( "# Borel ", i, "/", nb, " (|Out_F(S)| = ", Size( b.model ), "): ", Length( di.descs ), " systems (", di.ms, " ms)" );
                Unbind( res ); Unbind( b );
            fi;
            # (the record of a treated Borel subgroup is released: it holds
            # the groups computed for it)
            Unbind( d.borels[i] );
            Append( descs, di.descs ); Append( data, di.data );
            inc := inc or di.incomplete;
        od;
        # the time is that of the setup in this run plus that of all Borel subgroups
        ms := ms + Sum( List( Filtered( [ 1 .. nb ], i -> IsBound( done[i] ) ), i -> done[i].ms ) );
        k := nb;
    fi;
    rej := FS_Diagnostics.rejectedByCompleteTest;
    if FS76_Part[2] > 1 then
        log( "# part ", FS76_Part[1], " of ", FS76_Part[2], " finished: ", Length( descs ), " fusion systems (", ms, " ms); systems rejected only by the complete saturation test in this run: ", rej );
        if inc then log( "# WARNING: the enumeration of automizer candidates was incomplete" ); fi;
        log( "PARTDONE" );
        return rec( incomplete := inc, descriptions := descs, data := data, time := ms, nborel := k, rejectedByCompleteTest := rej, part := true );
    fi;
    log( "# ", Length( descs ), " fusion systems (", ms, " ms); systems rejected only by the complete saturation test in this run: ", rej );
    if inc then
        log( "# WARNING: the enumeration of automizer candidates was incomplete: ",
             JoinStringsWithSeparator( Concatenation( msgs, FS_Diagnostics.messages ), "; " ) );
    fi;
    for i in descs do log( "F: ", i ); od;
    log( "DONE" );
    return rec( incomplete := inc, descriptions := descs, data := data, time := ms, nborel := k, rejectedByCompleteTest := rej );
end;

# Stage 2 for the library number id; the result line
#   id;number of systems;ms;descriptions separated by " | "[;INCOMPLETE]
# is appended to logs/stage2_<id>_result.log, and the systems are written to
# data/systems/<id>.g
FS76_RunStage2 := function( id )
    local S, r, line, f, k, out, part;
    S := SmallGroup( FS76_ORDER, id );
    FS76_BorelListFile := FS76_Path( "logs/stage2_", String( id ), "_borels.g" );
    if FS76_Part[2] > 1 then
        # one of several processes sharing the list of the Borel subgroups
        part := Concatenation( "_part", String( FS76_Part[1] ), "of", String( FS76_Part[2] ) );
        return FS76_Stage2( S, Concatenation( "SmallGroup(", String( FS76_ORDER ), ",", String( id ), ")" ),
                            FS76_Path( "logs/stage2_", String( id ), part, ".log" ), FS76_Path( "logs/stage2_", String( id ), part, "_ckpt.txt" ) );
    fi;
    r := FS76_Stage2( S, Concatenation( "SmallGroup(", String( FS76_ORDER ), ",", String( id ), ")" ),
                      FS76_Path( "logs/stage2_", String( id ), ".log" ), FS76_Path( "logs/stage2_", String( id ), "_ckpt.txt" ) );
    line := Concatenation( String( id ), ";", String( Length( r.descriptions ) ), ";", String( r.time ), ";", JoinStringsWithSeparator( r.descriptions, " | " ) );
    if r.incomplete then line := Concatenation( line, ";INCOMPLETE" ); fi;
    PrintTo( FS76_Path( "logs/stage2_", String( id ), "_result.log" ), "" );
    FS76_AppendLine( FS76_Path( "logs/stage2_", String( id ), "_result.log" ), line );
    f := FS76_Path( "data/systems/", String( id ), ".g" );
    out := OutputTextFile( f, false ); SetPrintFormattingStatus( out, false );
    AppendTo( out, "# the saturated fusion systems F with O_p(F) = 1 and O^p(F) = F on SmallGroup(", FS76_ORDER, ",", id, "): for each the description and the data of FS76_SystemData (stage2.g)\n" );
    AppendTo( out, "FS76_SYSTEMS_", id, " := [\n" );
    for k in [ 1 .. Length( r.data ) ] do
        AppendTo( out, "rec( desc := \"", r.descriptions[k], "\",\n     data := ", r.data[k], " ),\n" );
    od;
    AppendTo( out, "];\n" );
    CloseStream( out );
    return r;
end;
