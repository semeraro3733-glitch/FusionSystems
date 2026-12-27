#############################################################################
##
##  closure_tables_matrix.g   The rows of the look-up table of t-closures of
##                            GL_n(p) (closure_tables.g), with the reducible
##                            closures computed by linear algebra.
##
##  The enumeration of order38/scripts/cyclic_closures.g works in the
##  permutation representation of GL_n(p) on the non-zero vectors.  For
##  GL_5(7) (degree 16806) its treatment of the reducible closures (orbits of
##  permutations under O_p(P_W) C_L(t), complements by cohomology in this
##  degree, conjugacy tests of subgroups under C(t)) needs too much memory
##  and time.  Here the same enumeration is done with matrices.
##
##  (A) Reducible closures.  Let W be a t-invariant subspace, 0 < W < V, of
##  dimension k and P_W = U : L its stabiliser, U = O_p(P_W) = Hom(V/W, W),
##  L = GL(W) x GL(V/W).  In a basis adapted to W the elements of P_W are
##  the matrices
##        ( A  0 )
##        ( Y  B )  =: (A, B, Y),      (A,B,Y)(A',B',Y') = (AA', BB', YA' + BY'),
##  and t = (t1, t2, Y0).  A closure K <> T of GL(V) (t in K = <t^K>,
##  |K|_p = p) has O_p(K) = 1; if K <= P_W then K meets U trivially, the
##  image Kbar of K in L is a closure of tbar = (t1, t2) in L, and K is a
##  complement to U in U Kbar.  The closures of L containing tbar are known
##  up to conjugacy under C_L(tbar) (fibre products of closures of the two
##  factors: CC_ProductClosures, by recursion).  So let Kbar be one of the
##  representatives.
##
##  The complements of U in U Tbar, Tbar = <tbar>, are the groups
##  <(t1,t2,Y)> with (t1,t2,Y) of order p; (t1,t2,Y) and (t1,t2,Y') are
##  conjugate under U iff Y - Y' lies in Im(D), D(X) = t2 X - X t1.  Write
##  [Y] for the class of Y in Q = Hom(V/W,W) / Im(D).  The group C_L(tbar)
##  acts on Q, [Y] -> [c2^-1 Y c1].
##
##  Lemma.  (a) The classes [Y] of the elements (t1,t2,Y) contained in a
##  complement of U in U Kbar form a subspace X(Kbar) of Q, and the
##  complement containing (t1,t2,Y) is unique up to conjugacy under
##  C_U((t1,t2,Y)).
##  (b) Every closure K <= P_W containing t is conjugate under C_GL(V)(t) to
##  one of the groups K(Kbar, [Y]), where Kbar runs through the
##  representatives of the closures of L, [Y] through X(Kbar) meet the orbit
##  of [Y0] under C_L(tbar), and K(Kbar, [Y]) = (K')^(c^-1 u): K' a
##  complement of U in U Kbar containing (t1,t2,Y), c in C_L(tbar) with
##  [Y0] c = [Y] and u in U with ((t1,t2,Y)^(c^-1))^u = t.  Classes [Y]
##  which differ by a scalar give conjugate groups.
##
##  Proof.  (a) The restriction H^1(Kbar, U) -> H^1(Tbar, U) is injective
##  because Tbar is a Sylow p-subgroup of Kbar, and it is linear.  (b) Let K
##  be a closure in P_W containing t.  Then KU/U = Kbar^c for a
##  representative Kbar and some c in C_L(tbar), K^(c^-1) is a complement of
##  U in U Kbar and contains t^(c^-1) = (t1, t2, Y) with [Y] = [Y0] c^-1 in
##  the orbit of [Y0] and in X(Kbar).  If K' is the chosen complement
##  containing an element (t1,t2,Y') with [Y'] = [Y], then K^(c^-1) =
##  (K')^v for some v in U by (a).  For another choice c' of c with
##  [Y0] c' = [Y] and u' the two groups differ by the element
##  u^-1 c c'^-1 u', which centralises t.  The scalars (a 1_W, b 1_{V/W})
##  centralise Kbar and tbar and multiply [Y] by a/b.  []
##
##  The complements are found from a presentation of Kbar on generators
##  g_1 = tbar, g_2, ..., g_m: the elements (g_i, Y_i) generate a complement
##  iff they satisfy the relators, which is a linear system for the Y_i; the
##  space X(Kbar) is the set of the classes of Y_1 in its solutions.
##
##  (B) Irreducible closures: as in cyclic_closures.g (CC_ClosuresGLCore with
##  irreducibleOnly = true); only small subgroups occur there.
##
##  Conjugacy under C_GL(V)(t) of two closures K1, K2 (both contain t) is
##  decided with modules: K1 and K2 are conjugate under C(t) iff there is an
##  isomorphism phi: K1 -> K2 with phi(t) = t such that V and V^phi are
##  isomorphic K1-modules; the isomorphisms with phi(t) = t form a coset of
##  the stabiliser of t in Aut(K2), which is small.
##
##  usage: Read( this ); FS76_MakeClosureRows( n, [ types ] );
##
LoadPackage( "FusionSystems", false );
if not IsBound( FS76_ORDER ) then Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order76/scripts/common.g" ) ); fi;
Read( Concatenation( FS76_REPO, "/order76/scripts/closure_tables.g" ) );

# the recursion uses the closures of GL_m(p), m < n: take them from the
# complete rows of the tables of smaller degree
FS76_SeedClosureCache := function( nmax )
    local n, f, name, r, t0, key, F, mat;
    F := FS76_F; mat := m -> ImmutableMatrix( F, m * One( F ) );
    for n in [ 2 .. nmax ] do
        f := FS76_ClosureTableFile( n );
        if not IsExistingFile( f ) then continue; fi;
        Read( f );
        name := Concatenation( "GLTABLE_C", FS76_PName, "_", String( n ) );
        for r in ValueGlobal( name ) do
            if Length( r.incomplete ) > 0 then continue; fi;
            t0 := mat( r.Tmats[1] );
            key := Concatenation( "c", String( n ), "_", String( FS76_P ), "_", String( CC_JordanType( t0 ) ), "_", String( false ) );
            CC.cache.( key ) := rec( t0 := t0, gens := Concatenation( [ [ t0 ] ], List( r.closures, c -> List( c.gens, mat ) ) ), perm := fail );
        od;
    od;
end;

# a faithful permutation representation of the group generated by the
# matrices mats (on the orbits of the basis vectors); the i-th permutation
# corresponds to the i-th matrix
FS76_MatPermRep := function( mats, F )
    local n, seeds, orb, gens;
    n := Length( mats[1] );
    seeds := List( IdentityMat( n, F ), v -> ImmutableVector( F, v ) );
    orb := Set( Concatenation( Orbits( Group( mats ), seeds, OnRight ) ) );
    gens := List( mats, m -> PermList( List( orb, v -> PositionSorted( orb, v * m ) ) ) );
    return rec( G := Group( gens, () ), gens := gens );
end;

FS76_ClosureRecord := function( mats, rp, F )
    local M, r;
    r := rec( mats := mats, G := rp.G, gens := rp.gens, size := Size( rp.G ) );
    M := GModuleByMats( mats, F );
    r.inv := [ r.size, SortedList( List( MTX.CompositionFactors( M ), c -> c.dimension ) ), Length( MTX.BasisModuleEndomorphisms( M ) ) ];
    return r;
end;

# are the closures of the records r1, r2 (mats[1] = t in both) conjugate under C_GL(t)?
FS76_SameClosureClass := function( r1, r2, F )
    local iso, x, al, be, imgs, M1, M2, X;
    if r1.inv <> r2.inv then return false; fi;
    iso := IsomorphismGroups( r1.G, r2.G );
    if iso = fail then return false; fi;
    if not IsBound( r2.aut ) then
        r2.aut := AutomorphismGroup( r2.G );
        r2.stab := Stabilizer( r2.aut, r2.gens[1] );
        r2.hom := GroupHomomorphismByImagesNC( r2.G, Group( r2.mats ), r2.gens, r2.mats );
        if Size( r2.stab ) > 20000 then CC_Log( "  (stabiliser of t in Aut(K) of order ", Size( r2.stab ), ")" ); fi;
    fi;
    x := ImageElm( iso, r1.gens[1] );
    al := RepresentativeAction( r2.aut, x, r2.gens[1] );
    if al = fail then return false; fi;
    M1 := GModuleByMats( r1.mats, F );
    for be in r2.stab do
        imgs := List( r1.gens, g -> ImagesRepresentative( r2.hom, ImageElm( be, ImageElm( al, ImageElm( iso, g ) ) ) ) );
        if imgs[1] <> r2.mats[1] then Error( "the isomorphism does not fix t" ); fi;
        M2 := GModuleByMats( imgs, F );
        X := MTX.IsomorphismModules( M1, M2 );
        if X <> fail then
            if not ( ForAll( [ 1 .. Length( imgs ) ], i -> X^-1 * r1.mats[i] * X = imgs[i] ) or ForAll( [ 1 .. Length( imgs ) ], i -> X * r1.mats[i] * X^-1 = imgs[i] ) ) then
                Error( "unexpected convention of MTX.IsomorphismModules" );
            fi;
            return true;
        fi;
    od;
    return false;
end;

FS76_AddClosureRecords := function( list, new, F )
    local r;
    for r in new do
        if not ForAny( list, s -> FS76_SameClosureClass( r, s, F ) ) then Add( list, r ); fi;
    od;
end;

#############################################################################
##  (A) the closures <> T containing t inside the stabiliser of the
##  t-invariant subspace W (rows: a basis), as records
FS76_ParabolicClosuresMatrix := function( n, t, W )
    local F, p, k, d, comp, P, Pinv, tn, t1, t2, y0, prods, one, zero, elem, ll, tbar, Dmat, st, imD, fac, dq, Bqinv, coords, lift, a1, a2,
          cgens, c, act, Amats, q0, orb, from, by, dict, i, j, v, res, Kbargens, gensbar, g, rp, fp, H, fg, rels, nu, evalrel, R, Yl, e, R1, Rrest,
          ns, Z1, xb, cands, q, y, z, Ylist, Ms, pos, x, uX, y2, nfound;
    F := FS76_F; p := FS76_P; k := Length( W ); d := k * ( n - k );
    comp := BaseSteinitzVectors( IdentityMat( n, F ), W ).factorspace;
    P := ImmutableMatrix( F, Concatenation( List( W, ShallowCopy ), List( comp, ShallowCopy ) ) );
    Pinv := P^-1;
    tn := P * t * Pinv;
    if not IsZero( tn{[ 1 .. k ]}{[ k + 1 .. n ]} ) then Error( "W is not invariant" ); fi;
    t1 := ImmutableMatrix( F, tn{[ 1 .. k ]}{[ 1 .. k ]} );
    t2 := ImmutableMatrix( F, tn{[ k + 1 .. n ]}{[ k + 1 .. n ]} );
    if IsOne( t1 ) and IsOne( t2 ) then return []; fi;
    one := IdentityMat( n, F ); zero := ListWithIdenticalEntries( d, Zero( F ) );
    # the matrix (A, B, Y) for the block diagonal matrix g = (A, B) and the vector y of Y
    elem := function( g, y )
        local M, i, j;
        M := List( g, ShallowCopy );
        for i in [ 1 .. n - k ] do for j in [ 1 .. k ] do M[ k + i ][ j ] := y[ ( i - 1 ) * k + j ]; od; od;
        return ImmutableMatrix( F, M );
    end;
    ll := M -> Concatenation( List( [ k + 1 .. n ], i -> List( [ 1 .. k ], j -> M[i][j] ) ) );
    tbar := elem( tn, zero );
    y0 := ll( tn );
    # D: X -> t2 X - X t1, the classes modulo Im(D)
    Dmat := [];
    for j in [ 1 .. d ] do
        e := ShallowCopy( zero ); e[j] := One( F );
        uX := elem( one, e );
        Add( Dmat, ll( uX^-1 * tbar * uX ) );
    od;
    imD := BaseMat( Dmat );
    if Length( imD ) = 0 then
        fac := IdentityMat( d, F ); Bqinv := IdentityMat( d, F );
    elif Length( imD ) = d then
        fac := []; Bqinv := imD^-1;
    else
        st := BaseSteinitzVectors( IdentityMat( d, F ), imD );
        fac := st.factorspace;
        Bqinv := Concatenation( fac, st.subspace )^-1;
    fi;
    dq := Length( fac );
    coords := y -> ImmutableVector( F, ( y * Bqinv ){[ 1 .. dq ]} );
    lift := function( q ) if dq = 0 then return ShallowCopy( zero ); fi; return q * fac; end;
    # C_L(tbar) = C(t1) x C(t2) and its action on the classes
    a1 := CC_Ambient( k, p ); a2 := CC_Ambient( n - k, p );
    cgens := [];
    for c in GeneratorsOfGroup( Centralizer( a1.Gp, CC_Perm( a1, t1 ) ) ) do
        Add( cgens, CC_BlockDiag( F, CC_Mat( a1, c ), IdentityMat( n - k, F ) ) );
    od;
    for c in GeneratorsOfGroup( Centralizer( a2.Gp, CC_Perm( a2, t2 ) ) ) do
        Add( cgens, CC_BlockDiag( F, IdentityMat( k, F ), CC_Mat( a2, c ) ) );
    od;
    cgens := Filtered( cgens, c -> not IsOne( c ) );
    if ForAny( cgens, c -> c * tbar <> tbar * c ) then Error( "C_L(tbar)" ); fi;
    act := function( c, y ) return ll( c^-1 * elem( tbar, y ) * c ); end;
    q0 := coords( y0 );
    orb := [ q0 ]; from := [ 0 ]; by := [ 0 ];
    if dq > 0 then
        Amats := List( cgens, c -> ImmutableMatrix( F, List( fac, f -> coords( act( c, f ) ) ) ) );
        dict := NewDictionary( q0, true, F^dq );
        AddDictionary( dict, q0, 1 );
        i := 1;
        while i <= Length( orb ) do
            for j in [ 1 .. Length( Amats ) ] do
                v := ImmutableVector( F, orb[i] * Amats[j] );
                if LookupDictionary( dict, v ) = fail then
                    Add( orb, v ); Add( from, i ); Add( by, j );
                    AddDictionary( dict, v, Length( orb ) );
                fi;
            od;
            i := i + 1;
        od;
    fi;
    prods := CC_ProductClosures( p, k, n - k, t1, t2 );
    res := [];
    for Kbargens in prods do
        gensbar := [ tbar ];
        for g in Kbargens do
            g := ImmutableMatrix( F, g );
            if not IsOne( g ) and not g in gensbar then Add( gensbar, g ); fi;
        od;
        if ForAny( gensbar, g -> not IsZero( g{[ 1 .. k ]}{[ k + 1 .. n ]} ) or not IsZero( g{[ k + 1 .. n ]}{[ 1 .. k ]} ) ) then Error( "not block diagonal" ); fi;
        nu := Length( gensbar );
        if nu = 1 then continue; fi;
        rp := FS76_MatPermRep( gensbar, F );
        if Size( rp.G ) = p then continue; fi;                   # Kbar = Tbar gives K = T
        if FS_PPart( Size( rp.G ), p ) <> p then Error( "the p-part of a Levi closure" ); fi;
        # the fibre products of CC_ProductClosures need not be generated by the conjugates of tbar
        if Size( NormalClosure( rp.G, Group( rp.gens[1] ) ) ) <> Size( rp.G ) then continue; fi;
        fp := IsomorphismFpGroupByGenerators( rp.G, rp.gens );
        H := Range( fp ); fg := FreeGeneratorsOfFpGroup( H ); rels := RelatorsOfFpGroup( H );
        if Length( fg ) <> nu then Error( "presentation" ); fi;
        evalrel := function( Ylist )
            local Ms;
            Ms := List( [ 1 .. nu ], i -> elem( gensbar[i], Ylist[i] ) );
            return Concatenation( List( rels, r -> ll( MappedWord( r, fg, Ms ) ) ) );
        end;
        if not IsZero( evalrel( List( [ 1 .. nu ], i -> zero ) ) ) then Error( "the generators do not satisfy the relators" ); fi;
        R := [];
        for i in [ 1 .. nu ] do for j in [ 1 .. d ] do
            Yl := List( [ 1 .. nu ], x -> zero ); e := ShallowCopy( zero ); e[j] := One( F ); Yl[i] := e;
            Add( R, evalrel( Yl ) );
        od; od;
        R1 := R{[ 1 .. d ]}; Rrest := R{[ d + 1 .. nu * d ]};
        # the possible Y_1: the classes X(Kbar)
        ns := NullspaceMat( R );
        Z1 := BaseMat( List( ns, v -> v{[ 1 .. d ]} ) );
        if Length( imD ) > 0 and ( Length( Z1 ) = 0 or RankMat( Concatenation( Z1, imD ) ) <> Length( Z1 ) ) then Error( "the coboundaries are not cocycles" ); fi;
        if dq = 0 then xb := []; else xb := BaseMat( List( Z1, coords ) ); fi;
        # the classes of X(Kbar) in the orbit of [Y0], up to scalars
        cands := [];
        if IsZero( q0 ) then
            cands := [ q0 ];
        elif Length( xb ) > 0 then
            cands := Filtered( List( NormedRowVectors( VectorSpace( F, xb ) ), v -> ImmutableVector( F, v ) ), v -> LookupDictionary( dict, v ) <> fail );
        fi;
        nfound := 0;
        for q in cands do
            y := lift( q );
            z := SolutionMat( Rrest, -y * R1 );
            if z = fail then Error( "no complement for a class of X(Kbar)" ); fi;
            Ylist := Concatenation( [ y ], List( [ 1 .. nu - 1 ], i -> z{[ ( i - 1 ) * d + 1 .. i * d ]} ) );
            if not IsZero( evalrel( Ylist ) ) then Error( "the complement does not satisfy the relators" ); fi;
            Ms := List( [ 1 .. nu ], i -> elem( gensbar[i], Ylist[i] ) );
            # c in C_L(tbar) with [Y0] c = [Y]
            c := one;
            if dq > 0 then
                pos := LookupDictionary( dict, q );
                while pos > 1 do c := cgens[ by[pos] ] * c; pos := from[pos]; od;
            fi;
            Ms := List( Ms, M -> c * M * c^-1 );
            y2 := ll( Ms[1] );
            if dq > 0 and coords( y2 ) <> q0 then Error( "transversal" ); fi;
            x := SolutionMat( Dmat, y0 - y2 );
            if x = fail then Error( "the class of t" ); fi;
            uX := elem( one, x );
            Ms := List( Ms, M -> uX^-1 * M * uX );
            if Ms[1] <> tn then Error( "t is not in the complement" ); fi;
            Ms := List( Ms, M -> ImmutableMatrix( F, Pinv * M * P ) );
            if Ms[1] <> t then Error( "t is not in the complement (2)" ); fi;
            Add( res, FS76_ClosureRecord( Ms, rp, F ) );
            nfound := nfound + 1;
        od;
        CC_Log( "  Levi closure of order ", Size( rp.G ), ": dim H^1(T,U) classes ", dq, ", dim X = ", Length( xb ), ", orbit of [t] ", Length( orb ), ", ", nfound, " closures" );
    od;
    return res;
end;

#############################################################################
##  the row of the table for the Jordan type lam
FS76_MatrixClosureRow := function( n, lam )
    local F, p, a, t, tp, C, Cmat, subs, orbs, W, recs, new, r, irr, mats, rp, row, c, desc, M, t0, x, sample;
    F := FS76_F; p := FS76_P;
    t0 := Runtime();
    a := CC_Ambient( n, p );
    t := CC_JordanMatrix( F, lam ); tp := CC_Perm( a, t );
    CC.incomplete := [];
    CC_Log( "GL(", n, ",", p, "), Jordan type ", lam, " (matrix method)" );
    C := Centralizer( a.Gp, tp );
    Cmat := Group( List( GeneratorsOfGroup( C ), c -> CC_Mat( a, c ) ), a.one );
    recs := [];
    # (A) reducible closures
    subs := CC_InvariantSubspaces( a, t );
    orbs := Orbits( Cmat, subs, OnSubspacesByCanonicalBasis );
    CC_Log( Length( subs ), " invariant subspaces in ", Length( orbs ), " orbits" );
    for W in List( orbs, o -> o[1] ) do
        new := FS76_ParabolicClosuresMatrix( n, t, W );
        x := Length( recs );
        FS76_AddClosureRecords( recs, new, F );
        CC_Log( "subspace of dimension ", Length( W ), ": ", Length( new ), " closures, ", Length( recs ) - x, " new" );
    od;
    # (B) irreducible closures
    irr := CC_ClosuresGLCore( a, t, true );
    new := [];
    for r in irr do
        if Size( r.K ) = p then continue; fi;
        mats := Concatenation( [ t ], Filtered( CC_MatGens( a, r.K ), m -> m <> t ) );
        rp := FS76_MatPermRep( mats, F );
        if Size( rp.G ) <> Size( r.K ) then Error( "permutation representation" ); fi;
        Add( new, FS76_ClosureRecord( mats, rp, F ) );
    od;
    x := Length( recs );
    FS76_AddClosureRecords( recs, new, F );
    CC_Log( "irreducible: ", Length( new ), " closures, ", Length( recs ) - x, " new" );
    row := rec( Ttype := Concatenation( "C", FS76_PName ), jordan := lam, Tmats := [ t ], NT := Size( C ) * ( p - 1 ), incomplete := ShallowCopy( CC.incomplete ), closures := [] );
    for r in recs do
        desc := CALL_WITH_CATCH( StructureDescription, [ r.G ] );
        if desc[1] then desc := desc[2]; else desc := Concatenation( "order ", String( r.size ) ); fi;
        M := GModuleByMats( r.mats, F );
        Add( row.closures, rec( size := r.size, desc := desc, NKT := Size( Normalizer( r.G, Group( r.gens[1] ) ) ),
             composition := List( MTX.CompositionFactors( M ), m -> m.dimension ), irreducible := MTX.IsIrreducible( M ), gens := r.mats ) );
    od;
    SortBy( row.closures, c -> [ c.size, c.desc ] );
    CC_Log( "TYPE ", lam, ": ", Length( row.closures ), " closures ", List( row.closures, c -> [ c.size, c.desc, c.composition ] ), " (", Runtime() - t0, " ms); incomplete = ", row.incomplete );
    return row;
end;

# write the table of GL_n(p) with the given rows (the format of closure_tables.g)
FS76_WriteClosureTable := function( n, rows )
    local file, name, out, ints, r, c;
    ints := m -> List( m, row -> List( row, IntFFE ) );
    file := FS76_ClosureTableFile( n );
    name := Concatenation( "GLTABLE_C", FS76_PName, "_", String( n ) );
    out := OutputTextFile( file, false );
    SetPrintFormattingStatus( out, false );
    AppendTo( out, "# GL(", n, ",", FS76_P, ") look-up table for cyclic T = <t> of order ", FS76_P, ": the t-closures K (t in K = <t^K>, |K|_", FS76_P, " = ", FS76_P, ", K <> T), one per C_{GL}(t)-class\n" );
    AppendTo( out, name, " := [\n" );
    for r in rows do
        AppendTo( out, "rec( Ttype := \"", r.Ttype, "\", jordan := ", r.jordan, ", Tmats := ", List( r.Tmats, ints ), ", NT := ", r.NT, ", incomplete := ", r.incomplete, ",\n   closures := [\n" );
        for c in r.closures do
            AppendTo( out, "     rec( size := ", c.size, ", desc := \"", c.desc, "\", NKT := ", c.NKT, ", irreducible := ", c.irreducible,
                      ", composition := ", c.composition, ", gens := ", List( c.gens, ints ), " ),\n" );
        od;
        AppendTo( out, "   ] ),\n" );
    od;
    AppendTo( out, "];\n" );
    CloseStream( out );
end;

# The rows of the given Jordan types (default: all) of the table of GL_n(p);
# complete rows of an existing table are kept.  With a third argument true
# nothing is written (comparison with an existing table).
FS76_MakeClosureRows := function( arg )
    local n, types, dry, F, file, name, rows, r, lam, row, old;
    n := arg[1]; F := FS76_F;
    types := CC_UnipotentTypes( n );
    if Length( arg ) > 1 and Length( arg[2] ) > 0 then types := arg[2]; fi;
    dry := Length( arg ) > 2 and arg[3];
    if dry then
        CC.log := FS76_Path( "logs/gl", String( n ), "_c", FS76_PName, "_matrix_check.log" );
    else
        CC.log := FS76_Path( "logs/gl", String( n ), "_c", FS76_PName, "_closures.log" );
    fi;
    AppendTo( CC.log, "# (re)start (matrix method)\n" );
    FS76_SeedClosureCache( n - 1 );
    rows := [];
    file := FS76_ClosureTableFile( n );
    name := Concatenation( "GLTABLE_C", FS76_PName, "_", String( n ) );
    old := [];
    if IsExistingFile( file ) then
        Read( file );
        for r in ValueGlobal( name ) do
            if Length( r.incomplete ) = 0 then
                r := ShallowCopy( r );
                r.Tmats := List( r.Tmats, m -> ImmutableMatrix( F, m * One( F ) ) );
                r.closures := List( r.closures, function( c ) c := ShallowCopy( c ); c.gens := List( c.gens, m -> ImmutableMatrix( F, m * One( F ) ) ); return c; end );
                Add( old, r );
            fi;
        od;
    fi;
    if not dry then rows := old; fi;
    for lam in types do
        if not dry and ForAny( rows, r -> r.jordan = lam ) then continue; fi;
        row := FS76_MatrixClosureRow( n, lam );
        Add( rows, row );
        if dry then
            r := First( old, r -> r.jordan = lam );
            if r <> fail then
                CC_Log( "COMPARE ", lam, ": matrix method ", List( row.closures, c -> [ c.size, c.NKT, c.composition ] ), ", table ", List( r.closures, c -> [ c.size, c.NKT, c.composition ] ),
                        ", NT ", row.NT, " / ", r.NT, ": ", List( row.closures, c -> [ c.size, c.NKT, SortedList( c.composition ) ] ) = List( r.closures, c -> [ c.size, c.NKT, SortedList( c.composition ) ] ) and row.NT = r.NT );
            fi;
        else
            FS76_WriteClosureTable( n, rows );
        fi;
    od;
    CC_Log( "DONE" );
    return rows;
end;
