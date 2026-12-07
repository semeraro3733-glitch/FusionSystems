# Structure invariants of a descendant S of order 3^9 of Q = SmallGroup(729, 425) (7 December 2026; notes.md):
# the radical line <y> of the commutator map V x V -> Phi/Z, the hyperplane H (preimage of the abelian
# maximal subgroup of Q), the maps beta(u, .) : V/<y> -> Z (u in Phi/Z), gamma(t) = [y, t], the matrices
# N_t = [gamma(t) | beta(z1, t) | beta(z2, t)] (t in V/<y>), the cubes, and the GF(27) condition of Lemma 1
# (the 3-dimensional space of the N_t consists of invertible matrices and is isotopic to a field).
#   Inv425( S ) returns a record; Inv425String( r ) a one-line summary.

Inv425 := function( S )
    local F, PhiS, ZS, mV, mZ, pZ, om, vecV, liftV, rad, H, Vall, t, rk, a, b, c, y, aa, bb, cc, yy,
          u1, u2, beta, gam, cube, N, Mu, lam, mu, vs, combos, allinv, P0, Qs, span, closed, x, y2,
          r, i, j, k, Ahat, sp, isfield, Ncnt;
    F := GF( 3 );
    PhiS := FrattiniSubgroup( S );
    ZS := PCentralSeries( S, 3 )[ 3 ];
    mV := ModuloPcgs( S, PhiS );
    mZ := ModuloPcgs( PhiS, ZS );
    pZ := Pcgs( ZS );
    if Length( mV ) <> 4 or Length( mZ ) <> 2 or Length( pZ ) <> 3 then Error( "Inv425: not a descendant of 729#425" ); fi;
    om := function( s, t ) return ExponentsOfPcElement( mZ, Comm( s, t ) ) * One( F ); end;
    liftV := v -> Product( [ 1 .. 4 ], i -> mV[i]^IntFFE( v[i] ) );
    # the radical of the commutator map on V (bilinear modulo Z)
    # rows of the matrix: for each i the concatenation over j of om(g_i, g_j); a radical vector lam has sum_i lam_i row_i = 0
    rad := NullspaceMat( List( [ 1 .. 4 ], i -> Concatenation( List( [ 1 .. 4 ], j -> om( mV[i], mV[j] ) ) ) ) );
    if Length( rad ) <> 1 then Error( "Inv425: radical not a line" ); fi;
    y := rad[1];
    # H = { t : om(t, .) has rank <= 1 } (a subspace of dimension 3 containing y)
    Vall := Filtered( Elements( F^4 ), v -> not IsZero( v ) );
    H := Filtered( Vall, v -> RankMat( List( [ 1 .. 4 ], j -> om( liftV( v ), mV[j] ) ) ) <= 1 );
    H := VectorSpace( F, H );
    if Dimension( H ) <> 3 then Error( "Inv425: H" ); fi;
    b := First( Basis( H ), v -> RankMat( [ v, y ] ) = 2 );
    c := First( Basis( H ), v -> RankMat( [ v, y, b ] ) = 3 );
    a := First( IdentityMat( 4, F ), v -> not v in H );
    aa := liftV( a ); bb := liftV( b ); cc := liftV( c ); yy := liftV( y );
    u1 := Comm( aa, bb ); u2 := Comm( aa, cc );
    if RankMat( [ om( aa, bb ), om( aa, cc ) ] ) <> 2 then Error( "Inv425: z1, z2" ); fi;
    beta := function( u, s ) return ExponentsOfPcElement( pZ, Comm( u, s ) ) * One( F ); end;
    gam := s -> ExponentsOfPcElement( pZ, Comm( yy, s ) ) * One( F );
    cube := s -> ExponentsOfPcElement( pZ, s^3 ) * One( F );
    r := rec( );
    r.cy := cube( yy );
    r.ycube1 := IsZero( r.cy );
    r.cubes := List( [ aa, bb, cc ], cube );
    # beta(u, .) on V/<y> = <a, b, c>: rank for the 4 points of P(Phi/Z)
    r.Mranks := List( [ [ 1, 0 ], [ 0, 1 ], [ 1, 1 ], [ 1, 2 ] ] * One( F ), l ->
        RankMat( List( [ aa, bb, cc ], s -> l[1] * beta( u1, s ) + l[2] * beta( u2, s ) ) ) );
    # N_t for t in V/<y>: 13 points; the rank of beta(., t) and of N_t
    N := function( tv ) local s; s := liftV( tv ); return TransposedMat( [ gam( s ), beta( u1, s ), beta( u2, s ) ] ); end;
    vs := List( Filtered( Elements( F^3 ), v -> not IsZero( v ) and First( v, e -> not IsZero( e ) ) = One( F ) ), v -> v[1] * a + v[2] * b + v[3] * c );
    r.Bt := List( vs, tv -> RankMat( [ beta( u1, liftV( tv ) ), beta( u2, liftV( tv ) ) ] ) );
    r.Nt := List( vs, tv -> RankMat( N( tv ) ) );
    # the GF(27) condition
    allinv := ForAll( r.Nt, x -> x = 3 );
    isfield := false;
    if allinv then
        P0 := N( a )^-1;
        Qs := [ P0 * N( a ), P0 * N( b ), P0 * N( c ) ];
        sp := VectorSpace( F, List( Qs, m -> Concatenation( m ) ) );
        isfield := Dimension( sp ) = 3 and ForAll( Qs, m1 -> ForAll( Qs, m2 -> Concatenation( m1 * m2 ) in sp and m1 * m2 = m2 * m1 ) );
    fi;
    r.anis := allinv;
    r.field := isfield;
    # Ahat: centre, derived subgroup, Frattini
    Ahat := Filtered( MaximalSubgroups( S ), M -> IsElementaryAbelian( M / ZS ) );
    if Length( Ahat ) <> 1 then Error( "Inv425: Ahat" ); fi;
    Ahat := Ahat[1];
    r.ZA := Size( Centre( Ahat ) );
    r.dA := Size( DerivedSubgroup( Ahat ) );
    r.fA := Size( FrattiniSubgroup( Ahat ) );
    r.ZS := Size( Centre( S ) );
    # kappa-type data: [b, c] modulo [Phi, b] + [Phi, c] (well defined up to the choice of b, c in H)
    r.gy := List( [ aa, bb, cc ], gam );
    return r;
end;

Inv425String := function( r )
    return Concatenation( "y^3=1:", String( r.ycube1 ), ";M:", String( r.Mranks ), ";Bt:", String( r.Bt ), ";Nt:", String( r.Nt ),
        ";anis:", String( r.anis ), ";field:", String( r.field ), ";|Z(A)|=", String( r.ZA ), ";|A'|=", String( r.dA ),
        ";|Phi(A)|=", String( r.fA ), ";|Z(S)|=", String( r.ZS ) );
end;
