#############################################################################
##
##  autclass2.g   Aut(P) for groups P with P' <= Phi(P) <= Z(P), Phi(P) elementary abelian  (REDUCTION.md, 11.9)
##
##  AutPGrp does not finish for the special groups P = 3^{3+6} that occur as normal subgroups of index 3 in groups S of order 3^10:  it needs the stabiliser
##  of a subspace of dimension 12 of the exterior square of GF(3)^6 in GL_6(3).  Here this stabiliser is computed by linear algebra.
##
##  V := P/Phi(P), W := Phi(P), d := dim V, w := dim W;  B_1, ..., B_w the alternating matrices of the commutator map V x V -> W, Pi the matrix of the
##  linear map V -> W, x -> x^3.  An automorphism of P induces g in GL(V) and c in GL(W) with
##       g B_i g^T = C_i := sum_j c[j][i] B_j  for all i,     g Pi = Pi c,                                                                             (1)
##  and every pair (g,c) with (1) comes from automorphisms of P (exactly |W|^d of them).  Put k := (g^T)^-1:  (1) is equivalent to
##       g B_i = C_i k  for all i,   g Pi = Pi c      (linear in (g,k) for a fixed c)      and      g k^T = 1.                                          (2)
##  For each c the space U_c of the solutions of the linear equations is computed, and its elements are tested for g k^T = 1.  The set of all c with a
##  solution is a subgroup Gamma of GL(W);  it is found by testing one element of each double coset of the subgroup that is already known.
##
##  S1_Class2Data( P )   the record (V, W, B_i, Pi), or fail if P is not of this type
##  S1_Class2AV( D )     rec( gens (pairs [g,c]), order ) for the group A_V of all pairs (g,c), or fail if a space U_c is too large
##  S1_Class2Aut( P )    a record with the components size, glAutos, agAutos (as AutomorphismGroupPGroup), and AV, or fail
##  S1_Class2Handle( P, r )   the handle of Aut(P) for the package FusionSystems
##  At the end of the file both are linked into the programs:  they are used for all P with Phi(P) = Z(P) elementary abelian, |P| >= 3^8 and rank at least 6
##  that are not extraspecial.
##
if not IsBound( S1_C2_MAXDIM ) then S1_C2_MAXDIM := 12; fi;     # all elements of U_c are listed if dim U_c is at most this number (random elements are tried first)
if not IsBound( S1_C2_INFO ) then S1_C2_INFO := false; fi;
S1_C2Say := function( arg ) if S1_C2_INFO then CallFuncList( Print, Concatenation( [ "#A2 " ], arg, [ "\n" ] ) ); fi; end;;

S1_Class2Data := function( P )
    local F, W, v, w, d, n, ex, B, Pi, i, a, b, c;
    F := GF( 3 ); W := FrattiniSubgroup( P );
    if Size( W ) = 1 or not IsElementaryAbelian( W ) or not IsSubset( Center( P ), W ) then return fail; fi;
    v := ModuloPcgs( P, W ); w := Pcgs( W ); d := Length( v ); n := Length( w ); ex := x -> ExponentsOfPcElement( w, x ) * One( F );
    c := List( [ 1 .. d ], a -> List( [ 1 .. d ], b -> ex( Comm( v[a], v[b] ) ) ) );
    B := List( [ 1 .. n ], i -> ImmutableMatrix( F, List( [ 1 .. d ], a -> List( [ 1 .. d ], b -> c[a][b][i] ) ) ) );
    Pi := ImmutableMatrix( F, List( v, x -> ex( x^3 ) ) );
    return rec( P := P, W := W, v := v, w := w, d := d, n := n, B := B, Pi := Pi, exp3 := IsZero( Pi ) );
end;;

# the matrix of the linear equations (2):  one row for each unknown (g[a][c], then k[a][c]);  the part that does not depend on c, and the parts for c[j][i] = 1
S1_Class2System := function( D )
    local F, d, n, eq, one, M0, Mc, a, b, c, i, j, r, u;
    F := GF( 3 ); one := One( F ); d := D.d; n := D.n; eq := n * d^2 + n * d; u := 2 * d^2;
    M0 := NullMat( u, eq, F );
    for a in [ 1 .. d ] do for c in [ 1 .. d ] do
        r := M0[ (a-1)*d + c ];
        for i in [ 1 .. n ] do
            for b in [ 1 .. d ] do r[ (i-1)*d^2 + (a-1)*d + b ] := D.B[i][c][b]; od;          # ( g B_i )[a][b]
            r[ n*d^2 + (a-1)*n + i ] := D.Pi[c][i];                                            # ( g Pi )[a][i]
        od;
    od; od;
    Mc := List( [ 1 .. n ], j -> List( [ 1 .. n ], function( i ) local M; M := NullMat( u, eq, F );
        for c in [ 1 .. d ] do for b in [ 1 .. d ] do for a in [ 1 .. d ] do                   # - ( C_i k )[a][b], the part - B_j[a][c] k[c][b]
            M[ d^2 + (c-1)*d + b ][ (i-1)*d^2 + (a-1)*d + b ] := -D.B[j][a][c]; od; od; od;
        return ImmutableMatrix( F, M ); end ) );
    D.M0 := ImmutableMatrix( F, M0 ); D.Mc := Mc;
    # the inhomogeneous part (P not of exponent 3):  g Pi = Pi c
    D.rhs := function( c ) local x, y; x := ListWithIdenticalEntries( eq, Zero( F ) ); y := D.Pi * c;
        for a in [ 1 .. d ] do for i in [ 1 .. n ] do x[ n*d^2 + (a-1)*n + i ] := y[a][i]; od; od; return ImmutableVector( F, x ); end;
end;;

# the pairs (g,c) for a given c:  rec( dim, one solution g or fail, all := list of all solutions if ALL ), or fail (space too large)
S1_Class2Solve := function( D, c, ALL )
    local F, d, M, i, j, N, v0, e, mat, ok, res, x, id, tries, L1, L2, one, y, z, r1, r2;
    F := GF( 3 ); d := D.d; M := D.M0; id := IdentityMat( d, F );
    for j in [ 1 .. D.n ] do for i in [ 1 .. D.n ] do if not IsZero( c[j][i] ) then M := M + c[j][i] * D.Mc[j][i]; fi; od; od;
    N := NullspaceMat( M ); e := Length( N );
    if D.exp3 then v0 := fail; if e = 0 then return rec( dim := 0, g := fail, all := [] ); fi; v0 := 0 * N[1];
    else v0 := SolutionMat( M, D.rhs( c ) ); if v0 = fail then return rec( dim := -1, g := fail, all := [] ); fi; fi;
    mat := function( x, o ) return ImmutableMatrix( F, List( [ 1 .. d ], a -> x{[ o + (a-1)*d + 1 .. o + a*d ]} ) ); end;
    ok := function( x ) return mat( x, 0 ) * TransposedMat( mat( x, d^2 ) ) = id; end;
    if e = 0 then if ok( v0 ) then return rec( dim := 0, g := mat( v0, 0 ), all := [ mat( v0, 0 ) ] ); else return rec( dim := 0, g := fail, all := [] ); fi; fi;
    if not ALL then
        for tries in [ 1 .. Minimum( 200, 3^e ) ] do x := v0 + List( [ 1 .. e ], i -> Random( F ) ) * N; if ok( x ) then return rec( dim := e, g := mat( x, 0 ) ); fi; od;
    fi;
    if e > S1_C2_MAXDIM then return fail; fi;
    # all elements of the space, as sums y + z;  first the entry (1,1) of g k^T = 1, then the complete equation
    res := []; one := One( F ); i := QuoInt( e, 2 ); r1 := [ 1 .. d ]; r2 := [ d^2 + 1 .. d^2 + d ];
    L1 := [ v0 ]; for x in N{[ 1 .. i ]} do L1 := Concatenation( L1, List( L1, y -> y + x ), List( L1, y -> y - x ) ); od;
    L2 := [ 0 * v0 ]; for x in N{[ i+1 .. e ]} do L2 := Concatenation( L2, List( L2, y -> y + x ), List( L2, y -> y - x ) ); od;
    for y in L1 do for z in L2 do
        x := y + z;
        if x{r1} * x{r2} = one and ok( x ) then if not ALL then return rec( dim := e, g := mat( x, 0 ) ); fi; Add( res, mat( x, 0 ) ); fi;
    od; od;
    if Length( res ) = 0 then return rec( dim := e, g := fail, all := [] ); fi;
    return rec( dim := e, g := res[1], all := res );
end;;

S1_Class2AV := function( D )
    local F, G, el, pos, n, r, I, gensI, H, x, known, state, gens, gam, i, c, s, perms, lp, rp, ntest, orb, todo, y, col, colour, phis, t0, sz, idn;
    F := GF( 3 ); n := D.n; t0 := Runtime(); S1_Class2System( D ); idn := IdentityMat( n, F );
    # the isometries (c = 1)
    r := S1_Class2Solve( D, idn, true ); if r = fail then return fail; fi;
    I := r.all; gensI := []; H := Group( IdentityMat( D.d, F ) );
    while Size( H ) < Length( I ) do x := Random( I ); if not x in H then Add( gensI, x ); H := Group( gensI ); fi; od;
    if Size( H ) <> Length( I ) then Error( "S1_Class2AV: isometry group" ); fi;
    S1_C2Say( "dim U_1 = ", r.dim, ", isometries ", Size( H ), ", ", Runtime() - t0, " ms" );
    # colours of the forms B_f, f in the dual of W:  c maps B_f to B_{cf}
    phis := Filtered( Elements( F^n ), f -> not IsZero( f ) );
    colour := f -> [ RankMat( Sum( [ 1 .. n ], i -> f[i] * D.B[i] ) ), IsZero( D.Pi * f ) ];
    col := List( phis, colour );
    G := GL( n, 3 ); el := AsSSortedList( G ); state := ListWithIdenticalEntries( Length( el ), 0 );      # 0 open, 1 in Gamma, 2 not in Gamma
    for i in [ 1 .. Length( el ) ] do c := TransposedMat( el[i] ); if ForAny( [ 1 .. Length( phis ) ], k -> col[ PositionSorted( phis, phis[k] * c ) ] <> col[k] ) then state[i] := 2; fi; od;
    gens := []; gam := []; lp := []; rp := []; ntest := 0; state[ PositionSorted( el, One( G ) ) ] := 1;
    orb := function( i, val )            # the double coset of el[i] under the known subgroup gets the value val
        local o, k, p, j;
        o := [ i ]; state[i] := val; k := 1;
        while k <= Length( o ) do for p in Concatenation( lp, rp ) do j := p[ o[k] ]; if state[j] <> val then state[j] := val; Add( o, j ); fi; od; k := k + 1; od;
    end;
    i := 1;
    while i <= Length( el ) do
        if state[i] <> 0 then i := i + 1; continue; fi;
        r := S1_Class2Solve( D, el[i], false ); ntest := ntest + 1; if r = fail then return fail; fi;
        if r.g = fail then orb( i, 2 );
        else
            Add( gens, [ r.g, el[i] ] ); Add( gam, el[i] ); c := el[i];
            Add( lp, List( el, y -> PositionSorted( el, c * y ) ) ); Add( rp, List( el, y -> PositionSorted( el, y * c ) ) );
            for y in Elements( Group( gam ) ) do state[ PositionSorted( el, y ) ] := 1; od;
            for y in [ 1 .. Length( el ) ] do if state[y] = 2 then orb( y, 3 ); fi; od; state := List( state, function( z ) if z = 3 then return 2; fi; return z; end );
            i := 1;
        fi;
    od;
    if Length( gam ) = 0 then sz := 1; else sz := Size( Group( gam ) ); fi;
    if Number( state, z -> z = 1 ) <> sz then Error( "S1_Class2AV: Gamma" ); fi;
    S1_C2Say( "|Gamma| = ", sz, ", ", ntest, " elements of GL(W) tested, ", Runtime() - t0, " ms" );
    return rec( gens := Concatenation( List( gensI, g -> [ g, idn ] ), gens ), isom := Size( H ), gamma := sz, order := Size( H ) * sz, dim := r.dim );
end;;

S1_Class2Aut := function( P )
    local D, A, gensP, lift, gl, ag, i, a;
    D := S1_Class2Data( P ); if D = fail or D.n > 3 then return fail; fi;                      # (all elements of GL(W) are listed)
    A := S1_Class2AV( D ); if A = fail then return fail; fi;
    gensP := Concatenation( AsList( D.v ), AsList( D.w ) );
    lift := function( x )
        local im, r;
        im := List( [ 1 .. D.d ], a -> PcElementByExponents( D.v, List( x[1][a], IntFFE ) ) );
        Append( im, List( [ 1 .. D.n ], i -> PcElementByExponents( D.w, List( x[2][i], IntFFE ) ) ) );
        r := GroupHomomorphismByImages( P, P, gensP, im ); if r = fail or not IsBijective( r ) then Error( "S1_Class2Aut: not an automorphism" ); fi;
        return r;
    end;
    gl := List( A.gens, lift ); ag := [];
    for a in [ 1 .. D.d ] do for i in [ 1 .. D.n ] do
        Add( ag, GroupHomomorphismByImagesNC( P, P, gensP, List( gensP, function( y ) if y = D.v[a] then return y * D.w[i]; fi; return y; end ) ) );
    od; od;
    for a in ag do SetIsBijective( a, true ); od;
    return rec( size := 3^( D.d * D.n ) * A.order, glAutos := gl, agAutos := ag, AV := A, D := D, lift := lift, class2 := true );
end;;

##  S1_Class2Handle( P, r )   the handle of Aut(P) for the package (see FS_AutHandle) from the record r = S1_Class2Aut( P ):
##  * A_V soluble: a pc group with a pcgs through the elementary abelian group of the |W|^d central automorphisms;
##  * otherwise, P of exponent 3: Aut(P) is the automorphism group of the Lie algebra L = V + W with the bracket of P (x + y + [x,y]/2 is the product of P;
##    here P is identified with L), so it acts linearly on L;  the model is the permutation group on the vectors of L that are not in W.
##  * otherwise, P of exponent 9:  a permutation group on elements of P (the nice monomorphism of GAP for groups of automorphisms).
S1_Class2Handle := function( P, r )
    local F, D, d, n, h, A, ind, H, iso, pch, s, lifts, gens, pc, rel, f, col, i, j, k, ex, G, pcs, word, inv, cent, half, vecs, toL, fromL, lin, perm, pos, id9, cgens, m;
    F := GF( 3 ); D := r.D; d := D.d; n := D.n; cent := r.agAutos;
    h := rec( X := P, p := 3, autrec := rec( glAutos := r.glAutos, agAutos := r.agAutos, glOrder := 0, size := r.size ) );
    A := Group( Concatenation( r.glAutos, cent ), IdentityMapping( P ) ); SetSize( A, r.size ); SetIsGroupOfAutomorphisms( A, true ); h.group := A;
    # the pair (g,c) of an automorphism, as a block matrix
    ind := function( a )
        local M, i, y;
        M := NullMat( d + n, d + n, F );
        for i in [ 1 .. d ] do M[i]{[ 1 .. d ]} := ExponentsOfPcElement( D.v, ImagesRepresentative( a, D.v[i] ) ) * One( F ); od;
        for i in [ 1 .. n ] do M[d+i]{[ d+1 .. d+n ]} := ExponentsOfPcElement( D.w, ImagesRepresentative( a, D.w[i] ) ) * One( F ); od;
        return ImmutableMatrix( F, M );
    end;
    H := Group( List( r.AV.gens, x -> ind( r.lift( x ) ) ), IdentityMat( d + n, F ) ); SetSize( H, r.AV.order );
    if IsSolvableGroup( H ) then
        iso := IsomorphismPcGroup( H ); pch := Pcgs( Image( iso ) ); s := Length( pch );
        lifts := List( pch, function( x ) local m; m := PreImagesRepresentative( iso, x ); return r.lift( [ m{[ 1 .. d ]}{[ 1 .. d ]}, m{[ d+1 .. d+n ]}{[ d+1 .. d+n ]} ] ); end );
        gens := Concatenation( lifts, cent );
        # exponents of an automorphism
        ex := function( a )
            local e, b, u, i;
            e := ExponentsOfPcElement( pch, ImagesRepresentative( iso, ind( a ) ) ); if s = 0 then b := IdentityMapping( P ); else b := MappedVector( e, lifts ); fi;
            u := []; for i in [ 1 .. d ] do Append( u, ExponentsOfPcElement( D.w, ImagesRepresentative( b, D.v[i] )^-1 * ImagesRepresentative( a, D.v[i] ) ) ); od;
            # a = b z, z central:  v_i^a = ( v_i^b )^z;  z is found from its values on the images v_i^b
            m := ind( b ){[ 1 .. d ]}{[ 1 .. d ]}; u := List( [ 1 .. d ], i -> u{[ (i-1)*n+1 .. i*n ]} ) * One( F ); u := m^-1 * u;
            return Concatenation( e, List( Concatenation( u ), IntFFE ) );
        end;
        rel := Concatenation( RelativeOrders( pch ), List( cent, x -> 3 ) ); k := s + d * n; f := FreeGroup( IsSyllableWordsFamily, k ); col := SingleCollector( f, rel ); pcs := GeneratorsOfGroup( f );
        word := e -> Product( [ 1 .. k ], i -> pcs[i]^e[i], One( f ) );
        for i in [ 1 .. s ] do SetPower( col, i, word( ex( gens[i]^rel[i] ) ) ); od;
        for i in [ 1 .. s ] do inv := gens[i]^-1; for j in [ i+1 .. k ] do SetConjugate( col, j, i, word( ex( inv * gens[j] * gens[i] ) ) ); od; od;
        UpdatePolycyclicCollector( col ); G := GroupByRws( col ); pc := FamilyPcgs( G );
        if Size( G ) <> r.size then Error( "S1_Class2Handle: size" ); fi;
        h.ispc := true; h.model := G; h.autrec.glOrder := 1;
        h.to := a -> PcElementByExponentsNC( pc, ex( a ) );
        h.from := function( x ) return MappedVector( ExponentsOfPcElement( pc, x ), gens ); end;
    else
        if not D.exp3 then                                                                       # (exponent 9: a permutation group on elements of P)
            AssignNiceMonomorphismAutomorphismGroup( A, P ); f := NiceMonomorphism( A ); G := Image( f, A );
            if Size( G ) <> r.size then Error( "S1_Class2Handle: size" ); fi;
            h.ispc := false; h.nice := f; h.model := G; h.to := a -> ImagesRepresentative( f, a ); h.from := x -> PreImagesRepresentative( f, x );
            h.inn := SubgroupNC( h.model, List( GeneratorsOfGroup( P ), g -> h.to( ConjugatorAutomorphismNC( P, g ) ) ) ); return h;
        fi;
        half := 2 * One( F );                                                                    # 1/2 = 2 in GF(3)
        cgens := Concatenation( AsList( D.v ), AsList( D.w ) ); id9 := IdentityMat( d + n, F );
        # logarithm: product v_1^a_1 ... v_d^a_d w -> the element of L;  v_1^a_1 ... v_d^a_d = exp( sum a_i v_i + 1/2 sum_{i<j} a_i a_j [v_i,v_j] )
        toL := function( x )
            local a, b, u, i, j;
            a := ExponentsOfPcElement( D.v, x ); b := PcElementByExponents( D.v, a )^-1 * x; a := a * One( F ); u := ShallowCopy( ExponentsOfPcElement( D.w, b ) * One( F ) );
            for i in [ 1 .. d ] do for j in [ i+1 .. d ] do if not IsZero( a[i] * a[j] ) then for m in [ 1 .. n ] do u[m] := u[m] + half * a[i] * a[j] * D.B[m][i][j]; od; fi; od; od;
            return Concatenation( a, u );
        end;
        fromL := function( y )
            local a, u, i, j;
            a := y{[ 1 .. d ]}; u := ShallowCopy( y{[ d+1 .. d+n ]} );
            for i in [ 1 .. d ] do for j in [ i+1 .. d ] do if not IsZero( a[i] * a[j] ) then for m in [ 1 .. n ] do u[m] := u[m] - half * a[i] * a[j] * D.B[m][i][j]; od; fi; od; od;
            return PcElementByExponents( D.v, List( a, IntFFE ) ) * PcElementByExponents( D.w, List( u, IntFFE ) );
        end;
        lin := a -> ImmutableMatrix( F, List( cgens, x -> toL( ImagesRepresentative( a, x ) ) ) );
        vecs := Filtered( AsSSortedList( F^( d + n ) ), x -> not IsZero( x{[ 1 .. d ]} ) );
        vecs := ImmutableMatrix( F, vecs ); pos := NewDictionary( vecs[1], true, F^( d + n ) ); for i in [ 1 .. Length( vecs ) ] do AddDictionary( pos, vecs[i], i ); od;
        perm := M -> PermList( List( vecs * M, x -> LookupDictionary( pos, x ) ) );
        G := Group( List( Concatenation( r.glAutos, cent ), a -> perm( lin( a ) ) ), () );
        SetSize( G, r.size ); h.ispc := false; h.model := G;
        h.to := a -> perm( lin( a ) );
        h.from := function( x )
            local im; im := List( id9{[ 1 .. d ]}, function( y ) return vecs[ LookupDictionary( pos, y )^x ]; end );
            # images of w_i:  w_i = y - ( y - w_i ) for y = v_1
            im := Concatenation( im, List( [ 1 .. n ], i -> vecs[ LookupDictionary( pos, id9[1] + id9[d+i] )^x ] - im[1] ) );
            im := GroupHomomorphismByImagesNC( P, P, cgens, List( im, fromL ) ); SetIsBijective( im, true ); return im;
        end;
    fi;
    h.inn := SubgroupNC( h.model, List( GeneratorsOfGroup( P ), g -> h.to( ConjugatorAutomorphismNC( P, g ) ) ) );
    return h;
end;;

# the use in Stages 1 and 2:  the calls of AutomorphismGroupPGroup go through ../../order39/scripts/extraspecial.g, those of FS_AutHandle through the hook
S1_Class2Record := function( P )
    local r;
    if IsBound( P!.s1class2 ) then return P!.s1class2; fi;
    if Size( P ) < 3^8 or RankPGroup( P ) < 6 or Size( Center( P ) ) <> Size( FrattiniSubgroup( P ) ) or Center( P ) <> FrattiniSubgroup( P ) or Size( Center( P ) ) = 3 then r := fail;
    else r := S1_Class2Aut( P ); fi;
    P!.s1class2 := r; return r;
end;;
if not IsBound( S1_AutPGroupOld ) and IsBound( FS39_AutomorphismGroupPGroup ) then
    S1_AutPGroupOld := FS39_AutomorphismGroupPGroup;
    FS39_AutomorphismGroupPGroup := function( arg ) local r; r := S1_Class2Record( arg[1] ); if r <> fail then return r; fi; return CallFuncList( S1_AutPGroupOld, arg ); end;
    S1_AutHookOld := FS_Options.autHandleHook;
    FS_Options.autHandleHook := function( X )
        local r;
        r := fail; if S1_AutHookOld <> fail then r := S1_AutHookOld( X ); fi; if r <> fail then return r; fi;
        r := S1_Class2Record( X ); if r <> fail then r := S1_Class2Handle( X, r ); fi; return r;
    end;
fi;
