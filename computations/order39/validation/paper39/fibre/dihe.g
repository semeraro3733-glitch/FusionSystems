# Automorphisms of S(a,b,c): which 3'-automorphisms exist, and how do they act on z?  For each of the 25 classes: the triples
# (kappa, theta, f) with f in {id, Frobenius} such that (kappa theta^2 a^f, theta b^f, theta^2 c^f) = (a,b,c) (b up to sign with theta -> -theta).
Read( "<scratch>/fam/model.g" );
F := AsList( F9 ); U := Filtered( F, y -> not IsZero( y ) );
for t in [ [ 0, "inf", "inf" ], [ 1, "inf", "inf" ], [ 0, "inf", 2 ], [ 1, "inf", 3 ], [ 0, 0, 0 ], [ 2, 0, 0 ], [ 1, 0, 0 ], [ 0, 0, 1 ] ] do
    dec := function( x ) if x = "inf" then return 0 * om; else return om^x; fi; end;
    a := dec( t[1] ); b := dec( t[2] ); c := dec( t[3] ); l := [];
    for f in [ 1, 3 ] do for th in U do for k in [ 1, -1 ] do
        if k * th^2 * a^f = a and th^2 * c^f = c and ( th * b^f = b or -th * b^f = b ) then Add( l, [ k, LogF( th ), f ] ); fi;
    od; od; od;
    Print( "#A ", List( [ a, b, c ], LogF ), " ", Length( l ), " triples (kappa, theta, Frobenius power): ", l, "\n" );
od;
QUIT;
