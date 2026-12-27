#############################################################################
##
##  extraspecial.g   The automorphism group of an extraspecial group
##                   E = 3^{1+2n}_+ (exponent 3) written down directly.
##
##  Stage 1a (FS38_Cheap of ../order38/scripts/reduce.g) computes
##  AutomorphismGroupPGroup( E ) for the candidates E which pass the cheaper
##  tests.  For E = 3^{1+6}_+, which occurs as a candidate with
##  |N_S(E) : E| = 9 in groups of order 3^9, autpgrp needs about 14 minutes
##  and 1.5 GB (the stabilizer of the commutator form in GL_6(3)); three
##  such groups took two thirds of the time of the first family of 984
##  groups.  But Aut(E) is known: E/Z(E) is a symplectic space for the
##  commutator form, Inn(E) = E/Z(E), and Out(E) is the full group CSp_2n(3)
##  of similitudes (every similitude g lifts: map the generators to elements
##  with the image vectors and z to z^lambda; the relations hold because E
##  has exponent 3).
##
##  FS39_ExtraspecialAutRecord( E ) returns a record with the components
##  size, glAutos (lifts of generators of CSp_2n(3)) and agAutos (inner
##  automorphisms), the components of the record of autpgrp which FS38_Cheap
##  uses.  The one-argument calls AutomorphismGroupPGroup( E ) (those of
##  FS38_Cheap; the package FusionSystems calls it with a second argument)
##  are redirected to it for extraspecial E of exponent 3 and order >= 3^7.
##  FS39_CheckExtraspecialAut( n ) compares with autpgrp.
##

# is E extraspecial of exponent 3?
FS39_IsExtraspecialPlus := function( E )
    local Z;
    if Size( E ) < 27 or not IsOddInt( LogInt( Size( E ), 3 ) ) then return false; fi;
    Z := Center( E );
    if Size( Z ) <> 3 or Size( FrattiniSubgroup( E ) ) <> 3 then return false; fi;
    return ForAll( Pcgs( E ), x -> IsOne( x^3 ) ) and Exponent( E ) = 3;
end;

# rows H with H * G * TransposedMat( H ) = the block diagonal matrix with
# blocks [ [ 0, 1 ], [ -1, 0 ] ], for a non-degenerate alternating matrix G
FS39_HyperbolicBasis := function( G )
    local F, d, basis, rest, e, f, i, v, c, w;
    F := DefaultFieldOfMatrix( G ); d := Length( G );
    rest := List( IdentityMat( d, F ), ShallowCopy );
    basis := [];
    while Length( rest ) > 0 do
        e := rest[1];
        i := First( [ 2 .. Length( rest ) ], k -> not IsZero( e * G * rest[k] ) );
        if i = fail then Error( "FS39_HyperbolicBasis: the form is degenerate" ); fi;
        f := rest[i] / ( e * G * rest[i] );
        Add( basis, e ); Add( basis, f );
        w := [];
        for v in rest{ Difference( [ 2 .. Length( rest ) ], [ i ] ) } do
            # v - (v,f) e + (v,e) f is orthogonal to e and f
            Add( w, v - ( v * G * f ) * e + ( v * G * e ) * f );
        od;
        rest := w;
    od;
    return basis;
end;

FS39_ExtraspecialAutRecord := function( E )
    local F, Z, z, pcgsQ, d, n, b, G, i, j, c, HG, J, HJ, mats, delta, lift, gens, gl, ag;
    F := GF( 3 );
    Z := Center( E );
    z := First( GeneratorsOfGroup( Z ), x -> not IsOne( x ) );
    pcgsQ := ModuloPcgs( E, Z );
    b := AsList( pcgsQ ); d := Length( b ); n := d / 2;
    # the commutator form: [ b_i, b_j ] = z^G[i][j]
    G := NullMat( d, d, F );
    for i in [ 1 .. d ] do
        for j in [ 1 .. d ] do
            c := Comm( b[i], b[j] );
            if c = z then G[i][j] := One( F ); elif c = z^2 then G[i][j] := 2 * One( F ); elif not IsOne( c ) then Error( "commutator form" ); fi;
        od;
    od;
    HG := FS39_HyperbolicBasis( G );
    J := InvariantBilinearForm( Sp( d, 3 ) ).matrix;
    HJ := FS39_HyperbolicBasis( J );
    # generators of the isometry group of G, and a similitude with multiplier -1
    mats := List( GeneratorsOfGroup( Sp( d, 3 ) ), h -> HG^-1 * ( HJ * h * HJ^-1 ) * HG );
    delta := DiagonalMat( List( [ 1 .. d ], i -> ( -One( F ) )^( i mod 2 ) ) );     # -1 on the first vector of each hyperbolic pair
    Add( mats, HG^-1 * delta * HG );
    gens := Concatenation( b, [ z ] );
    lift := function( g )
        local lambda, imgs, r;
        r := g * G * TransposedMat( g );
        lambda := First( [ 1, 2 ], k -> r = k * G );
        if lambda = fail then Error( "FS39_ExtraspecialAutRecord: not a similitude" ); fi;
        imgs := List( [ 1 .. d ], i -> Product( [ 1 .. d ], j -> b[j]^IntFFE( g[i][j] ) ) );
        Add( imgs, z^lambda );
        r := GroupHomomorphismByImagesNC( E, E, gens, imgs );
        SetIsBijective( r, true );
        return r;
    end;
    gl := List( mats, lift );
    ag := List( b, x -> ConjugatorAutomorphismNC( E, x ) );
    return rec( size := 3^d * 2 * Size( Sp( d, 3 ) ), glAutos := gl, agAutos := ag, extraspecial := true );
end;

# the redirection of the calls of AutomorphismGroupPGroup for extraspecial
# groups of exponent 3 and order >= 3^7 (FS38_Cheap calls it with one
# argument; the package with a second argument "Over", in FS_AutHandle,
# where the hook below takes over before, and in FS_FrattiniActionData,
# which uses only the components glAutos and agAutos of the record)
if not IsBound( FS39_AutomorphismGroupPGroup ) then
    FS39_AutomorphismGroupPGroup := AutomorphismGroupPGroup;
    MakeReadWriteGlobal( "AutomorphismGroupPGroup" );
    AutomorphismGroupPGroup := function( arg )
        if Size( arg[1] ) >= 3^7 and FS39_IsExtraspecialPlus( arg[1] ) then
            return FS39_ExtraspecialAutRecord( arg[1] );
        fi;
        return CallFuncList( FS39_AutomorphismGroupPGroup, arg );
    end;
    MakeReadOnlyGlobal( "AutomorphismGroupPGroup" );
fi;

# the handle of Aut(E) for the package (FS_AutHandle), through
# FS_Options.autHandleHook: the automorphism group generated by the
# automorphisms above, with its nice monomorphism as the model
FS39_ExtraspecialAutHandle := function( E )
    local r, A, nice, P, h, d;
    if HasFSAutHandle( E ) then return FSAutHandle( E ); fi;
    r := FS39_ExtraspecialAutRecord( E );
    d := LogInt( Size( E ), 3 ) - 1;
    A := Group( Concatenation( r.glAutos, r.agAutos ) );
    SetIsGroupOfAutomorphisms( A, true );
    AssignNiceMonomorphismAutomorphismGroup( A, E );
    nice := NiceMonomorphism( A );
    P := Image( nice, A );
    if Size( P ) <> r.size then Error( "FS39_ExtraspecialAutHandle: the automorphisms generate a group of order ", Size( P ), " instead of ", r.size ); fi;
    h := rec( X := E, p := 3, ispc := false, group := A, nice := nice, model := P,
              autrec := rec( glAutos := r.glAutos, agAutos := r.agAutos, glOrder := 2 * Size( Sp( d, 3 ) ), size := r.size ) );
    h.to := a -> ImagesRepresentative( nice, a );
    h.from := x -> PreImagesRepresentative( nice, x );
    h.inn := SubgroupNC( h.model, List( GeneratorsOfGroup( E ), g -> h.to( ConjugatorAutomorphismNC( E, g ) ) ) );
    SetFSAutHandle( E, h );
    return h;
end;
FS_Options.autHandleHook := function( X )
    if Size( X ) >= 3^7 and FS39_IsExtraspecialPlus( X ) then return FS39_ExtraspecialAutHandle( X ); fi;
    return fail;
end;

# comparison with autpgrp for 3^{1+2n}_+ (n = 2: seconds; n = 3: about 14 minutes)
FS39_CheckExtraspecialAut := function( n )
    local E, r, a, pcgsQ, mat, M1, M2, ok;
    E := Image( IsomorphismPcGroup( ExtraspecialGroup( 3^( 2 * n + 1 ), "+" ) ) );
    if not FS39_IsExtraspecialPlus( E ) then Error( "not recognised" ); fi;
    r := FS39_ExtraspecialAutRecord( E );
    ok := ForAll( Concatenation( r.glAutos, r.agAutos ), f -> IsBijective( f ) and ForAll( GeneratorsOfGroup( E ), x -> ForAll( GeneratorsOfGroup( E ), y -> ( x * y )^f = x^f * y^f ) ) );
    a := FS39_AutomorphismGroupPGroup( E );
    pcgsQ := ModuloPcgs( E, FrattiniSubgroup( E ) );
    mat := f -> ImmutableMatrix( GF( 3 ), List( pcgsQ, g -> ExponentsOfPcElement( pcgsQ, ImagesRepresentative( f, g ) ) * One( GF( 3 ) ) ) );
    M1 := Group( List( r.glAutos, mat ) );
    M2 := Group( List( Concatenation( a.glAutos, a.agAutos ), mat ) );
    Print( "3^{1+", 2 * n, "}_+: automorphisms ", ok, "; |Aut| = ", r.size, " (autpgrp: ", a.size, "); the images in GL(E/Phi(E)) have the orders ", Size( M1 ), " and ", Size( M2 ), ", equal groups: ", M1 = M2, "\n" );
    return ok and r.size = a.size and M1 = M2;
end;
