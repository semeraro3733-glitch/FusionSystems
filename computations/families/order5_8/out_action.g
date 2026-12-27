# The linear part of Out(S_b) for b <> 0 and the count of the pairs (K,D) of the classification (theory in ../README.md).
# S/Phi(S) = { (s,w) } = GF(25)^2; an F_q-semilinear map A lifts to Aut(S_b) iff B(A(s,w);delta*t^f) = M(B(s,w;t)) for some
# M in GL_2(5), where B(s,w;t) = s*t + b*(w*t)^5 and delta = the multiplier of [v,x] = u.
# This script finds all A by brute force over GF(25) and compares with |Aut(S_b)| computed by autpgrp (iso_types.out).
F := AsList( GF( 25 ) );; z := Z( 25 );; q := 25;;
idx := function( x ) return Position( F, x ); end;
lin := function( b )
  local res, al, be, ga, ep, de, f, s, w, t, ok, M, B, x, y, bas;
  res := [];
  B := function( s, w, t ) return s*t + b*(w*t)^5; end;
  for f in [ 1, 5 ] do
   for al in F do for be in F do for ga in F do for ep in F do
    de := al*ep - be*ga;
    if IsZero( de ) then continue; fi;
    # M is determined by its values on B(s,0;1) = s : M(s^f') ... compare M( B(s,w;t) ) for (s,w,t) = (s,0,1), then test the others
    ok := true;
    # M(r) := B( A(r^f,0); de*1 ), where A(s,w) = ( al*s^f + be*w^f, ga*s^f + ep*w^f ) and u(t) -> u(de*t^f)
    M := r -> B( al*r^f, ga*r^f, de );
    for s in [ 0*z, z^0 ] do for w in [ 0*z, z^0, z ] do for t in [ z^0, z ] do
      if B( al*s^f + be*w^f, ga*s^f + ep*w^f, de*t^f ) <> M( B( s, w, t ) ) then ok := false; break; fi;
    od; if not ok then break; fi; od; if not ok then break; fi; od;
    if ok then Add( res, [ al, be, ga, ep, f ] ); fi;
   od; od; od; od;
  od;
  return res;
end;
# the group acts on the 26 points of the projective line and on the 624 non-zero vectors: permutations
vecs := Filtered( Cartesian( F, F ), v -> not ( IsZero( v[1] ) and IsZero( v[2] ) ) );;
actv := function( v, A ) return [ A[1]*v[1]^A[5] + A[2]*v[2]^A[5], A[3]*v[1]^A[5] + A[4]*v[2]^A[5] ]; end;
for bb in [ [ "1", z^0 ], [ "w", z ] ] do
  b := bb[2]; L := lin( b );
  Print( "b = ", bb[1], ": ", Length( L ), " semilinear maps, ", Number( L, A -> A[5] = 1 ), " of them linear\n" );
  G := Group( List( L, A -> PermList( List( vecs, v -> Position( vecs, actv( v, A ) ) ) ) ) );
  Print( "  group of order ", Size( G ), ", perfect residuum ", StructureDescription( PerfectResiduum( G ) ), "\n" );
  # points
  pts := Orbits( Group( PermList( List( vecs, v -> Position( vecs, [ z*v[1], z*v[2] ] ) ) ) ), [ 1 .. Length( vecs ) ] );; pts := Set( pts, Set );;
  op := Orbits( G, pts, OnSets );
  Print( "  orbits on the 26 points: ", List( op, Length ), "\n" );
  isgood := p -> ForAll( F, t -> IsZero( t ) or not IsZero( vecs[p[1]][1]*t + b*(vecs[p[1]][2]*t)^5 ) );
  Print( "  good points (t -> B(s,w;t) injective): ", Number( pts, isgood ), ", union of orbits of length ", List( Filtered( op, o -> isgood( o[1] ) ), Length ), "\n" );
  # the torus Lambda_v = < (s,w) -> (z^-1 s, z^3 w) > for the point v = <(1,0)>
  tor := PermList( List( vecs, v -> Position( vecs, [ z^-1*v[1], z^3*v[2] ] ) ) );
  if not tor in G then Error( "torus" ); fi;
  pv := Set( List( Filtered( [ 1 .. 624 ], i -> IsZero( vecs[i][2] ) ), i -> i ) );
  orb := First( op, o -> pv in o );
  lam := List( orb, p -> Group( tor ^ RepresentativeAction( G, pv, p, OnSets ) ) );;
  # is Lambda_p well defined (normalized by the stabilizer of the point)?
  Print( "  Lambda_v normal in the stabilizer of v: ", IsNormal( Stabilizer( G, pv, OnSets ), Group( tor ) ), ", |Stab(v)| = ", Size( Stabilizer( G, pv, OnSets ) ), "\n" );
  # all pairs (K, D): K a 5'-subgroup up to conjugacy, D a non-empty K-invariant set of good points with Lambda_p <= K for p in D, up to N_G(K)
  cl := Filtered( List( ConjugacyClassesSubgroups( G ), Representative ), K -> Size( K ) mod 5 <> 0 and Size( K ) mod 24 = 0 );;
  tot := 0;
  for K in cl do
    P := Filtered( [ 1 .. Length( orb ) ], i -> IsSubset( K, lam[i] ) );
    if P = [] then continue; fi;
    oK := List( Orbits( K, orb{P}, OnSets ), Set );
    Ds := Set( Filtered( Combinations( oK ), c -> c <> [] ), c -> Set( Concatenation( c ) ) );
    N := Normalizer( G, K );
    dd := Orbits( N, Ds, function( D, g ) return Set( D, p -> OnSets( p, g ) ); end );
    tot := tot + Length( dd );
    Print( "  K of order ", Size( K ), " ", IdGroup( K ), ": points with Lambda_p <= K: ", Length( P ), "; sets D up to N(K): ", List( dd, o -> Length( o[1] ) ), "\n" );
  od;
  Print( "  number of pairs (K,D) up to conjugacy: ", tot, "\n" );
od;
QUIT;
