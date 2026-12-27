#############################################################################
##
##  known_groups.g   Finite groups with a non-abelian Sylow 7-subgroup of
##                   order 7^6, their Sylow subgroups as pc groups and their
##                   library numbers, and reference fusion systems.
##
##    PSL_4(7), PSU_4(7), PSL_3(49), PSU_3(49), G_2(7) (and the Monster,
##    whose Sylow 7-subgroup is isomorphic to that of G_2(7)), PSL_7(q) for
##    7 || q - 1 and PSU_7(q) for 7 || q + 1 (q = 8 and q = 13), and
##    L x M for L, M with Sylow 7-subgroup 7^{1+2}_+.
##
LoadPackage( "FusionSystems", false );
if not IsBound( FS76_ORDER ) then Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order76/scripts/common.g" ) ); fi;

# invariants of a group of order p^n: [ |Z|, class, rank, exponent, |S'|,
# |Phi| ] (level 1), the central series and the numbers of conjugacy classes
# by element order and class size (level 2), and the multiset of the
# maximal subgroups by the same invariants (level 3; the identification
# IdGroup of the library is not available for the orders p^5 and p^6)
FS76_GroupInvariants1 := function( S )
    return [ Size( Center( S ) ), NilpotencyClassOfGroup( S ), RankPGroup( S ), Exponent( S ), Size( DerivedSubgroup( S ) ),
             Size( FrattiniSubgroup( S ) ) ];
end;
FS76_GroupInvariants2 := function( S )
    return [ AbelianInvariants( S ), List( UpperCentralSeriesOfGroup( S ), Size ), List( LowerCentralSeriesOfGroup( S ), Size ),
             Collected( List( ConjugacyClasses( S ), c -> [ Order( Representative( c ) ), Size( c ) ] ) ) ];
end;
FS76_GroupInvariants3 := function( S )
    return Collected( List( MaximalSubgroups( S ), M -> [ FS76_GroupInvariants1( M ), FS76_GroupInvariants2( M ) ] ) );
end;

# The library numbers of the groups of order |S| among ids (default: all)
# with the invariants of S.  If several remain, an isomorphism test would be
# needed (IsomorphismGroups is not practical for all groups of order 7^6),
# and the list is returned.
FS76_LibraryNumbers := function( S, ids... )
    local inv1, inv2, inv3, l, res, id, T;
    inv1 := FS76_GroupInvariants1( S );
    if Length( ids ) > 0 then l := ids[1]; else l := [ 1 .. NrSmallGroups( Size( S ) ) ]; fi;
    res := [];
    for id in l do
        T := SmallGroup( Size( S ), id );
        if FS76_GroupInvariants1( T ) = inv1 then Add( res, id ); fi;
    od;
    if Length( res ) <= 1 then return res; fi;
    inv2 := FS76_GroupInvariants2( S );
    res := Filtered( res, id -> FS76_GroupInvariants2( SmallGroup( Size( S ), id ) ) = inv2 );
    if Length( res ) <= 1 then return res; fi;
    inv3 := FS76_GroupInvariants3( S );
    res := Filtered( res, id -> FS76_GroupInvariants3( SmallGroup( Size( S ), id ) ) = inv3 );
    return res;
end;

#############################################################################
##
##  G_2(q), q = p >= 5 prime: the root elements x_r(1) in the 7-dimensional
##  module, from the Lie algebra over the rationals (the exponentials of the
##  root vectors have denominators 1, 2 only).  Returns a record with
##    pos, neg   the matrices x_r(1) for the positive and negative roots (in
##               the order of the root system; the first two are simple),
##    torus      generators of the torus N_G(U) meet N_G(U^-), as matrices.
##
FS76_G2Data := function( p )
    local L, R, V, B, mat, expo, pos, neg, F, k, h, torus, g, w, i, n, a;
    F := GF( p );
    L := SimpleLieAlgebra( "G", 2, Rationals );
    R := RootSystem( L );
    V := HighestWeightModule( L, [ 1, 0 ] );
    if Dimension( V ) <> 7 then V := HighestWeightModule( L, [ 0, 1 ] ); fi;
    B := Basis( V );
    mat := x -> List( B, b -> Coefficients( B, x ^ b ) );
    expo := function( m )
        local res, term, k;
        res := m^0; term := m^0; k := 1;
        while not IsZero( term ) do
            term := term * m / k;
            res := res + term;
            k := k + 1;
        od;
        return ImmutableMatrix( F, res * One( F ) );
    end;
    pos := List( PositiveRootVectors( R ), x -> expo( mat( x ) ) );
    neg := List( NegativeRootVectors( R ), x -> expo( mat( x ) ) );
    # the torus: h_r(lambda) = n_r(lambda) n_r(1)^-1 with n_r(l) = x_r(l) x_-r(-1/l) x_r(l)
    w := PrimitiveRootMod( p );
    torus := [];
    for i in [ 1, 2 ] do
        n := function( l )
            local xl, yl;
            xl := expo( l * mat( PositiveRootVectors( R )[i] ) );
            yl := expo( ( -1 / l ) * mat( NegativeRootVectors( R )[i] ) );
            return xl * yl * xl;
        end;
        # over GF(p): lambda = w as a rational representative, reduced modulo p afterwards
        a := n( w ) * n( 1 )^-1;
        Add( torus, a );
    od;
    return rec( pos := pos, neg := neg, torus := torus, F := F, p := p );
end;

#############################################################################
##
##  The fusion system of a group G on its Sylow p-subgroup S, given by
##  generators of N_G(S) and of the normalizers ("parabolics") of the
##  essential subgroups: gens.borel a list of elements normalizing S,
##  gens.parabolics a list of lists of elements; the essential subgroup of a
##  parabolic P = < S, list > is O_p(P).  (For the groups of Lie type the
##  subgroups N_G(S) and P are known, and computing normalizers in G itself
##  is avoided.)  Returns the fusion system on Image( IsomorphismPcGroup( S ) ).
##
FS76_FusionSystemFromParabolics := function( S, gens, p )
    local iso, Spc, pcS, conj, autS, ess, auts, P, Q, Qpc, pcQ, l;
    iso := IsomorphismPcGroup( S );
    Spc := Image( iso );
    pcS := FS_PcgsOf( Spc );
    autS := List( gens.borel, g -> GroupHomomorphismByImagesNC( Spc, Spc, pcS,
                  List( pcS, x -> ImagesRepresentative( iso, PreImagesRepresentative( iso, x )^g ) ) ) );
    ess := []; auts := [];
    for l in gens.parabolics do
        P := Group( Concatenation( GeneratorsOfGroup( S ), gens.borel, l ) );
        Q := PCore( P, p );
        if not IsSubset( S, Q ) then Error( "O_p(P) is not contained in S" ); fi;
        Qpc := Image( iso, Q );
        pcQ := FS_PcgsOf( Qpc );
        Add( ess, Qpc );
        Add( auts, List( GeneratorsOfGroup( P ), g -> GroupHomomorphismByImagesNC( Qpc, Qpc, pcQ,
                         List( pcQ, x -> ImagesRepresentative( iso, PreImagesRepresentative( iso, x )^g ) ) ) ) );
    od;
    return FusionSystem( Spc, autS, ess, auts );
end;

#############################################################################
##
##  The Sylow 7-subgroups (pc groups) of the known groups
##
# the semidirect product GF(p)^n : T for a p-group T of matrices (generators
# Tmats), as a pc group: the matrices [[A,0],[v,1]]
FS76_AffinePGroup := function( Tmats )
    local F, n, gens, m, a, i;
    F := FS76_F; n := Length( Tmats[1] );
    gens := [];
    for a in Tmats do
        m := IdentityMat( n + 1, F );
        m{[ 1 .. n ]}{[ 1 .. n ]} := a;
        Add( gens, ImmutableMatrix( F, m ) );
    od;
    for i in [ 1 .. n ] do
        m := IdentityMat( n + 1, F );
        m[ n + 1 ][i] := One( F );
        Add( gens, ImmutableMatrix( F, m ) );
    od;
    return Image( IsomorphismPcGroup( Group( gens ) ) );
end;

FS76_KnownSylows := function()
    local res, p, G, S, W, B, H, z, N, d, U, X, Y, r, mat;
    p := FS76_P;
    mat := m -> ImmutableMatrix( FS76_F, m * One( FS76_F ) );
    res := [];
    # 7^{1+2}_+ x 7^{1+2}_+
    X := ExtraspecialGroup( p^3, p );
    Add( res, rec( name := "7^{1+2}_+ x 7^{1+2}_+", group := Image( IsomorphismPcGroup( DirectProduct( X, X ) ) ),
                   desc := "Sylow 7-subgroup of L x M for L, M in { L3(7), He, O'N, Fi24', ... } (and of the products of the Ruiz-Viruel systems)" ) );
    # PSL_4(7): the unitriangular group
    S := SylowSubgroup( SL( 4, p ), p );
    Add( res, rec( name := "Syl_7(PSL4(7))", group := Image( IsomorphismPcGroup( S ) ), desc := "unitriangular 4x4 matrices over GF(7)" ) );
    # PSU_4(7) = POmega_6^-(7): the stabilizer of a singular point of the
    # 6-dimensional orthogonal space is 7^4 : ( Omega_4^-(7) x 6 ), so the
    # Sylow 7-subgroup is GF(7)^4 : T with T a Sylow 7-subgroup of
    # Omega_4^-(7) (the second row of the table of GL_4(7) for T = 7^2)
    Read( FS76_TablePath( "gl4_7x7_table.g" ) );
    r := First( GLTABLE_7x7_4, r -> PositionSublist( r.residuum, "Omega" ) <> fail );
    Add( res, rec( name := "Syl_7(PSU4(7))", group := FS76_AffinePGroup( List( r.Tmats, mat ) ),
                   desc := "7^4 : 7^2, Sylow 7-subgroup of PSU4(7) = POmega6^-(7) (7^4 the natural module of Omega4^-(7) = L2(49))" ) );
    # PSL_3(49) and PSU_3(49): the unitriangular 3x3 matrices over GF(49)
    Add( res, rec( name := "Syl_7(PSL3(49))", group := FS_SylowSubgroupSU3( p, 2 ),
                   desc := "unitriangular 3x3 matrices over GF(49): Sylow 7-subgroup of PSL3(49) and of PSU3(49)" ) );
    # the same group as 7^4 : 7^2 with the Sylow subgroup of SL2(49) (first row of the table), as a check
    r := First( GLTABLE_7x7_4, r -> PositionSublist( r.residuum, "SL(2,49)" ) <> fail );
    Add( res, rec( name := "7^4 : Syl_7(SL2(49))", group := FS76_AffinePGroup( List( r.Tmats, mat ) ),
                   desc := "GF(49)^2 : Sylow 7-subgroup of SL2(49) (a maximal parabolic subgroup of PSL3(49))" ) );
    # G_2(7) (and the Monster)
    d := FS76_G2Data( p );
    U := Group( d.pos );
    if Size( U ) <> p^6 then Error( "G2: the positive root elements generate a group of order ", Size( U ) ); fi;
    Add( res, rec( name := "Syl_7(G2(7))", group := Image( IsomorphismPcGroup( U ) ), desc := "Sylow 7-subgroup of G2(7) and of the Monster" ) );
    # PSL_7(q), 7 || q - 1: ( { (a_1,...,a_7) in C_7^7 : prod a_i = 1 } : C_7 ) / diagonal
    W := WreathProduct( CyclicGroup( IsPermGroup, p ), CyclicGroup( IsPermGroup, p ) );
    B := List( [ 1 .. p ], i -> GeneratorsOfGroup( Image( Embedding( W, i ) ) )[1] );
    H := Subgroup( W, Concatenation( List( [ 1 .. p - 1 ], i -> B[i] * B[i+1]^-1 ), GeneratorsOfGroup( Image( Embedding( W, p + 1 ) ) ) ) );
    z := Product( B );
    if Size( H ) <> p^p or not z in H then Error( "PSL7: wrong subgroup" ); fi;
    S := H / Subgroup( H, [ z ] );
    Add( res, rec( name := "Syl_7(PSL7(q)), 7 || q-1", group := Image( IsomorphismPcGroup( S ) ),
                   desc := "((C7 wr C7) meet SL)/Z: Sylow 7-subgroup of PSL7(q) for 7 || q-1 and of PSU7(q) for 7 || q+1" ) );
    return res;
end;
