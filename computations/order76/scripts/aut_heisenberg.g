#############################################################################
##
##  aut_heisenberg.g   The automorphism group of S = UT_3(p^2), the group of
##                     unitriangular 3x3 matrices over GF(p^2) (the Sylow
##                     p-subgroup of PSL_3(p^2) and of PSU_3(p^2);
##                     SmallGroup(7^6,302) for p = 7), from its structure.
##
##  For this group the stabilizer computation of the package autpgrp (the
##  orbit of the allowable subgroup under GL_4(p), of length about 2.5
##  million for p = 7) exceeds 5 GB with either initialisation.  The
##  automorphism group is known:
##
##  S has class 2 and exponent p, Z = Z(S) = S' = Phi(S) has order p^2 and
##  V = S/Z order p^4.  The commutator map w: V x V -> Z is a 2-dimensional
##  space (a pencil) of alternating forms on V = GF(p)^4.  An automorphism of
##  S induces a pair (g, h) in GL(V) x GL(Z) with w(vg, v'g) = w(v, v')h; the
##  automorphisms inducing the identity on V are the p^8 central
##  automorphisms x -> x.theta(xZ), theta in Hom(V, Z) (they fix the
##  commutators, hence Z), and conversely every pair (g, h) compatible with
##  w lifts to an automorphism (a group of class 2 and exponent p, p odd, is
##  defined by its commutator map).  For forms f, f' of the pencil with f
##  non-degenerate the operators f^-1 f' generate a field K = GF(p^2) in
##  End(V) (FS_IsHeisenbergOverSquareField), V is a 2-dimensional K-space and
##  the pencil consists of the forms tr(c B) for the alternating K-form B; so
##  the g compatible with w are (the transposes of) the K-semilinear maps:
##  the group GammaL_2(p^2) = N_{GL(V)}(K^*) = < C_{GL(V)}(K), an element
##  inducing the Frobenius on K >.  Hence |Aut(S)| = p^8 |GammaL_2(p^2)|.
##
##  FS76_SetAutHandleHeisenberg( S ) builds these automorphisms, checks the
##  order of the group they generate, and stores the handle of the package
##  (FS_AutHandle) in S.
##
LoadPackage( "FusionSystems", false );
if not IsBound( FS76_ORDER ) then Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order76/scripts/common.g" ) ); fi;

FS76_SetAutHandleHeisenberg := function( S )
    local p, F, Z, vs, zs, n, Om, i, j, k, e, J, mp, c, C, g, M1, M2, gl, lift, auts, cen, A, nice, P, h, flat, sol, m, imgs, hmat, expected,
          ok, variant, cands, x, a, t0;
    t0 := Runtime();
    p := PrimePGroup( S ); F := GF( p );
    if not FS_IsHeisenbergOverSquareField( S ) then return fail; fi;
    if HasFSAutHandle( S ) then return FSAutHandle( S ); fi;
    Z := Center( S );
    vs := AsList( ModuloPcgs( S, Z ) );      # a basis of V = S/Z
    zs := AsList( Pcgs( Z ) );               # a basis of Z
    if Length( vs ) <> 4 or Length( zs ) <> 2 then Error( "unexpected pcgs" ); fi;
    # the forms: Om[k][i][j] = coefficient of z_k in [v_i, v_j]
    Om := List( [ 1, 2 ], k -> NullMat( 4, 4, F ) );
    for i in [ 1 .. 4 ] do for j in [ 1 .. 4 ] do
        e := ExponentsOfPcElement( Pcgs( Z ), Comm( vs[i], vs[j] ) );
        for k in [ 1, 2 ] do Om[k][i][j] := e[k] * One( F ); od;
    od; od;
    J := Om[1]^-1 * Om[2];
    mp := MinimalPolynomial( F, J );
    if Degree( mp ) <> 2 or not IsIrreducible( mp ) then Error( "the pencil is not anisotropic" ); fi;
    # the matrices m with m Om_k m^T in the pencil for k = 1, 2, and the induced matrix on Z
    flat := m -> Concatenation( m );
    hmat := function( m )
        local res, k, s;
        res := [];
        for k in [ 1, 2 ] do
            s := SolutionMat( [ flat( Om[1] ), flat( Om[2] ) ], flat( m * Om[k] * TransposedMat( m ) ) );
            if s = fail then return fail; fi;
            Add( res, s );
        od;
        return res;
    end;
    # C_{GL(V)}(K) and an element inducing the Frobenius of K, for K = GF(p)[J]
    # or its transpose (whichever is compatible with the pencil)
    gl := fail;
    for variant in [ J, TransposedMat( J ) ] do
        C := Centralizer( GL( 4, p ), variant );
        M1 := GModuleByMats( [ variant ], F ); M2 := GModuleByMats( [ variant^p ], F );
        g := MTX.IsomorphismModules( M1, M2 );
        cands := Concatenation( GeneratorsOfGroup( C ), [ g ] );
        if ForAll( cands, m -> hmat( m ) <> fail ) then gl := cands; break; fi;
    od;
    if gl = fail then Error( "the semilinear group does not preserve the pencil" ); fi;
    if Size( Group( gl ) ) <> 2 * Size( GL( 2, p^2 ) ) then Error( "wrong order of the semilinear group" ); fi;
    # the automorphism of S given by m on V and h on Z (rows: images of v_i, z_k)
    lift := function( m, h )
        local gens, imgs, a;
        gens := Concatenation( vs, zs );
        imgs := Concatenation( List( [ 1 .. 4 ], i -> Product( List( [ 1 .. 4 ], j -> vs[j]^IntFFE( m[i][j] ) ) ) ),
                               List( [ 1, 2 ], k -> Product( List( [ 1, 2 ], l -> zs[l]^IntFFE( h[k][l] ) ) ) ) );
        a := GroupHomomorphismByImages( S, S, gens, imgs );
        if a = fail then Error( "a compatible pair does not define an automorphism" ); fi;
        SetIsBijective( a, true );
        return a;
    end;
    # (hmat( m )[k] holds the coefficients of m Om_k m^T in the pencil; the
    # image of z_k is given by the transposed matrix: the coefficient of z_l
    # in [ v_i m, v_j m ] is ( m Om_l m^T )[i][j], and in the image of
    # [ v_i, v_j ] it is sum_k Om_k[i][j] h[k][l])
    auts := List( gl, m -> lift( m, TransposedMat( hmat( m ) ) ) );
    # the central automorphisms v_i -> v_i z_k
    cen := [];
    for i in [ 1 .. 4 ] do for k in [ 1, 2 ] do
        imgs := Concatenation( List( [ 1 .. 4 ], function( j ) if j = i then return vs[j] * zs[k]; fi; return vs[j]; end ), zs );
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
    expected := p^8 * 2 * Size( GL( 2, p^2 ) );
    if Size( P ) <> expected then Error( "the automorphisms generate a group of order ", Size( P ), " instead of ", expected ); fi;
    h := rec( X := S, p := p, ispc := false, group := A, nice := nice, model := P,
              autrec := rec( glAutos := auts, agAutos := cen, glOrder := 2 * Size( GL( 2, p^2 ) ), size := expected ) );
    h.to := a -> ImagesRepresentative( nice, a );
    h.from := x -> PreImagesRepresentative( nice, x );
    h.inn := SubgroupNC( h.model, List( GeneratorsOfGroup( S ), g -> h.to( ConjugatorAutomorphismNC( S, g ) ) ) );
    SetFSAutHandle( S, h );
    Info( InfoFusionSystems, 1, "FS76_SetAutHandleHeisenberg: |Aut(S)| = ", expected, ", permutation model of degree ", NrMovedPoints( P ), " (", Runtime() - t0, " ms)" );
    return h;
end;
