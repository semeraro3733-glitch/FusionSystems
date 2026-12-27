# consistency of the presentation of S(a,b,c) for all 8*9*9 parameter triples, and the relations for all s, t, w in GF(9)
SizeScreen( [ 4096, 24 ] ); SetPrintFormattingStatus( "*stdout*", false );
LoadPackage( "polycyclic", false );
Read( "<scratch>/fam/model.g" );
F := AsList( F9 ); U := Filtered( F, y -> not IsZero( y ) ); n := 0; bad := []; badr := [];
for a in Filtered( U, y -> ( LogFFE( y, om ) mod 4 ) = K ) do for b in F do for c in F do
    G := ModelGroup( a, b, c ); n := n + 1;
    if G = fail or Size( G ) <> 3^9 then Add( bad, [ a, b, c ] ); continue; fi;
    g := GeneratorsOfGroup( G );
    x := function( w ) local e; e := co( w ); return g[1]^e[1] * g[2]^e[2]; end; v := function( w ) local e; e := co( w ); return g[3]^e[1] * g[4]^e[2]; end;
    u := function( w ) local e; e := co( w ); return g[6]^e[1] * g[7]^e[2]; end; d := function( w ) local e; e := co( w ); return g[8]^e[1] * g[9]^e[2]; end; z := g[5];
    ok := Comm( g[1], g[2] ) = One( G ) and ForAll( [ 1 .. 7 ], i -> Comm( g[i], g[8] ) = One( G ) and Comm( g[i], g[9] ) = One( G ) ) and ForAll( [ 3, 4, 6, 7 ], i -> Comm( g[i], z ) = One( G ) and g[i]^3 = One( G ) ) and z^3 = One( G )
      and Comm( g[3], g[4] ) = One( G ) and Comm( g[6], g[7] ) = One( G )
      and ForAll( F, w -> x( w )^3 = d( c * w^3 ) and Comm( z, x( w ) ) = d( a * w^3 ) )
      and ForAll( F, s -> ForAll( F, w -> Comm( v( s ), u( w ) ) = d( s * w ) and Comm( u( s ), x( w ) ) = d( a * b * s^3 * w )
             and Comm( v( s ), x( w ) ) = u( s * w ) * z^IntFFE( Tr3( b * s^3 * w ) ) * d( s^2 * w + a * b * s^3 * w^4 - a * b^3 * s * w^6 ) ) );
    if not ok then Add( badr, [ a, b, c ] ); fi;
od; od; od;
Print( "#C exponent of a = ", K, " mod 4: ", n, " parameter triples, presentation not consistent for ", Length( bad ), ", some relation fails for ", Length( badr ), "\n" ); QUIT;
