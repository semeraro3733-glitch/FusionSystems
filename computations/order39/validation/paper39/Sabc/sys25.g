# Parameters (a,b,c) over GF(9) of the 25 groups of order 3^9 with an essential subgroup 3^5 and SL_2(9).
# tau: an automorphism of order 8 in Aut_F(S) which acts on D, V/D, U, Z_0, S/N with eigenvalues om, om^-1, om^2, 1, om^3 (and their cubes).
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SizeScreen( [ 4096, 24 ] ); SetPrintFormattingStatus( "*stdout*", false );
Read( "<scratch>/fam/grps25.g" );
Read( "<scratch>/fam/model.g" ); LoadPackage( "polycyclic", false ); LoadPackage( "FusionSystems", false );
if not IsBound( FS39_SystemFromData ) then Read( "<scratch>/fam3/fromdata.g" ); fi;
Read( "<scratch>/fam3/theta.g" );
xx := Indeterminate( GF( 3 ), "x" ); o3 := One( GF( 3 ) ); F9l := AsList( F9 );
p1 := xx^2 - xx - o3; if not IsZero( Value( p1, om ) ) then Error( "p1" ); fi;
p5 := xx^2 + xx - o3; p2 := xx^2 + o3; p0 := xx - o3;
MatOn := function( H, L, tau )
    local hom, V, pcgs;
    hom := NaturalHomomorphismByNormalSubgroup( H, L ); V := Image( hom );
    if not IsElementaryAbelian( V ) then return fail; fi;
    pcgs := Pcgs( V );
    return [ hom, pcgs, List( pcgs, y -> ExponentsOfPcElement( pcgs, Image( hom, Image( tau, PreImagesRepresentative( hom, y ) ) ) ) * o3 ) ];
end;
Comp := function( H, L, tau, f )
    local m, K;
    m := MatOn( H, L, tau );
    if m = fail then Error( "section not elementary abelian" ); fi;
    K := NullspaceMat( Value( f, m[3], m[3]^0 ) );
    return ClosureGroup( L, List( K, v -> PreImagesRepresentative( m[1], PcElementByExponents( m[2], List( v, IntFFE ) ) ) ) );
end;
CT := function( base, tau, wt )      # base^alpha for alpha in GF(9), where tau multiplies the coordinate by om^wt
    local b2, l, i, j;
    b2 := Image( tau, base ); l := [];
    for i in [ 0 .. 2 ] do for j in [ 0 .. 2 ] do Add( l, [ base^i * b2^j, i * om^0 + j * om^wt ] ); od; od;
    return l;
end;
Lk := function( tab, g ) local e; e := First( tab, y -> y[1] = g ); if e = fail then Error( "Lk" ); fi; return e[2]; end;
El := function( tab, al ) return First( tab, y -> y[2] = al )[1]; end;
Weights := function( S, E0, tau )    # is tau as required?  returns the sections or fail
    local N, C, D, VC;
    N := Normalizer( S, E0 ); C := Centre( N ); D := DerivedSubgroup( N );
    if Size( N ) <> 3^7 or Size( C ) <> 27 or Size( D ) <> 9 then Error( "N" ); fi;
    if MinimalPolynomial( GF( 3 ), MatOn( D, TrivialSubgroup( S ), tau )[3] ) <> p1 then return fail; fi;
    if MinimalPolynomial( GF( 3 ), MatOn( N, C, tau )[3] ) <> p5 * p2 then return fail; fi;
    if MinimalPolynomial( GF( 3 ), MatOn( S, N, tau )[3] ) <> p1 then return fail; fi;
    if MinimalPolynomial( GF( 3 ), MatOn( C, D, tau )[3] ) <> p0 then return fail; fi;
    return [ N, C, D ];
end;
Params := function( nm, label, code )
    local S, d, pc, auts, tau, w, E0, i, k, g, N, C, D, Z0, VC, V1, UC, U1, H1, H2, B, z, v1, x1, tv, tu, td, c1, u1, d1, a, b, c, h, xw, al, s, t, e, res, best, y, q, qs, forms, cnt, G, hom, imgs, xx2, ok, zz, bb, hs, chk;
    S := PcGroupCode( code, 3^9 ); pc := Pcgs( S );
    Read( Concatenation( FS_Repo( "order39/data/systems/" ), label, ".g" ) );
    for d in FS39_SYSTEMS do
        E0 := Subgroup( S, List( d.data.ess[1].gens, v -> PcElementByExponents( pc, v ) ) );
        auts := List( d.data.autS, m -> GroupHomomorphismByImagesNC( S, S, AsList( pc ), List( m, v -> PcElementByExponents( pc, v ) ) ) );
        cnt := 0; w := fail;
        while w = fail and cnt < 4000 do
            cnt := cnt + 1;
            tau := Product( [ 1 .. Random( 1, 8 ) ], i -> Random( auts ) );
            while Order( tau ) mod 3 = 0 do tau := tau^3; od;
            if Order( tau ) = 8 then w := Weights( S, E0, tau ); if w = fail then tau := tau^5; w := Weights( S, E0, tau ); fi; fi;
        od;
        if w <> fail then break; fi;
    od;
    if w = fail then Print( "#X ", nm, " no tau found\n" ); return fail; fi;
    N := w[1]; C := w[2]; D := w[3];
    Z0 := Comp( C, TrivialSubgroup( S ), tau, p0 );
    VC := Comp( N, C, tau, p5 ); UC := Comp( N, C, tau, p2 );
    V1 := Comp( VC, TrivialSubgroup( S ), tau, p5 ); U1 := Comp( UC, TrivialSubgroup( S ), tau, p2 );
    H1 := Comp( S, FrattiniSubgroup( S ), tau, p1 ); H2 := Comp( H1, Intersection( H1, C ), tau, p1 );
    B := H2; if Size( B ) = 3^5 then B := Comp( H2, D, tau, p1 ); fi;
    if List( [ Z0, V1, U1, B ], Size ) <> [ 3, 9, 9, 81 ] then Error( "sizes" ); fi;
    z := First( Z0, y -> y <> One( S ) );
    v1 := First( V1, y -> y <> One( S ) ); x1 := First( B, y -> not y in D );
    # scale x1 (by powers of tau) such that b = 1 if b <> 0
    res := [];
    for k in [ 0 .. 7 ] do
        xx2 := x1; for i in [ 1 .. k ] do xx2 := Image( tau, xx2 ); od;
        c1 := Comm( v1, xx2 );
        u1 := First( U1, y -> y^-1 * c1 in C );
        tu := CT( u1, tau, 2 ); d1 := Comm( v1, u1 ); td := CT( d1, tau, 1 ); tv := CT( v1, tau, -1 );
        if not ForAll( tv, y -> ForAll( tu, t -> Comm( y[1], t[1] ) = El( td, y[2] * t[2] ) ) ) then Error( "pairing" ); fi;
        for zz in [ z, z^2 ] do
            a := Lk( td, Comm( zz, xx2 ) ); c := Lk( td, xx2^3 );
            # exponent of zz in [v(s), x(1)] u(s)^-1
            e := function( s ) local y; y := El( tu, s )^-1 * Comm( El( tv, s ), xx2 ); return First( [ 0 .. 2 ], j -> zz^-j * y in D ); end;
            bb := Filtered( AsList( F9 ), b -> ForAll( F9, s -> Tr3( b * s^3 ) = e( s ) * om^0 ) );
            if Length( bb ) <> 1 then Error( "b" ); fi;
            Add( res, rec( a := a, b := bb[1], c := c, x1 := xx2, z := zz, u1 := u1, d1 := d1 ) );
        od;
    od;
    best := Filtered( res, r -> r.b = om^0 or IsZero( r.b ) );
    best := First( best, r -> true );
    # which q(s,w) = e2 s^2 w + e3 ab s^3 w^4 + e4 ab^3 s w^6 and H = e1 ab hold in S for all s, t and w (x(om^(3k)) = tau^k(x1))?
    td := CT( best.d1, tau, 1 ); tu := CT( best.u1, tau, 2 ); tv := CT( v1, tau, -1 );
    xw := function( al ) local y, i; if IsZero( al ) then return One( S ); fi; y := best.x1; for i in [ 0 .. 7 ] do if om^( 3 * i ) = al then return y; fi; y := Image( tau, y ); od; end;
    qs := List( F9l, s -> List( F9l, function( w ) local y, j; y := El( tu, s * w )^-1 * Comm( El( tv, s ), xw( w ) ); j := IntFFE( Tr3( best.b * s^3 * w ) ); return Lk( td, best.z^-j * y ); end ) );
    forms := Filtered( Tuples( [ 1, -1 ], 3 ), e -> ForAll( [ 1 .. 9 ], i -> ForAll( [ 1 .. 9 ], j -> qs[i][j] = e[1] * F9l[i]^2 * F9l[j] + e[2] * best.a * best.b * F9l[i]^3 * F9l[j]^4 + e[3] * best.a * best.b^3 * F9l[i] * F9l[j]^6 ) ) );
    hs := Filtered( [ 1, -1 ], e -> ForAll( F9, t -> ForAll( F9, w -> Comm( El( tu, t ), xw( w ) ) = El( td, e * best.a * best.b * t^3 * w ) ) ) );
    chk := ForAll( F9, w -> Comm( best.z, xw( w ) ) = El( td, best.a * w^3 ) and xw( w )^3 = El( td, best.c * w^3 ) );
    Print( "#FIT ", nm, " signs of q ", forms, " sign of H ", hs, " other relations ", chk, " x commute ", ForAll( F9, w -> Comm( xw( w ), best.x1 ) = One( S ) ),
           " x additive mod D ", ForAll( F9, w -> ForAll( F9, w2 -> xw( w ) * xw( w2 ) * xw( w + w2 )^-1 in D ) ), "\n" );
    # the model group with these parameters, and the isomorphism
    G := ModelGroup( best.a, best.b, best.c );
    if G = fail then Print( "#X ", nm, " model inconsistent\n" ); return fail; fi;
    td := CT( best.d1, tau, 1 ); tu := CT( best.u1, tau, 2 ); tv := CT( v1, tau, -1 );
    xw := function( al ) local y, i; y := best.x1; for i in [ 0 .. 7 ] do if om^( 3 * i ) = al then return y; fi; y := Image( tau, y ); od; end;
    # generators of the model: x(1), x(om), v(1), v(om), z, u(1), u(om), d(1), d(om)
    imgs := [ xw( om^0 ), xw( om ), El( tv, om^0 ), El( tv, om ), best.z, El( tu, om^0 ), El( tu, om ), El( td, om^0 ), El( td, om ) ];
    hom := GroupHomomorphismByImages( G, S, GeneratorsOfGroup( G ), imgs );
    ok := hom <> fail and Size( Image( hom ) ) = 3^9;
    Print( "#PAR ", nm, " ", label, " a ", LogF( best.a ), " b ", LogF( best.b ), " c ", LogF( best.c ), " class ", ClassOf( best.a, best.b, best.c ), " isomorphism ", ok, " systems ", Length( FS39_SYSTEMS ), "\n" );
    Theta( nm, G, hom, best, S, FS39_SYSTEMS );
    return best;
end;
for i in [ K, K + 4 .. Length( GRPS ) - ( ( Length( GRPS ) - K ) mod 4 ) ] do Params( GRPS[i][1], GRPS[i][2], GRPS[i][3] ); od;
Print( "#DONE\n" );
QUIT;
