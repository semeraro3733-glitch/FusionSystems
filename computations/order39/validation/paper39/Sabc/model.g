# The group S(a,b,c) of order 3^9, a, b, c in GF(9):
# generators x(1), x(om), v(1), v(om), z, u(1), u(om), d(1), d(om), with Comm( g, h ) = g^-1 h^-1 g h and
#   [v(s),u(t)] = d(st), [z,x(w)] = d(a w^3), [u(t),x(w)] = d(H t^3 w), [v(s),x(w)] = u(sw) z^Tr(b s^3 w) d(q(s,w)), x(w)^3 = d(c w^3).
F9 := GF( 9 ); om := Z( 9 ); Tr3 := al -> al + al^3;
LogF := function( al ) if IsZero( al ) then return "0"; else return Concatenation( "w", String( LogFFE( al, om ) ) ); fi; end;
co := function( al ) local i, j; for i in [ 0 .. 2 ] do for j in [ 0 .. 2 ] do if i * om^0 + j * om = al then return [ i, j ]; fi; od; od; end;   # coordinates on 1, om
if not IsBound( EPS ) then EPS := [ 1, 1, 1, -1 ]; fi;   # signs: H = EPS[1]*a*b; q = EPS[2]*s^2 w + EPS[3]*a*b*s^3 w^4 + EPS[4]*a*b^3*s*w^6
ModelGroup := function( a, b, c )
    local coll, bas, i, j, W, q, h;
    bas := [ om^0, om ];
    W := function( z, u, d ) local l; l := []; if z mod 3 <> 0 then Append( l, [ 5, z mod 3 ] ); fi;
        u := co( u ); d := co( d );
        if u[1] <> 0 then Append( l, [ 6, u[1] ] ); fi; if u[2] <> 0 then Append( l, [ 7, u[2] ] ); fi;
        if d[1] <> 0 then Append( l, [ 8, d[1] ] ); fi; if d[2] <> 0 then Append( l, [ 9, d[2] ] ); fi; return l; end;
    h := EPS[1] * a * b;
    q := function( s, w ) return EPS[2] * s^2 * w + EPS[3] * a * b * s^3 * w^4 + EPS[4] * a * b^3 * s * w^6; end;
    coll := FromTheLeftCollector( 9 );
    for i in [ 1 .. 9 ] do SetRelativeOrder( coll, i, 3 ); od;
    for i in [ 1, 2 ] do
        SetPower( coll, i, W( 0, 0 * om, c * bas[i]^3 ) );
        for j in [ 1, 2 ] do
            SetConjugate( coll, 2 + j, i, Concatenation( [ 2 + j, 1 ], W( IntFFE( Tr3( b * bas[j]^3 * bas[i] ) ), bas[j] * bas[i], q( bas[j], bas[i] ) ) ) );
            SetConjugate( coll, 5 + j, i, Concatenation( [ 5 + j, 1 ], W( 0, 0 * om, h * bas[j]^3 * bas[i] ) ) );
            SetConjugate( coll, 5 + j, 2 + i, Concatenation( [ 5 + j, 1 ], W( 0, 0 * om, - bas[i] * bas[j] ) ) );
        od;
        SetConjugate( coll, 5, i, Concatenation( [ 5, 1 ], W( 0, 0 * om, a * bas[i]^3 ) ) );
    od;
    UpdatePolycyclicCollector( coll );
    if not IsConfluent( coll ) then return fail; fi;
    return PcGroupFpGroup( Image( IsomorphismFpGroup( PcpGroupByCollectorNC( coll ) ) ) );
end;
# canonical representative of the class of (a,b,c): b = 1 or 0; for b = 1 up to sign of a and Frobenius on (a,c); for b = 0 up to a -> k t^2 a, c -> t^2 c, Frobenius
ClassOf := function( a, b, c )
    local l, t, k, f;
    l := [];
    for f in [ 1, 3 ] do for t in Filtered( AsList( F9 ), y -> not IsZero( y ) ) do for k in [ 1, -1 ] do
        if IsZero( b ) then Add( l, [ LogF( k * t^2 * a^f ), LogF( t^2 * c^f ) ] );
        else if ( t * b^f ) in [ om^0, -om^0 ] then Add( l, [ LogF( k * t^2 * a^f ), LogF( t^2 * c^f ) ] ); fi; fi;
    od; od; od;
    Sort( l ); return Concatenation( "(", l[1][1], ",", LogF( b^8 ), ",", l[1][2], ")" );
end;
