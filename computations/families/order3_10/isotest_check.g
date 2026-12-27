# check of the formulas (1), (2), (3) of isotest.py in all 54 groups T(b1,b2,c), for all pairs of elements of a basis (bilinear maps) and for all 81 elements of W (cubes), and that
# R has exponent 3 and [R,S] <= gamma_3(S);  usage: gap -q -b -o 3g -l ";../../../gap" isotest_check.g < /dev/null > isotest_check.out
Read( "model.g" );
par := function( n ) if n = "0" then return 0*om; fi; return om^Int( n{[ 2 .. Length( n ) ]} ); end;
L := Filtered( List( SplitString( StringFile( "triples54.txt" ), "\n" ), l -> SplitString( l, " " ) ), l -> Length( l ) = 3 );
bad := 0; o := 0*om; bas := [ om^0, om ]; all := Elements( F9 );
for l in L do p := List( l, par ); b1 := p[1]; b2 := p[2]; c := p[3]; S := CallFuncList( Model10, p ); pc := Pcgs( S );
  el := function( w, s, y, t, r ) local v, k, x; v := []; for x in [ w, s, y, t, r ] do Append( v, co( x ) ); od; return PcElementByExponentsNC( pc, v ); end;   # x(w) v(s) z(y) u(t) d(r)
  beta := r -> b1*r+b2*r^3; g3 := LowerCentralSeriesOfGroup( S )[3]; if g3 <> SubgroupNC( S, pc{[ 9, 10 ]} ) then bad := bad+1; fi;
  R := SubgroupNC( S, pc{[ 5 .. 10 ]} ); if Exponent( R ) <> 3 or not IsSubset( g3, CommutatorSubgroup( R, S ) ) then bad := bad+1; fi;
  for s in all do for w in all do g := el( o, s, o, o, o )*el( w, o, o, o, o );
    if g^3 <> el( o, o, o, o, c*w^3+s^2*w+2*b1*s^3*w^4+b2*s*w^6 ) then bad := bad+1; fi;
    for s2 in bas do for w2 in [ o, om^0, om ] do h := el( o, s2, o, o, o )*el( w2, o, o, o, o );
      if not Comm( g, h )*el( o, o, beta( s^3*w2-s2^3*w ), s*w2-s2*w, o )^-1 in g3 then bad := bad+1; fi; od; od;
    for t in bas do for y in [ o, om^0, om ] do if Comm( el( o, o, y, t, o ), g ) <> el( o, o, o, o, -s*t+b1*t^3*w+y*w^3 ) then bad := bad+1; fi; od; od; od; od; od;
Print( Length( L ), " groups, errors: ", bad, "\n" ); QUIT;
