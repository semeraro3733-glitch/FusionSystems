# check of orb58 against orbits computed in GAP, for small parents
LoadPackage( "FusionSystems", false );; LoadPackage( "anupq", false );; LoadPackage( "autpgrp", false );; Read( "gen58.g" ); Read( "weights58.g" ); Read( "orbits58.g" );
test := function( k, i, rs )
  local R, c, D, ty, orb, all, V, comps, t0, t1, x, cnt, dom, gens, o, act;
  R := G58_Setup( SmallGroup( 5^k, i ) );
  for c in G58_Classes( R, rs ) do
    D := G58_Dual( R, c[2] ); ty := G58_AllTypes( D, R.s, x -> true ); if ty = [] or Sum( ty, x -> x.number ) > 30000 then continue; fi;
    t0 := Runtime(); orb := G58_Orbits( R, D, ty ); t0 := Runtime()-t0;
    # GAP: closure of the representatives under the generators must consist of disjoint orbits of the given sizes, all invariant and admissible
    act := function( Y, g ) return TriangulizedMat( Y*g ); end;
    t1 := Runtime(); cnt := 0; dom := []; gens := Filtered( D.gens, g -> g <> g^0 ); if gens = [] then gens := [ D.A ]; fi;
    for x in orb do o := Orbit( Group( gens ), TriangulizedMat( x.Y ), act );
      if Length( o ) <> x.size then Error( "size" ); fi;
      if RankMat( x.Y*TransposedMat( R.Nm ) ) <> R.s or RankMat( Concatenation( x.Y, x.Y*D.A ) ) <> R.s then Error( "not admissible" ); fi;
      cnt := cnt+Length( o ); UniteSet( dom, o ); od;
    if Length( dom ) <> cnt then Error( "orbits not disjoint" ); fi;
    Print( k, "#", i, " r ", c[1], " comps ", List( D.comps, x -> [ x.f, x.dim, x.dimN ] ), ": ", cnt, " subspaces, ", Length( orb ), " orbits, ok (", t0, " ms, GAP ", Runtime()-t1, " ms)\n" );
  od;
end;;
for x in TESTS do test( x[1], x[2], x[3] ); od;
QUIT;
