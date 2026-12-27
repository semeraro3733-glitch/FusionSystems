#############################################################################
##
##  aut_heisenberg27.g   The automorphism group of S = UT_3(27), the group of
##                       unitriangular 3x3 matrices over GF(27) (the Sylow
##                       3-subgroup of PSL_3(27); group 3 of
##                       data/groups/known.txt), from its structure.
##
##  This is ../order76/scripts/aut_heisenberg.g (UT_3(p^2)) for the field
##  GF(p^3), p = 3.  The package autpgrp cannot compute Aut(S) (the orbit of
##  the allowable subgroup under GL_6(3) is too long).
##
##  S has class 2 and exponent 3, Z = Z(S) = S' = Phi(S) has order 3^3 and
##  V = S/Z order 3^6.  The commutator map w: V x V -> Z is a 3-dimensional
##  space of alternating forms on V = GF(3)^6.  An automorphism of S induces
##  a pair (g, h) in GL(V) x GL(Z) with w(vg, v'g) = w(v, v')h; the
##  automorphisms inducing the identity on V are the 3^18 central
##  automorphisms x -> x.theta(xZ), theta in Hom(V, Z), and conversely every
##  pair (g, h) compatible with w lifts to an automorphism (a group of class
##  2 and exponent p, p odd, is defined by its commutator map).  The forms
##  are f_c = tr(c B), c in K = GF(27), for the alternating K-form B on
##  V = K^2; the operators f^-1 f' (f, f' forms, f <> 0) are the
##  multiplications by the elements of K, so a g compatible with w
##  normalizes K^* in GL(V): it is K-semilinear, and all K-semilinear maps
##  are compatible (GL_2(K) multiplies B by the determinant).  Hence the
##  pairs form the group GammaL_2(27) and |Aut(S)| = 3^18 |GammaL_2(27)| =
##  3^18 * 3 * |GL_2(27)|.
##
##  FS39_IsUT327( S ) recognises the group (the pencil of forms is checked
##  to be of this kind), FS39_SetAutHandleHeisenberg( S ) builds the
##  automorphisms, checks the order of the group they generate and stores
##  the handle of the package (FS_AutHandle) in S.
##

# the forms of the commutator map: [ vs, zs, Om ] with Om[k][i][j] = the
# coefficient of z_k in [ v_i, v_j ]
FS39_HeisenbergForms := function( S )
    local F, Z, vs, zs, Om, i, j, k, e;
    F := GF( 3 );
    Z := Center( S );
    vs := AsList( ModuloPcgs( S, Z ) );
    zs := AsList( Pcgs( Z ) );
    Om := List( zs, k -> NullMat( Length( vs ), Length( vs ), F ) );
    for i in [ 1 .. Length( vs ) ] do for j in [ 1 .. Length( vs ) ] do
        e := ExponentsOfPcElement( Pcgs( Z ), Comm( vs[i], vs[j] ) );
        for k in [ 1 .. Length( zs ) ] do Om[k][i][j] := e[k] * One( F ); od;
    od; od;
    return [ vs, zs, Om ];
end;

FS39_IsUT327 := function( S )
    local Z, r, Om, J, J2, mp, span;
    if Size( S ) <> 3^9 or Exponent( S ) <> 3 then return false; fi;
    Z := Center( S );
    if Size( Z ) <> 27 or Z <> DerivedSubgroup( S ) then return false; fi;
    r := FS39_HeisenbergForms( S ); Om := r[3];
    if RankMat( Om[1] ) < 6 then return false; fi;
    J := Om[1]^-1 * Om[2]; J2 := Om[1]^-1 * Om[3];
    mp := MinimalPolynomial( GF( 3 ), J );
    if Degree( mp ) <> 3 or not IsIrreducible( mp ) then return false; fi;
    # the pencil is that of a field: f_1^-1 f_3 lies in GF(3)[J]
    span := List( [ J^0, J, J^2 ], Concatenation );
    return SolutionMat( span, Concatenation( J2 ) ) <> fail;
end;

FS39_SetAutHandleHeisenberg := function( S )
    local F, r, vs, zs, Om, J, flat, hmat, gl, variant, C, M1, M2, g, cands, lift, auts, cen, i, k, imgs, a, A, nice, P, expected, h, t0;
    t0 := Runtime();
    if HasFSAutHandle( S ) then return FSAutHandle( S ); fi;
    if not FS39_IsUT327( S ) then return fail; fi;
    F := GF( 3 );
    r := FS39_HeisenbergForms( S ); vs := r[1]; zs := r[2]; Om := r[3];
    J := Om[1]^-1 * Om[2];
    flat := m -> Concatenation( m );
    # the coefficients of m Om_k m^T in the pencil, for k = 1, 2, 3; fail if m does not preserve the pencil
    hmat := function( m )
        local res, k, s;
        res := [];
        for k in [ 1 .. 3 ] do
            s := SolutionMat( List( Om, flat ), flat( m * Om[k] * TransposedMat( m ) ) );
            if s = fail then return fail; fi;
            Add( res, s );
        od;
        return res;
    end;
    # C_{GL(V)}(K) and an element inducing the Frobenius of K, for K = GF(3)[J]
    # or its transpose (whichever is compatible with the pencil)
    gl := fail;
    for variant in [ J, TransposedMat( J ) ] do
        C := Centralizer( GL( 6, 3 ), variant );
        M1 := GModuleByMats( [ variant ], F ); M2 := GModuleByMats( [ variant^3 ], F );
        g := MTX.IsomorphismModules( M1, M2 );
        cands := Concatenation( GeneratorsOfGroup( C ), [ g ] );
        if ForAll( cands, m -> hmat( m ) <> fail ) then gl := cands; break; fi;
    od;
    if gl = fail then Error( "the semilinear group does not preserve the pencil" ); fi;
    if Size( Group( gl ) ) <> 3 * Size( GL( 2, 27 ) ) then Error( "wrong order of the semilinear group" ); fi;
    # the automorphism of S given by m on V and h on Z (rows: images of v_i, z_k)
    lift := function( m, hm )
        local gens, imgs, a;
        gens := Concatenation( vs, zs );
        imgs := Concatenation( List( [ 1 .. 6 ], i -> Product( List( [ 1 .. 6 ], j -> vs[j]^IntFFE( m[i][j] ) ) ) ),
                               List( [ 1 .. 3 ], k -> Product( List( [ 1 .. 3 ], l -> zs[l]^IntFFE( hm[k][l] ) ) ) ) );
        a := GroupHomomorphismByImages( S, S, gens, imgs );
        if a = fail then Error( "a compatible pair does not define an automorphism" ); fi;
        SetIsBijective( a, true );
        return a;
    end;
    # (hmat( m )[k] holds the coefficients of m Om_k m^T in the pencil; the
    # image of z_k is given by the transposed matrix, as in ../order76)
    auts := List( gl, m -> lift( m, TransposedMat( hmat( m ) ) ) );
    # the central automorphisms v_i -> v_i z_k
    cen := [];
    for i in [ 1 .. 6 ] do for k in [ 1 .. 3 ] do
        imgs := Concatenation( List( [ 1 .. 6 ], function( j ) if j = i then return vs[j] * zs[k]; fi; return vs[j]; end ), zs );
        a := GroupHomomorphismByImages( S, S, Concatenation( vs, zs ), imgs );
        if a = fail then Error( "a central automorphism is not an automorphism" ); fi;
        SetIsBijective( a, true );
        Add( cen, a );
    od; od;
    A := Group( Concatenation( auts, cen ) );
    SetIsGroupOfAutomorphisms( A, true );
    AssignNiceMonomorphismAutomorphismGroup( A, S );
    nice := NiceMonomorphism( A );
    P := Image( nice, A );
    expected := 3^18 * 3 * Size( GL( 2, 27 ) );
    if Size( P ) <> expected then Error( "the automorphisms generate a group of order ", Size( P ), " instead of ", expected ); fi;
    h := rec( X := S, p := 3, ispc := false, group := A, nice := nice, model := P,
              autrec := rec( glAutos := auts, agAutos := cen, glOrder := 3 * Size( GL( 2, 27 ) ), size := expected ) );
    h.to := a -> ImagesRepresentative( nice, a );
    h.from := x -> PreImagesRepresentative( nice, x );
    h.inn := SubgroupNC( h.model, List( GeneratorsOfGroup( S ), g -> h.to( ConjugatorAutomorphismNC( S, g ) ) ) );
    SetFSAutHandle( S, h );
    Info( InfoFusionSystems, 1, "FS39_SetAutHandleHeisenberg: |Aut(S)| = ", expected, ", permutation model of degree ", NrMovedPoints( P ), " (", Runtime() - t0, " ms)" );
    return h;
end;
