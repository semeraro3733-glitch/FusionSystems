#############################################################################
##  direct.g   the groups S = V D of the normal large case with |S/E| = 3, given by ( V, x, w, z ) and ( D, alpha, beta, zeta ):
##             d in D acts on V as x^alpha(d) w^beta(d); if z is given, z in Z(V) is identified with zeta in Omega_1(Z(D))
##
##  types    A   V = 3^4,             u = 4      B   V = 9^2,        u = 4
##           C   V = 3^2 x 3^{1+2},   u = 4      D   V = [243,2],    u = 4
##           M   V = 3^3, u = 3   NM  V = 3^2 x 3^3, u = 5   ME  V = 3^3 x 3^{1+2}, u = 5
##
Read( Concatenation( GENDIR, "/base.g" ) );;
Read( Concatenation( GENDIR, "/orb.g" ) );;
F3 := GF( 3 );;
# V as a list of relative data: we take V as a pc group with a fixed pcgs, x and w as lists of images of that pcgs
GEN_Types := rec();;
GEN_MakeTypes := function()
    local F, V, g, mk, a, b, z;
    mk := function( name, V, xi, wi, z, u, sg ) GEN_Types.( name ) := rec( name := name, V := V, x := xi, w := wi, z := z, u := u, signs := sg ); end;
    # signs: list of [ sign on alpha, sign on beta, sign on zeta ] induced by automorphisms of V
    V := ElementaryAbelianGroup( IsPcGroup, 27 ); g := Pcgs( V );
    mk( "M", V, [ g[1]*g[2], g[2]*g[3], g[3] ], fail, fail, 3, [ [ -1, 1, 1 ] ] );
    V := ElementaryAbelianGroup( IsPcGroup, 81 ); g := Pcgs( V );          # n1e1 n2e1 n1e2 n2e2
    mk( "A", V, [ g[1]*g[2], g[2], g[3]*g[4], g[4] ], [ g[1], g[2], g[3]*g[1], g[4]*g[2] ], fail, 4, [ [ -1, 1, 1 ], [ 1, -1, 1 ] ] );
    # 9^2: pcgs a, b, a^3, b^3; x: a -> b, b -> a^-1 b^-1; w: 4-th power
    F := FreeGroup( IsSyllableWordsFamily, 4 ); g := GeneratorsOfGroup( F );
    V := PcGroupFpGroup( F / [ g[1]^3/g[3], g[2]^3/g[4], g[3]^3, g[4]^3 ] ); g := Pcgs( V ); a := g[1]; b := g[2];
    mk( "B", V, [ b, a^-1*b^-1, b^3, (a^-1*b^-1)^3 ], List( g, y -> y^4 ), fail, 4, [ [ -1, 1, 1 ] ] );
    # 3^2 x 3^{1+2}: f1, f2, n1, n2, z = [ f2, f1 ]^-1 ...
    F := FreeGroup( IsSyllableWordsFamily, 5 ); g := GeneratorsOfGroup( F );
    V := PcGroupFpGroup( F / Concatenation( List( g, y -> y^3 ), [ Comm( g[2], g[1] )/g[5] ] ) ); g := Pcgs( V );
    z := Comm( g[1], g[2] );       # f1 -> f1 f2 z commutes with the inversion of f1, f2
    mk( "C", V, [ g[1]*g[2]*z, g[2], g[3]*g[4], g[4], g[5] ], [ g[1]*g[3], g[2]*g[4], g[3], g[4], g[5] ], z, 4, [ [ -1, 1, -1 ], [ 1, -1, 1 ] ] );
    # [243,2]: a, b, z = [ a, b ], a^3, b^3
    F := FreeGroup( IsSyllableWordsFamily, 5 ); g := GeneratorsOfGroup( F );
    V := PcGroupFpGroup( F / [ g[1]^3/g[4], g[2]^3/g[5], g[3]^3, g[4]^3, g[5]^3, Comm( g[2], g[1] )/g[3] ] ); g := Pcgs( V );
    a := g[1]; b := g[2]; z := Comm( a, b );
    mk( "D", V, [ b, a^-1*b^-1*z, g[3], b^3, (a^-1*b^-1*z)^3 ], [ a^4, b^4, g[3], g[4]^4, g[5]^4 ], z, 4, [ [ -1, 1, -1 ] ] );
    V := ElementaryAbelianGroup( IsPcGroup, 243 ); g := Pcgs( V );
    mk( "NM", V, [ g[1]*g[2], g[2], g[3]*g[4], g[4]*g[5], g[5] ], fail, fail, 5, [ [ -1, 1, 1 ] ] );
    F := FreeGroup( IsSyllableWordsFamily, 6 ); g := GeneratorsOfGroup( F );
    V := PcGroupFpGroup( F / Concatenation( List( g, y -> y^3 ), [ Comm( g[2], g[1] )/g[3] ] ) ); g := Pcgs( V );
    z := Comm( g[1], g[2] );
    mk( "ME", V, [ g[1]*g[2]*z, g[2], g[3], g[4]*g[5], g[5]*g[6], g[6] ], fail, z, 5, [ [ -1, 1, -1 ] ] );
end;;
GEN_MakeTypes();;
# checks of the types: x, w are automorphisms of order 3 which commute, z is fixed, x normalises a complement R of the kernel
GEN_CheckTypes := function()
    local n, T, g, fx, fw, res;
    for n in RecNames( GEN_Types ) do
        T := GEN_Types.( n ); g := Pcgs( T.V );
        fx := GroupHomomorphismByImages( T.V, T.V, g, T.x ); if fx = fail or not IsBijective( fx ) or Order( fx ) <> 3 then Error( "x ", n ); fi;
        res := [ n, Size( T.V ), "x of order 3" ];
        if T.w <> fail then
            fw := GroupHomomorphismByImages( T.V, T.V, g, T.w ); if fw = fail or not IsBijective( fw ) or Order( fw ) <> 3 then Error( "w ", n ); fi;
            if fx*fw <> fw*fx then Error( "commute ", n ); fi; Add( res, "w of order 3, commutes with x" );
            if T.z <> fail and T.z^fw <> T.z then Error( "z w" ); fi;
        fi;
        if T.z <> fail then if T.z^fx <> T.z or not T.z in Center( T.V ) then Error( "z x" ); fi; Add( res, "z central and fixed" ); fi;
        Print( res, "\n" );
    od;
end;;
# the split extension V:D; imgs[i] = images of Pcgs( V ) under the i-th pcgs element of D; then the central amalgamation
GEN_SplitV := function( D, V, imgs )
    local pd, pv, k, n, F, f, coll, w, i, j, ex;
    pd := Pcgs( D ); pv := Pcgs( V ); k := Length( pd ); n := Length( pv );
    F := FreeGroup( IsSyllableWordsFamily, k + n ); f := GeneratorsOfGroup( F );
    coll := SingleCollector( F, ListWithIdenticalEntries( k + n, 3 ) );
    w := function( ex, off ) local r, a; r := []; for a in [ 1 .. Length( ex ) ] do if ex[a] <> 0 then Add( r, off + a ); Add( r, ex[a] ); fi; od; return ObjByExtRep( FamilyObj( f[1] ), r ); end;
    for i in [ 1 .. k ] do
        ex := ExponentsOfPcElement( pd, pd[i]^3 ); if ForAny( ex, a -> a <> 0 ) then SetPower( coll, i, w( ex, 0 ) ); fi;
        for j in [ i + 1 .. k ] do SetConjugate( coll, j, i, w( ExponentsOfPcElement( pd, pd[j]^pd[i] ), 0 ) ); od;
        for j in [ 1 .. n ] do SetConjugate( coll, k + j, i, w( ExponentsOfPcElement( pv, imgs[i][j] ), k ) ); od;
    od;
    for i in [ 1 .. n ] do
        ex := ExponentsOfPcElement( pv, pv[i]^3 ); if ForAny( ex, a -> a <> 0 ) then SetPower( coll, k + i, w( ex, k ) ); fi;
        for j in [ i + 1 .. n ] do SetConjugate( coll, k + j, k + i, w( ExponentsOfPcElement( pv, pv[j]^pv[i] ), k ) ); od;
    od;
    UpdatePolycyclicCollector( coll );
    return GroupByRwsNC( coll );
end;;
# powers of x and w on the pcgs of V:  table[ a+1 ][ b+1 ] = images under x^a w^b
GEN_PowerTable := function( T )
    local g, id, fx, fw, tab, a, b, f;
    g := Pcgs( T.V ); fx := GroupHomomorphismByImagesNC( T.V, T.V, g, T.x ); tab := [];
    if T.w <> fail then fw := GroupHomomorphismByImagesNC( T.V, T.V, g, T.w ); else fw := IdentityMapping( T.V ); fi;
    for a in [ 0 .. 2 ] do tab[a+1] := []; for b in [ 0 .. 2 ] do f := fx^a * fw^b; tab[a+1][b+1] := List( g, y -> ImagesRepresentative( f, y ) ); od; od;
    return tab;
end;;
GEN_LastV := fail;;
# S for the data; alpha, beta: vectors over GF(3) (functionals on D/Phi(D) for pc), zeta in D or fail
GEN_BuildS := function( T, D, pc, alpha, beta, zeta )
    local tab, imgs, P, pp, k, n, zz, q;
    if not IsBound( T.tab ) then T.tab := GEN_PowerTable( T ); fi;
    imgs := List( Pcgs( D ), d -> T.tab[ IntFFE( ( ExponentsOfPcElement( pc, d ) * One( F3 ) ) * alpha ) + 1 ][ IntFFE( ( ExponentsOfPcElement( pc, d ) * One( F3 ) ) * beta ) + 1 ] );
    P := GEN_SplitV( D, T.V, imgs );
    pp := Pcgs( P ); k := Length( Pcgs( D ) ); n := Length( Pcgs( T.V ) );
    if zeta = fail then GEN_LastV := pp{[ k + 1 .. k + n ]}; return P; fi;
    zz := PcElementByExponentsNC( pp, Concatenation( ExponentsOfPcElement( Pcgs( D ), zeta ), ExponentsOfPcElement( Pcgs( T.V ), T.z^-1 ) ) );
    q := NaturalHomomorphismByNormalSubgroupNC( P, Subgroup( P, [ zz ] ) );
    GEN_LastV := List( pp{[ k + 1 .. k + n ]}, g -> ImagesRepresentative( q, g ) );        # the images of the pcgs of V in S
    return Image( q );
end;;
# representatives of the data for D: list of [ alpha, beta, zeta ], beta = 0 if T.w = fail, zeta = fail if T.z = fail
GEN_Data := function( T, d )
    local r, z, V, nV, U, nU, gens, m, s, PG, res, zz, zo, stz, A, ao, sta, bo, zv, zel, o1, o2, o3, neg, triv;
    r := Length( d.pc ); V := Set( Elements( F3^r ) ); nV := Length( V ); V := List( V, v -> ImmutableVector( F3, v ) );
    z := Length( d.pz );
    if T.z <> fail then U := Set( List( Elements( F3^z ), v -> ImmutableVector( F3, v ) ) ); else U := []; fi; nU := Length( U );
    # points: alpha in 1 .. nV, beta in nV + [ 1 .. nV ], zeta in 2 nV + [ 1 .. nU ]
    gens := [];
    for m in d.gens do
        o1 := List( V, v -> PositionSet( V, ImmutableVector( F3, m[1] * v ) ) );
        o3 := List( U, u -> PositionSet( U, ImmutableVector( F3, u * m[2]^-1 ) ) );
        Add( gens, PermList( Concatenation( o1, nV + o1, 2*nV + o3 ) ) );
    od;
    for s in T.signs do
        neg := List( V, v -> PositionSet( V, ImmutableVector( F3, -v ) ) ); triv := [ 1 .. nV ];
        o1 := triv; if s[1] = -1 then o1 := neg; fi;
        o2 := triv; if s[2] = -1 then o2 := neg; fi;
        o3 := [ 1 .. nU ]; if s[3] = -1 then o3 := List( U, u -> PositionSet( U, ImmutableVector( F3, -u ) ) ); fi;
        Add( gens, PermList( Concatenation( o1, nV + o2, 2*nV + o3 ) ) );
    od;
    PG := Group( Set( gens ), () );
    res := [];
    if T.z <> fail then
        zz := List( d.pz, g -> ExponentsOfPcElement( d.pc, g ) * One( F3 ) );
        zo := List( Orbits( PG, Filtered( [ 1 .. nU ], i -> not IsZero( U[i] ) ) + 2*nV ), o -> o[1] );
    else zo := [ fail ]; fi;
    for m in zo do
        if m = fail then stz := PG; zel := fail; A := Filtered( [ 1 .. nV ], i -> not IsZero( V[i] ) ); bo := [ 1 .. nV ];
        else
            stz := Stabilizer( PG, m ); zel := PcElementByExponentsNC( d.pz, List( U[ m - 2*nV ], IntFFE ) );
            zv := U[ m - 2*nV ] * zz; bo := Filtered( [ 1 .. nV ], i -> IsZero( zv * V[i] ) ); A := Filtered( bo, i -> not IsZero( V[i] ) );
        fi;
        for ao in Orbits( stz, A ) do
            if T.w = fail then Add( res, [ V[ ao[1] ], 0 * V[ ao[1] ], zel ] );
            else
                sta := Stabilizer( stz, ao[1] );
                Append( res, List( Orbits( sta, nV + bo ), o -> [ V[ ao[1] ], V[ o[1] - nV ], zel ] ) );
            fi;
        od;
    od;
    return res;
end;;

# V_0 = [ Omega_1( Z( E ) ), R ], E = V C, for the group S built last from the data ( alpha, beta )
GEN_V0Last := function( T, S, alpha, beta )
    local ind;
    if T.name = "M" or T.name = "NM" then ind := [ 1 .. Length( GEN_LastV ) ];
    elif T.name = "A" then if IsZero( beta ) or beta = alpha or beta = -alpha then ind := [ 1 .. 4 ]; else ind := [ 1, 2 ]; fi;
    elif T.name = "B" then ind := [ 3, 4 ];
    elif T.name = "C" then ind := [ 3, 4 ];
    elif T.name = "D" then ind := [ 4, 5 ];
    elif T.name = "ME" then ind := [ 4, 5, 6 ];
    fi;
    return Subgroup( S, GEN_LastV{ ind } );
end;;
