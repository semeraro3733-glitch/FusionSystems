K := 2;
# For all parameters (a,b,c) and all (al,ga,ka,f): the elements v(al s^f), u(al ga t^f), d(al^2 ga r^f), x(ga w^f), z^ka of S(a,b,c)
# satisfy the relations of S(a',b',c') with a'^f = ka th^2 a, b'^f = ka al^4 th b, c'^f = th^2 c, th = ga/al, f in { 1, 3 }.
# (The defining relations, for s, t, w in the basis { 1, om } of GF(9); K = 0 .. 3 selects a quarter of the values of a.)
SizeScreen( [ 4096, 24 ] ); SetPrintFormattingStatus( "*stdout*", false );
LoadPackage( "polycyclic", false );
Read( "<scratch>/fam/model.g" );
F := AsList( F9 ); U := Filtered( F, y -> not IsZero( y ) ); n := 0; bad := 0; B := [ om^0, om ]; pos := y -> Position( F, y );
for a in Filtered( U, y -> ( LogFFE( y, om ) mod 4 ) = K ) do for b in F do for c in F do
    G := ModelGroup( a, b, c ); g := GeneratorsOfGroup( G ); one := One( G ); z := g[5];
    xl := List( F, w -> g[1]^co( w )[1] * g[2]^co( w )[2] ); vl := List( F, w -> g[3]^co( w )[1] * g[4]^co( w )[2] );
    ul := List( F, w -> g[6]^co( w )[1] * g[7]^co( w )[2] ); dl := List( F, w -> g[8]^co( w )[1] * g[9]^co( w )[2] );
    for f in [ 1, 3 ] do for al in U do for ga in U do for ka in [ 1, -1 ] do
        th := ga / al; a1 := ( ka * th^2 * a )^f; b1 := ( ka * al^4 * th * b )^f; c1 := ( th^2 * c )^f; n := n + 1;   # y -> y^3 is an involution on GF(9)
        x := w -> xl[ pos( ga * w^f ) ]; v := s -> vl[ pos( al * s^f ) ]; u := t -> ul[ pos( al * ga * t^f ) ]; d := r -> dl[ pos( al^2 * ga * r^f ) ]; z1 := z^ka;
        ok := x( B[1] ) * x( B[2] ) = x( B[2] ) * x( B[1] ) and ForAll( B, w -> x( w )^3 = d( c1 * w^3 ) and Comm( z1, x( w ) ) = d( a1 * w^3 )
              and Comm( z1, v( w ) ) = one and Comm( z1, u( w ) ) = one
              and ForAll( B, s -> Comm( v( s ), u( w ) ) = d( s * w ) and Comm( u( s ), x( w ) ) = d( a1 * b1 * s^3 * w )
                  and Comm( v( s ), x( w ) ) = u( s * w ) * z1^IntFFE( Tr3( b1 * s^3 * w ) ) * d( s^2 * w + a1 * b1 * s^3 * w^4 - a1 * b1^3 * s * w^6 ) ) );
        if not ok then bad := bad + 1; if bad < 4 then Print( "bad ", [ LogF( a ), LogF( b ), LogF( c ), LogF( al ), LogF( ga ), ka, f ], "\n" ); fi; fi;
    od; od; od; od;
od; od; od;
Print( "#I exponent of a = ", K, " mod 4: ", n, " cases, relations fail in ", bad, "\n" ); QUIT;
