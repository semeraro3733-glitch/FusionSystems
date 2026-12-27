# T-hat = T:<f>, f: s -> s, s1 -> s1 s3, for T = 81#7, 81#8, 81#9
for tt in [ [ 7, 56 ], [ 8, 57 ], [ 9, 58 ] ] do
  T := SmallGroup( 81, tt[1] ); found := [];
  A := AutomorphismGroup( T ); I := InnerAutomorphismsAutomorphismGroup( A );
  # maximal class: G1 = the abelian maximal subgroup (C_T(T'/T'')..): all pairs (s, s1), s outside every 2-step centralizer, s1 in G1 minus Phi
  ab := Filtered( MaximalSubgroups( T ), IsAbelian ); Print( "81#", tt[1], ": abelian maximal subgroups ", List( ab, IdGroup ), "; " );
  g1 := ab[1];
  for s in T do if not s in g1 then for s1 in g1 do if not s1 in FrattiniSubgroup( T ) then
    s2 := Comm( s1, s ); s3 := Comm( s2, s );
    f := GroupHomomorphismByImages( T, T, [ s, s1 ], [ s, s1 * s3 ] );
    if f <> fail and IsBijective( f ) and Order( f ) = 3 and not f in I then
      G := SemidirectProduct( Group( f ), T ); AddSet( found, IdGroup( G ) );
    fi; fi; od; fi; od;
  Print( "T:<f> over all choices of s, s1: ", found, " (expected 243#", tt[2], ")\n" );
od;
QUIT;
