#############################################################################
##
##  closures3.g   the candidates for O^{3'}(Aut_F(P)) when |N_S(P):P| = 3, without the group Out(P)
##                (REDUCTION.md, Section 11);  read by stages.g after ../../order39/scripts/stage2.g
##
##  Let T = Aut_S(P) = <Inn(P),t>, |T/Inn(P)| = 3, and K <= Aut(P) with T in K, K = O^{3'}(K), |K/Inn(P)|_3 = 3, O_3(K/Inn(P)) = 1.
##  The programs for the orders 3^8 and 3^9 look for the groups K/Inn(P) in Out(P).  For |P| = 3^9 the group Out(P) is often too large
##  to be written down (Aut(P) as a permutation group of degree 18,222, for example).  Here all computations are made in Aut(P) and in
##  soluble sections of it, for the groups K up to conjugation in N_Aut(P)(T).
##
##  (1) H~ = the group induced by Aut(P) on the composition factors of P/Phi(P); the kernel of psi: Aut(P) -> H~ is O_3(Aut(P)) =: R
##      (it is a 3-group, and O_3 acts trivially on composition factors).  K meet R = Inn(P), because O_3(K/Inn(P)) = 1; so K/Inn(P) is isomorphic to
##      K~ := psi(K), and x := psi(t) has order 3 if K > T.
##  (2) The groups K~ in H~ that contain <x> as a Sylow 3-subgroup, up to conjugation with C_H~(x): from the tables of GL_d(3) or by descent, with the
##      functions of ../../order39/scripts/flag_closures.g;  then up to conjugation with N~ := N_H~(<x>).
##  (3) Let O be the orbit of <t> modulo Inn(P) under psi^-1(N~), as a set of classes under R/Inn(P).  The canonical representative of a class is found by
##      linear algebra through a central series of R/Inn(P) (S1_C3Canon).  The stabiliser of the class of <t> is R W, W := N_Aut(P)(T), and
##      |W/Inn(P)| = |C_{R/Inn(P)}(t)| |N~| / |O|  (S1_C3Orbit).
##  (4) The groups K with psi(K) conjugate to K~ in N~, up to conjugation in W, correspond to the complements K' of R/Inn(P) in psi^-1(K~)/Inn(P) for which
##      the class of the subgroup <n> of K' above <x> is in O, up to conjugation in psi^-1(N_{N~}(K~)):  both are the orbits of psi^-1(N~) on the pairs
##      ( K', <n> ) with psi(K') conjugate to K~ and <n> in O, as this group is transitive on O, with stabiliser W of <t>, and on the conjugates of K~.
##      If n^g = t or t^-1 modulo Inn(P), then K = K'^g.
##  (5) K~ = D~<x> soluble, D~ = O_3'(K~):  let D_0 be a Hall 3'-subgroup of psi^-1(D~)/Inn(P).  Up to conjugation in R/Inn(P) K' = D_0<n> with n in the
##      coset n_0 C_0 above x, C_0 := C_{R/Inn(P)}(D_0), and two such groups are conjugate in R/Inn(P) if and only if the elements n are conjugate in C_0.
##      The elements n in classes of O are found layer by layer, one for each class under C_0 (S1_C3Search);  the action of N_{N~}(K~) on these classes gives
##      the groups K and their normalisers N_W(K) (S1_C3Soluble).
##  (6) For the other K~ (Alt(5), SL_2(5), 2^4:Alt(5), L_2(7), ...) the complements are found layer by layer from a presentation of K~, up to conjugation in
##      R/Inn(P) (S1_C3Complements);  here the list may contain groups K that are conjugate in W, which does no harm.
##
##  S1_Closures3( S, P )   returns rec( kind := "closures", closures := [ T, K_1, ... ], extra := [] ) with subgroups of FS_AutHandle( P ).model that
##                         contain Inn(P), or fail if one of the conditions does not hold (then the older methods are used)
##
if not IsBound( S1_C3_INFO ) then S1_C3_INFO := false; fi;
S1_C3Log := [];;

S1_C3Say := function( arg ) if S1_C3_INFO then CallFuncList( Print, Concatenation( [ "#C3 " ], arg, [ "\n" ] ) ); fi; end;;
S1_PcIso := function( G ) if IsPcGroup( G ) then return IdentityMapping( G ); else return IsomorphismPcGroup( G ); fi; end;;

# Aut(P) on the composition factors of P/Phi(P): homomorphism to a permutation group on the vectors of the factors
S1_C3Setup := function( S, P )
    local F, h, phi, V, pv, n, reps, matOf, gens, mats, B, dims, starts, bas, binv, blockOf, bl, pts, act, permOf, permMat, imgs, Gp, psi, R, v, t, bx, i, pos;
    F := GF( 3 ); h := FS_AutHandle( P );
    phi := NaturalHomomorphismByNormalSubgroup( P, FrattiniSubgroup( P ) ); V := Image( phi ); pv := Pcgs( V ); n := Length( pv );
    reps := List( pv, v -> PreImagesRepresentative( phi, v ) );
    matOf := a -> ImmutableMatrix( F, List( reps, r -> ExponentsOfPcElement( pv, ImagesRepresentative( phi, ImagesRepresentative( a, r ) ) ) * One( F ) ) );
    if h.ispc then gens := Pcgs( h.model ); else gens := GeneratorsOfGroup( h.model ); fi;
    gens := Filtered( gens, g -> not IsOne( g ) );
    mats := List( gens, g -> matOf( h.from( g ) ) );
    B := MTX.BasesCompositionSeries( GModuleByMats( mats, n, F ) );
    dims := List( [ 2 .. Length( B ) ], i -> Length( B[i] ) - Length( B[i-1] ) );
    bas := [];
    for i in [ 2 .. Length( B ) ] do Append( bas, BaseSteinitzVectors( List( B[i], ShallowCopy ), List( B[i-1], ShallowCopy ) ).factorspace ); od;
    bas := ImmutableMatrix( F, bas ); binv := bas^-1;
    starts := List( [ 1 .. Length( dims ) ], i -> Sum( dims{[ 1 .. i-1 ]} ) + 1 );
    blockOf := function( mat )
        local mm, r, k, a, b;
        mm := bas * mat * binv; r := NullMat( n, n, F );
        for k in [ 1 .. Length( dims ) ] do
            a := starts[k]; b := a + dims[k] - 1;
            if b < n and not IsZero( mm{[ a .. b ]}{[ b+1 .. n ]} ) then Error( "S1_C3Setup: the series is not invariant" ); fi;
            r{[ a .. b ]}{[ a .. b ]} := mm{[ a .. b ]}{[ a .. b ]};
        od;
        return ImmutableMatrix( F, r );
    end;
    pts := Set( Concatenation( List( [ 1 .. Length( dims ) ], k -> List( Filtered( AsList( F^dims[k] ), v -> not IsZero( v ) ), v -> [ k, Immutable( v ) ] ) ) ) );
    act := function( p, g ) local a, b; a := starts[p[1]]; b := a + dims[p[1]] - 1; return [ p[1], Immutable( p[2] * g{[ a .. b ]}{[ a .. b ]} ) ]; end;
    permMat := g -> PermList( List( pts, p -> PositionSorted( pts, act( p, g ) ) ) );
    bl := List( mats, blockOf ); imgs := List( bl, permMat );
    Gp := Group( imgs, () );
    psi := GroupHomomorphismByImagesNC( h.model, Gp, gens, imgs );
    R := Kernel( psi );
    if Size( R ) * Size( Gp ) <> Size( h.model ) then Error( "S1_C3Setup: wrong kernel" ); fi;
    v := First( Pcgs( Normalizer( S, P ) ), g -> not g in P );
    t := h.to( ConjugatorAutomorphismNC( P, v ) );
    bx := blockOf( matOf( h.from( t ) ) );
    if ImageElm( psi, t ) <> permMat( bx ) then Error( "S1_C3Setup: psi( t )" ); fi;
    return rec( h := h, n := n, dims := dims, starts := starts, Gm := Group( bl, IdentityMat( n, F ) ), Gp := Gp, psi := psi, R := R, t := t, bx := bx, x := ImageElm( psi, t ),
                permMat := permMat, blockOf := blockOf, matOf := matOf, points := pts );
end;;

# the closures of x in H~, up to conjugation with C_H~(x), as permutation groups (without <x>), or fail
S1_C3Kbars := function( d )
    local L, status, m;
    L := FS39_FlagTableClosures( d.Gm, d.bx, d.dims, d.starts, d.n ); d.how := "table";
    if L = fail then L := FS39_FlagProductClosures( d.Gm, d.bx, d.dims, d.starts, d.n ); d.how := "product"; fi;
    if L = fail then
        status := rec( ok := true ); d.how := "descent";
        m := FS_ClosuresDescent( FS_SubnormalClosure( d.Gm, Group( d.bx ) ), d.bx, d.Gm, status );
        if not status.ok then return fail; fi;
        L := FS_DedupConjugates( m, Centralizer( d.Gm, d.bx ) );
    fi;
    L := Filtered( L, K -> Size( K ) > 3 );
    return List( L, K -> Group( List( GeneratorsOfGroup( K ), d.permMat ), () ) );
end;;

# complements of Rb in the group generated by the preimages of the generators k of K~ (k[1] = x), modulo Inn(P), up to conjugation; layer by layer
# returns a list of tuples of elements of the model
S1_C3Complements := function( d, Kp )
    local h, F, gens, fp, rels, fg, ev, isoR, Rpc, Ipc, nat, Rb, ser, layers, j, Q0, Q1, mp, dim, sols, new, s, k, r, base, M, B, i, b, y, tup, co, img, rhs, part, ns, U, reps, c, w, exps, coef, comp, xx;
    h := d.h; F := GF( 3 );
    gens := [ d.x ]; U := Group( d.x );
    for y in GeneratorsOfGroup( Kp ) do if not y in U then Add( gens, y ); U := ClosureGroup( U, y ); fi; od;
    # shorter generating sets: <x,y>
    for y in GeneratorsOfGroup( Kp ) do if Size( Group( d.x, y ) ) = Size( Kp ) then gens := [ d.x, y ]; break; fi; od;
    if Length( gens ) > 2 then
        for i in [ 1 .. 200 ] do y := PseudoRandom( Kp ); if Size( Group( d.x, y ) ) = Size( Kp ) then gens := [ d.x, y ]; break; fi; od;
    fi;
    Kp := Group( gens );
    fp := IsomorphismFpGroupByGenerators( Kp, gens );
    fg := FreeGeneratorsOfFpGroup( Range( fp ) ); rels := RelatorsOfFpGroup( Range( fp ) );
    ev := function( tup ) return List( rels, r -> MappedWord( r, fg, tup ) ); end;
    isoR := S1_PcIso( d.R ); Rpc := Image( isoR ); Ipc := Image( isoR, h.inn );
    nat := NaturalHomomorphismByNormalSubgroup( Rpc, Ipc ); Rb := Image( nat );
    ser := PCentralSeries( Rb, 3 );
    sols := [ List( gens, g -> PreImagesRepresentative( d.psi, g ) ) ];
    for j in [ 1 .. Length( ser ) - 1 ] do
        mp := Pcgs( ser[j] ) mod Pcgs( ser[j+1] ); dim := Length( mp );
        b := List( mp, y -> PreImagesRepresentative( isoR, PreImagesRepresentative( nat, y ) ) );   # basis of the layer in the model
        exps := y -> ExponentsOfPcElement( mp, ImageElm( nat, ImageElm( isoR, y ) ) ) * One( F );
        new := [];
        for tup in sols do
            base := List( ev( tup ), exps );
            # the linear map ( m_1, ..., m_r ) -> relators
            M := [];
            for i in [ 1 .. Length( tup ) ] do for k in [ 1 .. dim ] do
                s := ShallowCopy( tup ); s[i] := s[i] * b[k];
                Add( M, Concatenation( List( ev( s ), exps ) - base ) );
            od; od;
            rhs := -Concatenation( base );
            part := SolutionMat( M, rhs );
            if part = fail then continue; fi;
            ns := NullspaceMat( M );
            # conjugation with the layer: u -> ( [k_i,u] )
            B := List( b, u -> Concatenation( List( tup, y -> exps( y^-1 * y^u ) ) ) );
            B := Filtered( B, v -> not IsZero( v ) );
            if Length( B ) > 0 then comp := BaseSteinitzVectors( ns, BaseMat( B ) ).factorspace; else comp := ns; fi;
            if 3^Length( comp ) > 3^8 then return fail; fi;
            for c in Tuples( Elements( F ), Length( comp ) ) do
                w := part; for i in [ 1 .. Length( comp ) ] do w := w + c[i] * comp[i]; od;
                s := [];
                for i in [ 1 .. Length( tup ) ] do
                    y := tup[i];
                    for k in [ 1 .. dim ] do coef := IntFFE( w[ (i-1)*dim + k ] ); if coef <> 0 then y := y * b[k]^coef; fi; od;
                    Add( s, y );
                od;
                Add( new, s );
            od;
        od;
        sols := new;
        if Length( sols ) = 0 then return []; fi;
        if Length( sols ) > 5000 then return fail; fi;
    od;
    for tup in sols do if not ForAll( ev( tup ), y -> y in h.inn ) then Error( "S1_C3Complements: relators" ); fi; od;
    return sols;
end;;

# Conjugacy under a group A with a normal 3-subgroup R, of the elements of the coset R t.  Q_0 = R > Q_1 > ... is a central series of R with
# elementary abelian factors, normal in A;  if u in R centralises n modulo Q_j, then u -> [n,u] Q_(j+1) is a homomorphism into the layer Q_j/Q_(j+1).
# So the canonical representative of the class n^R is found by linear algebra, layer by layer.
# the image of the group with the pcgs <cent> in the layer (vectors with elements, echelonised) and the pcgs of the kernel
S1_C3Image := function( mp, n, cent )
    local F, basis, ker, i, g, w, b, c, p;
    F := GF( 3 ); basis := []; ker := [];
    for i in [ Length( cent ), Length( cent ) - 1 .. 1 ] do
        g := cent[i]; w := ShallowCopy( ExponentsOfPcElement( mp, Comm( n, g ) ) * One( F ) );
        for b in basis do c := w[ b[3] ]; if not IsZero( c ) then w := w - c * b[1]; g := g * b[2]^( -IntFFE( c ) mod 3 ); fi; od;
        p := PositionNonZero( w );
        if p > Length( w ) then Add( ker, g ); else
            if w[p] <> One( F ) then w := -w; g := g^2; fi;
            Add( basis, [ w, g, p ] );
        fi;
    od;
    return rec( basis := basis, ker := Reversed( ker ) );
end;;
# the coordinates of n in the layer j, relative to D.t (key = the coordinates in the layers before)
S1_C3Coord := function( D, n, key, j )
    local r, k;
    r := D.t^-1 * n;
    for k in [ 1 .. j-1 ] do r := PcElementByExponents( D.mp[k], key[k] )^-1 * r; od;
    return ExponentsOfPcElement( D.mp[j], r ) * One( GF( 3 ) );
end;;
# subtract the image: [ reduced vector, conjugating element ]
S1_C3Reduce := function( basis, e, u )
    local b, c;
    for b in basis do c := e[ b[3] ]; if not IsZero( c ) then e := e - c * b[1]; u := u * b[2]^( -IntFFE( c ) mod 3 ); fi; od;
    return [ e, u ];
end;;
S1_C3Data := function( A, R, t, ser )
    local D, J;
    J := Filtered( [ 1 .. Length( ser ) - 1 ], j -> Size( ser[j] ) > Size( ser[j+1] ) );
    D := rec( A := A, R := R, t := t, ser := ser, mp := List( J, j -> Pcgs( ser[j] ) mod Pcgs( ser[j+1] ) ), level := J, prefix := fail );
    return D;
end;;
# returns [ canonical representative, conjugating element, key, pcgs of the centraliser of the canonical representative in R ]
S1_C3Canon := function( D, n )
    local cent, U, key, j, b, r;
    cent := List( Pcgs( D.R ), x -> x ); U := One( D.A ); key := [];
    for j in [ 1 .. Length( D.mp ) ] do
        b := S1_C3Image( D.mp[j], n, cent );
        r := S1_C3Reduce( b.basis, S1_C3Coord( D, n, key, j ), One( D.A ) );
        n := n^r[2]; U := U * r[2]; cent := List( b.ker, y -> y^r[2] );
        Add( key, List( r[1], IntFFE ) );
        if D.prefix <> fail and not key in D.prefix[j] then return fail; fi;
    od;
    return [ n, U, key, cent ];
end;;

# The section U/Inn(P) as a pc group, U <= model a soluble group that contains Inn(P)
S1_C3Sect := function( d, U )
    local iso, pc, nat, s;
    iso := S1_PcIso( U ); pc := Image( iso ); nat := NaturalHomomorphismByNormalSubgroup( pc, Image( iso, d.h.inn ) );
    s := rec( G := Image( nat ), to := y -> ImageElm( nat, ImageElm( iso, y ) ), from := y -> PreImagesRepresentative( iso, PreImagesRepresentative( nat, y ) ),
              sub := V -> Image( nat, Image( iso, V ) ) );
    s.pcgs := Pcgs( s.G ); s.low := List( s.pcgs, s.from );
    return s;
end;;
# the automorphism of the section induced by an element g of the model
S1_C3Act := function( s, g )
    local imgs;
    imgs := List( s.low, y -> s.to( y^g ) );
    return function( y ) local e, r, i; e := ExponentsOfPcElement( s.pcgs, y ); r := One( s.G ); for i in [ 1 .. Length( e ) ] do if e[i] <> 0 then r := r * imgs[i]^e[i]; fi; od; return r; end;
end;;
# generators of a subgroup of the permutation group N of known index, found among the pairs [ permutation, function that returns the element ]
S1_C3Collect := function( N, index, start, list )
    local St, res, x;
    St := Subgroup( N, start ); res := [];
    for x in list do
        if Size( St ) * index = Size( N ) then break; fi;
        if not x[1] in St then St := ClosureGroup( St, x[1] ); Add( res, x[2]() ); fi;
    od;
    if Size( St ) * index <> Size( N ) then Error( "S1_C3Collect: the stabiliser is not complete" ); fi;
    return res;
end;;

# The orbit of the class of <t Inn(P)> under N_H~(<x>), as classes under R/Inn(P) of elements above x (t or its inverse);  and W = N_Aut(P)(T).
# Every class is given by its canonical representative in the pc group (R<t>)/Inn(P).
S1_C3Orbit := function( d )
    local s, Rb, tb, D, N, g, gens, lifts, act, inv, reps, back, keys, sorted, c, i, j, y, pos, sch, conjm, path, W, cent;
    s := S1_C3Sect( d, ClosureGroup( d.R, d.t ) ); Rb := s.sub( d.R ); tb := s.to( d.t );
    D := S1_C3Data( s.G, Rb, tb, PCentralSeries( Rb, 3 ) ); D.s := s;
    N := Centralizer( d.Gp, d.x ); g := RepresentativeAction( d.Gp, d.x, d.x^-1 ); if g <> fail then N := ClosureGroup( N, g ); fi;
    d.Nt := N; gens := SmallGeneratingSet( N ); lifts := List( gens, g -> PreImagesRepresentative( d.psi, g ) );
    act := List( lifts, g -> S1_C3Act( s, g ) ); inv := List( gens, g -> d.x^g <> d.x );
    c := S1_C3Canon( D, tb ); cent := List( c[4], y -> y^( c[2]^-1 ) );
    reps := [ c[1] ]; keys := [ c[3] ]; sorted := [ c[3] ]; back := [ [ 0, s.from( c[2] ) ] ]; sch := []; path := [ One( N ) ];
    i := 1;
    while i <= Length( reps ) do
        for j in [ 1 .. Length( gens ) ] do
            y := act[j]( reps[i] ); if inv[j] then y := y^-1; fi;
            c := S1_C3Canon( D, y );
            if not c[3] in sorted then
                Add( reps, c[1] ); Add( keys, c[3] ); AddSet( sorted, c[3] ); Add( back, [ i, j, c[2] ] ); Add( path, path[i] * gens[j] );
            else Add( sch, [ i, j, c[2], c[3] ] ); fi;
        od;
        if Length( reps ) > 5000 then return fail; fi;
        i := i + 1;
    od;
    conjm := function( i ) if back[i][1] = 0 then return back[i][2]; fi; return conjm( back[i][1] ) * lifts[ back[i][2] ] * s.from( back[i][3] ); end;
    D.reps := reps; D.keys := keys; D.conjm := conjm; D.len := Length( reps );
    D.prefix := List( [ 1 .. Length( D.mp ) ], j -> Set( keys, k -> k{[ 1 .. j ]} ) );
    # W = N_Aut(P)(T)
    sch := List( sch, function( x ) local pos; pos := Position( keys, x[4] );
        return [ path[ x[1] ] * gens[ x[2] ] * path[ pos ]^-1, function() return conjm( x[1] ) * lifts[ x[2] ] * s.from( x[3] ) * conjm( pos )^-1; end ]; end );
    y := S1_C3Collect( N, Length( reps ), [ d.x ], sch );
    W := Group( Concatenation( GeneratorsOfGroup( d.h.inn ), [ d.t ], List( cent, s.from ), y ), One( d.h.model ) );
    SetSize( W, Size( d.h.inn ) * 3^Length( cent ) * Size( N ) / Length( reps ) );
    D.W := W;
    return D;
end;;

# u in R/Inn(P) (pc group s.G) with from[i]^u = to[i] for all i, layer by layer (coprime action: a solution exists)
S1_C3Transporter := function( D, from, to )
    local u, j, i, M, rhs, v, w, k;
    u := One( D.A ); from := ShallowCopy( from );
    for j in [ 1 .. Length( D.mp ) ] do
        M := List( D.mp[j], b -> Concatenation( List( from, y -> ExponentsOfPcElement( D.mp[j], Comm( y, b ) ) ) ) * One( GF( 3 ) ) );
        rhs := -Concatenation( List( [ 1 .. Length( from ) ], i -> ExponentsOfPcElement( D.mp[j], to[i]^-1 * from[i] ) ) ) * One( GF( 3 ) );
        v := SolutionMat( M, rhs ); if v = fail then Error( "S1_C3Transporter: no solution" ); fi;
        w := PcElementByExponents( D.mp[j], List( v, IntFFE ) );
        from := List( from, y -> y^w ); u := u * w;
    od;
    if from <> to then Error( "S1_C3Transporter" ); fi;
    return u;
end;;

# The elements n of the coset n0 C0 (C0 a subgroup of R normalised by n0, n0 in R t) that are conjugate under R to one of the elements with the
# coordinates D.keys;  one for each class under C0.  Returns a list of [ n, U, key ] with n^U = the canonical representative with the coordinates key.
S1_C3Search := function( D, C0, n0 )
    local F, nodes, new, x, j, W, y, bR, bC, r, targets, f, sol, Wv, M, Z, ext, w, v, c, i, nR, u, n1, cw, U1;
    F := GF( 3 );
    nodes := [ rec( n := n0, centC := List( Pcgs( C0 ), y -> y ), nR := n0, U := One( D.A ), centR := List( Pcgs( D.R ), y -> y ), key := [] ) ];
    for j in [ 1 .. Length( D.mp ) ] do
        # the part of the layer that comes from C0
        W := []; Wv := [];
        for y in Pcgs( Intersection( C0, D.ser[ D.level[j] ] ) ) do
            v := ShallowCopy( ExponentsOfPcElement( D.mp[j], y ) * One( F ) );
            if not IsZero( v ) and ( Length( Wv ) = 0 or RankMat( Concatenation( Wv, [ v ] ) ) > Length( Wv ) ) then Add( W, y ); Add( Wv, v ); fi;
        od;
        new := [];
        for x in nodes do
            bR := S1_C3Image( D.mp[j], x.nR, x.centR ); bC := S1_C3Image( D.mp[j], x.n, x.centC );
            r := S1_C3Reduce( bR.basis, S1_C3Coord( D, x.nR, x.key, j ), One( D.A ) );
            targets := Set( Filtered( D.prefix[j], k -> k{[ 1 .. j-1 ]} = x.key ), k -> k[j] );
            # v in < Wv > with r[1] + v = f modulo the image of R
            M := Concatenation( Wv, List( bR.basis, b -> b[1] ) );
            if Length( Wv ) > 0 then
                Z := NullspaceMat( M ); Z := List( Z, z -> z{[ 1 .. Length( Wv ) ]} );      # coordinates of < Wv > meet the image
                Z := Filtered( Z, z -> not IsZero( z ) ); if Length( Z ) > 0 then Z := BaseMat( Z ); fi;
                ext := List( bC.basis, b -> SolutionMat( Wv, b[1] ) );
                if fail in ext then Error( "S1_C3Search: the image of C0" ); fi;
                if Length( ext ) > 0 then ext := BaseSteinitzVectors( Z, BaseMat( ext ) ).factorspace; else ext := Z; fi;
            else ext := []; fi;
            for f in targets do
                if Length( M ) = 0 then sol := []; if f * One( F ) <> r[1] then continue; fi;
                else sol := SolutionMat( M, f * One( F ) - r[1] ); if sol = fail then continue; fi; sol := sol{[ 1 .. Length( Wv ) ]}; fi;
                for w in Tuples( Elements( F ), Length( ext ) ) do
                    v := sol; for i in [ 1 .. Length( ext ) ] do v := v + w[i] * ext[i]; od;
                    c := One( D.A ); for i in [ 1 .. Length( v ) ] do c := c * W[i]^IntFFE( v[i] ); od;
                    n1 := x.n * c; nR := n1^x.U;
                    u := S1_C3Reduce( bR.basis, S1_C3Coord( D, nR, x.key, j ), One( D.A ) );
                    if List( u[1], IntFFE ) <> f then Error( "S1_C3Search: layer ", j ); fi;
                    Add( new, rec( n := n1, centC := bC.ker, nR := nR^u[2], U := x.U * u[2], centR := List( bR.ker, y -> y^u[2] ), key := Concatenation( x.key, [ f ] ) ) );
                od;
            od;
        od;
        nodes := new;
        if Length( nodes ) > 20000 then return fail; fi;
    od;
    return List( nodes, x -> [ x.n, x.U, x.key ] );
end;;

# The groups K above K~ = D~<x>, D~ = O_3'(K~):  returns a list of records rec( K, R = N_W(K), NKT = N_K(T) )
# (the section of K~ is used for the Hall subgroup D_0;  the elements n are treated in the section (R<t>)/Inn(P) of <cd>)
S1_C3Soluble := function( d, cd, Kp, Dt )
    local h, sX, Rb, Db, primes, D0, N, C0, Y, n0, dX, L, dC, can, keys, Mt, gens, lifts, act, inv, d0, natR, th, r, i, j, k, seen, orb, back, c, y, pos, sch, conjm, path, NW, g, K, res, nn, dm, C1, n1;
    h := d.h; sX := S1_C3Sect( d, PreImage( d.psi, Kp ) ); Rb := sX.sub( d.R ); Db := sX.sub( PreImage( d.psi, Dt ) );
    primes := PrimeDivisors( Size( Dt ) ); if Length( primes ) = 1 then D0 := SylowSubgroup( Db, primes[1] ); else D0 := HallSubgroup( Db, primes ); fi;
    N := Normalizer( sX.G, D0 ); C0 := Intersection( N, Rb );
    Y := Intersection( N, sX.sub( PreImage( d.psi, Group( d.x ) ) ) );           # C_0 < n_0 >
    if Size( Y ) <> 3 * Size( C0 ) then Error( "S1_C3Soluble: N(D_0)" ); fi;
    n0 := First( Pcgs( Y ), y -> not y in C0 ); if ImageElm( d.psi, sX.from( n0 ) ) <> d.x then n0 := n0^2; fi;
    if ImageElm( d.psi, sX.from( n0 ) ) <> d.x then Error( "S1_C3Soluble: element above x" ); fi;
    C1 := Subgroup( cd.A, List( Pcgs( C0 ), y -> cd.s.to( sX.from( y ) ) ) ); n1 := cd.s.to( sX.from( n0 ) );
    L := S1_C3Search( cd, C1, n1 ); if L = fail then return fail; fi;
    S1_C3Say( "  |C_0| = ", Size( C0 ), ", ", Length( L ), " classes under C_0" );
    if Length( L ) = 0 then return []; fi;
    # N_H~(<x>) meet N(K~) acts on the classes of the elements n under C_0
    dC := S1_C3Data( cd.A, C1, n1, List( cd.ser, Q -> Intersection( Q, C1 ) ) );
    can := List( L, c -> S1_C3Canon( dC, c[1] ) ); keys := List( can, c -> c[3] ); if not IsDuplicateFree( keys ) then Error( "S1_C3Soluble: classes under C_0" ); fi;
    Mt := Normalizer( d.Nt, Kp ); gens := SmallGeneratingSet( Mt ); inv := List( gens, g -> d.x^g <> d.x );
    # preimages of the generators that normalise D_0
    d0 := AsList( Pcgs( D0 ) ); dm := List( d0, sX.from ); natR := NaturalHomomorphismByNormalSubgroup( Db, Rb ); dX := S1_C3Data( sX.G, Rb, sX.to( d.t ), PCentralSeries( Rb, 3 ) );
    lifts := [];
    for g in gens do
        g := PreImagesRepresentative( d.psi, g );
        y := List( dm, z -> sX.to( z^g ) ); th := GroupHomomorphismByImagesNC( Image( natR ), Subgroup( Db, y ), List( y, z -> ImageElm( natR, z ) ), y );
        r := S1_C3Transporter( dX, List( d0, z -> ImageElm( th, ImageElm( natR, z ) ) ), d0 );
        if not ForAll( y, z -> z^r in D0 ) then Error( "S1_C3Soluble: Hall subgroup" ); fi;
        Add( lifts, g * sX.from( r ) );
    od;
    act := List( lifts, g -> S1_C3Act( cd.s, g ) );
    seen := BlistList( [ 1 .. Length( L ) ], [] ); res := [];
    for i in [ 1 .. Length( L ) ] do if not seen[i] then
        orb := [ i ]; back := []; back[i] := 0; path := []; path[i] := One( Mt ); sch := []; seen[i] := true;
        for k in orb do for j in [ 1 .. Length( gens ) ] do
            y := act[j]( L[k][1] ); if inv[j] then y := y^-1; fi;
            c := S1_C3Canon( dC, y ); pos := Position( keys, c[3] ); if pos = fail then Error( "S1_C3Soluble: orbit" ); fi;
            c := c[2] * can[pos][2]^-1;                                # L[k][1]^( lifts[j] c ) = L[pos][1] or its inverse
            if not seen[pos] then seen[pos] := true; Add( orb, pos ); back[pos] := [ k, j, c ]; path[pos] := path[k] * gens[j]; else Add( sch, [ k, j, c, pos ] ); fi;
        od; od;
        conjm := function( k ) if back[k] = 0 then return One( h.model ); fi; return conjm( back[k][1] ) * lifts[ back[k][2] ] * cd.s.from( back[k][3] ); end;
        sch := List( sch, x -> [ path[ x[1] ] * gens[ x[2] ] * path[ x[4] ]^-1, function() return conjm( x[1] ) * lifts[ x[2] ] * cd.s.from( x[3] ) * conjm( x[4] )^-1; end ] );
        y := S1_C3Collect( Mt, Length( orb ), [ d.x ], sch );
        # n^U = canonical = t^conjm(k) or its inverse
        nn := cd.s.from( L[i][1] );
        g := cd.s.from( L[i][2] ) * cd.conjm( Position( cd.keys, L[i][3] ) )^-1;
        K := Group( Concatenation( GeneratorsOfGroup( h.inn ), List( Concatenation( [ nn ], dm ), z -> z^g ) ) );
        if Size( K ) <> Size( h.inn ) * Size( Kp ) or not d.t in K then Error( "S1_C3Soluble: wrong group K" ); fi;
        c := List( can[i][4], z -> z^( can[i][2]^-1 ) );                           # C_{C_0}( n )
        NW := Group( Concatenation( GeneratorsOfGroup( h.inn ), [ d.t ], List( Concatenation( List( c, cd.s.from ), y ), z -> z^g ) ) );
        SetSize( NW, Size( h.inn ) * 3^Length( c ) * Size( Mt ) / Length( orb ) );
        # N_K(T):  the elements of D_0 that normalise <n>
        y := Normalizer( Subgroup( sX.G, Concatenation( [ sX.to( nn ) ], d0 ) ), Subgroup( sX.G, [ sX.to( nn ) ] ) );
        y := Group( Concatenation( GeneratorsOfGroup( h.inn ), [ d.t ], List( GeneratorsOfGroup( y ), z -> sX.from( z )^g ) ) );
        Add( res, rec( K := K, R := NW, NKT := y ) );
    fi; od;
    return res;
end;;

S1_Closures3 := function( S, P )
    local t0, d, h, T, Kbars, cd, res, orders, Ds, D, Kp, x, c, comps, tup, g, K, cnt, L;
    t0 := Runtime();
    if IsElementaryAbelian( P ) or Index( Normalizer( S, P ), P ) <> 3 then return fail; fi;
    d := S1_C3Setup( S, P ); h := d.h; S1_C3Say( "setup: factors ", d.dims, ", |H~| = ", Size( d.Gp ), ", |R| = ", Size( d.R ), ", ", Runtime() - t0, " ms" );
    T := ClosureGroup( h.inn, d.t );
    if IsOne( d.x ) then return rec( kind := "closures", closures := [ T ], extra := [] ); fi;
    Kbars := S1_C3Kbars( d ); if Kbars = fail then return fail; fi;
    S1_C3Say( "closures of x: ", List( Kbars, Size ), " (", d.how, "), ", Runtime() - t0, " ms" );
    cd := S1_C3Orbit( d ); if cd = fail then Add( S1_C3Log, [ "orbit too long", Size( P ), d.dims ] ); return fail; fi;
    h.closureNT := rec( T := T, W := cd.W );
    S1_C3Say( "|N(<x>)| = ", Size( d.Nt ), ", classes of <t> under R/Inn(P): ", cd.len, ", layers of ranks ", List( cd.mp, Length ), ", |W/Inn(P)| = ", Size( cd.W ) / Size( h.inn ), ", ", Runtime() - t0, " ms" );
    # one K~ for each class under N(<x>)
    L := []; for Kp in Kbars do if not ForAny( L, U -> Size( U ) = Size( Kp ) and IsConjugate( d.Nt, U, Kp ) ) then Add( L, Kp ); fi; od; Kbars := L;
    res := []; orders := [];
    for Kp in Kbars do
        if not d.x in Kp then Error( "S1_Closures3: x" ); fi;
        cnt := Length( res );
        Ds := Filtered( NormalSubgroups( Kp ), N -> Size( N ) mod 3 <> 0 ); D := Ds[ PositionMaximum( List( Ds, Size ) ) ];
        if 3 * Size( D ) = Size( Kp ) then
            L := S1_C3Soluble( d, cd, Kp, D ); if L = fail then return fail; fi;
            for x in L do SetFSClosureData( x.K, rec( R := x.R, Qs := rec(), NKT := x.NKT ) ); Add( res, x.K ); od;
        else
            comps := S1_C3Complements( d, Kp ); if comps = fail then Add( S1_C3Log, [ "complements", Size( P ), d.dims, Size( Kp ) ] ); return fail; fi;
            S1_C3Say( "  ", Length( comps ), " complements" );
            for tup in comps do
                c := S1_C3Canon( cd, cd.s.to( tup[1] ) ); if c = fail then continue; fi;
                g := cd.s.from( c[2] ) * cd.conjm( Position( cd.keys, c[3] ) )^-1;
                K := Group( Concatenation( GeneratorsOfGroup( h.inn ), List( tup, y -> y^g ) ) );
                if Size( K ) <> Size( h.inn ) * Size( Kp ) or not d.t in K then Error( "S1_Closures3: wrong group K" ); fi;
                Add( res, K );
            od;
        fi;
        Add( orders, [ Size( Kp ), Length( res ) - cnt ] );
        S1_C3Say( "K~ of order ", Size( Kp ), ": ", Length( res ) - cnt, " groups K, ", Runtime() - t0, " ms" );
    od;
    Info( InfoFusionSystems, 1, "S1_Closures3: |P| = ", Size( P ), ", factors ", d.dims, " (", d.how, "), |O_3(Aut(P))| = 3^", LogInt( Size( d.R ), 3 ), ": [ |K~|, number of K ] = ", orders, " (", Runtime() - t0, " ms)" );
    Add( S1_C3Log, [ "done", Size( P ), d.dims, orders, Runtime() - t0 ] );
    return rec( kind := "closures", closures := Concatenation( [ T ], res ), extra := [] );
end;;

#############################################################################
##
##  The hook for the enumeration.  ProtoEssentialAutomizerCandidates of the package computes Out(P) before it asks for candidates from outside;
##  here this is avoided when the answer is a list of closures.  (FS39_PECOriginal is the package function in the wrapper of
##  ../../order39/scripts/stage2.g, which records the calls for the U-test.)
##
S1_ClosuresFor := function( S, P ) if Index( Normalizer( S, P ), P ) = 3 then return S1_Closures3( S, P ); fi; return fail; end;;    # extended in closures9.g
if not IsBound( S1_PECPackage ) then S1_PECPackage := FS39_PECOriginal; fi;
FS39_PECOriginal := function( arg )
    local S, P, h, T, user, res, H;
    S := arg[1]; P := arg[2]; user := fail;
    if Length( arg ) > 2 and IsBound( arg[3].candidates ) and PrimePGroup( S ) = 3 then
        if IsElementaryAbelian( P ) then user := arg[3].candidates( S, P );
        else user := S1_ClosuresFor( S, P ); fi;
    fi;
    if user <> fail and IsRecord( user ) and IsBound( user.kind ) and user.kind = "closures" then
        h := FS_AutHandle( P ); T := ClosureGroup( h.inn, FS_AutSubgroup( h, FS_AutomizerGenerators( S, P ) ) );
        res := rec( kind := "closures", closures := [], extra := [] );
        for H in user.closures do
            if IsGroup( H ) and IsSubset( h.model, H ) then if not IsSubset( H, h.inn ) then H := ClosureGroup( h.inn, H ); fi;
            else if IsGroup( H ) then H := GeneratorsOfGroup( H ); fi; H := ClosureGroup( h.inn, FS_AutSubgroup( h, H ) ); fi;
            if FS_PPart( Size( H ), 3 ) = Size( T ) and IsSubset( H, T ) then Add( res.closures, H ); fi;
        od;
        return res;
    fi;
    return CallFuncList( S1_PECPackage, arg );
end;;
