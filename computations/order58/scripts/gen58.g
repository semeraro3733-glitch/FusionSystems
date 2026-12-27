#############################################################################
##
##  gen58.g    The groups S of order 5^8 with a given parent P = S/K, K the last term of the lower exponent-5 central series, which
##             have an automorphism inducing a given element al of 5'-order on P.
##
##  S = P^*/U with P^* the 5-covering group, M the multiplicator, N <= M the nucleus, U < M of index 5^s, s = 8-k, |P| = 5^k, U+N = M.
##  Two subspaces U give isomorphic groups iff they are conjugate under Aut(P).  S has an automorphism inducing al on P iff U is
##  invariant under the action of al on M.  So the isomorphism classes of pairs (S, class of al) are the orbits of
##  C = N_Aut(P)( <al> ) on the al-invariant U.  A subspace U is given by the dual subspace Y = U^0 <= M^* of dimension s; U+N = M
##  iff no non-zero f in Y vanishes on N.
##
F5 := GF(5);; o5 := One( F5 );;

G58_Setup := function( P0 )
  local R, C, k, pc, mg, N, hom, pcP, gC;
  C := PqPCover( P0 ); k := Length( Pcgs( P0 ) ); pc := Pcgs( C ); mg := pc{[ k+1 .. Length( pc ) ]};
  R := rec( C := C, k := k, s := 8-k, pc := pc, mg := mg, m := Length( mg ), c := PClassPGroup( P0 ), d := RankPGroup( P0 ), class := NilpotencyClassOfGroup( P0 ) );
  N := PCentralSeries( C, 5 )[ R.c+1 ];
  R.Nm := List( Pcgs( N ), g -> ExponentsOfPcElement( pc, g ){[ k+1 .. Length( pc ) ]}*o5 ); R.n := Length( R.Nm );
  if R.n < R.s then return R; fi;
  R.M := SubgroupNC( C, mg ); hom := NaturalHomomorphismByNormalSubgroupNC( C, R.M ); R.hom := hom; R.P := Image( hom ); pcP := Pcgs( R.P );
  R.h := FS_AutHandle( R.P ); gC := pc{[ 1 .. R.d ]};
  # the action of a in Aut(P) on M (row vectors) and on V = P/Phi(P)
  R.matM := function( a ) local im, f; im := List( gC, g -> PreImagesRepresentative( hom, ImagesRepresentative( a, ImagesRepresentative( hom, g ) ) ) );
     f := GroupHomomorphismByImagesNC( C, C, gC, im ); return ImmutableMatrix( F5, List( mg, g -> ExponentsOfPcElement( pc, ImagesRepresentative( f, g ) ){[ k+1 .. Length( pc ) ]}*o5 ) ); end;
  R.matV := function( a ) return ImmutableMatrix( F5, List( [ 1 .. R.d ], i -> ExponentsOfPcElement( pcP, ImagesRepresentative( a, ImagesRepresentative( hom, gC[i] ) ) ){[ 1 .. R.d ]}*o5 ) ); end;
  return R;
end;;

# G_V = the image of Aut(P) in GL(V), given as permutation group GV on the non-zero vectors vecs of V = GF(5)^d, with the matrices gV of its generators.
# Representatives of the classes of cyclic subgroups of order r (a prime <> 5, or 4) of G_V, as list of [ r, x ].  Every such subgroup is conjugate to
# one in the Sylow subgroup Sy; <x> and <y> are conjugate iff x is conjugate to a generator of <y>; conjugacy is tested only if the matrices on V have
# the same rank invariants.  rs = fail: all primes r <> 5.
G58_ClassesGV := function( GV, gV, vecs, d, rs )
  local res, r, Sy, reps, cl, x, y, toM, inv, iv, cy, new, ser, bas, b, pos, iso, full;
  toM := function( x ) return ImmutableMatrix( F5, List( IdentityMat( d, F5 ), v -> vecs[ PositionSorted( vecs, v )^x ] ) ); end;
  # the invariants of <x>: for the generators x^j the ranks of x^j-z on the factors of a composition series of V under G_V
  ser := Concatenation( [ [] ], Filtered( MTX.BasesCompositionSeries( GModuleByMats( gV, d, F5 ) ), b -> Length( b ) > 0 ) ); bas := [];
  for b in ser do for x in b do if RankMat( Concatenation( bas, [ x ] ) ) > Length( bas ) then Add( bas, x ); fi; od; od;
  pos := List( [ 2 .. Length( ser ) ], i -> [ Length( ser[i-1] )+1 .. Length( ser[i] ) ] );
  inv := function( x, r ) local A; A := bas*toM( x )*bas^-1; return SortedList( List( Filtered( [ 1 .. r-1 ], j -> Gcd( j, r ) = 1 ), j -> List( Filtered( Elements( F5 ), z -> not IsZero( z ) ), z -> List( pos, p -> RankMat( ( A^j-z*A^0 ){p}{p} ) ) ) ) ); end;
  res := []; if rs = fail then rs := Filtered( Set( Factors( Size( GV ) ) ), r -> r <> 5 and r > 1 ); fi;
  for r in rs do
    if Size( GV ) mod r <> 0 then continue; fi;
    Sy := SylowSubgroup( GV, Factors( r )[1] ); reps := []; iso := IsomorphismPcGroup( Sy );
    # if G_V induces the full product of the groups GL( factor ) and r divides 4, then two elements of order r are conjugate iff they have the same
    # eigenvalues on every factor (modulo the normal 5-subgroup, and then by the conjugacy of the complements)
    full := 4 mod r = 0 and Size( GV ) = 5^Length( Filtered( Factors( Size( GV ) ), q -> q = 5 ) )*Product( pos, p -> Size( GL( Length( p ), 5 ) )/5^( Length( p )*( Length( p )-1 )/2 ) );
    for cl in ConjugacyClasses( Image( iso ) ) do if Order( Representative( cl ) ) <> r then continue; fi; x := PreImagesRepresentative( iso, Representative( cl ) );
      iv := inv( x, r ); cy := List( Filtered( [ 1 .. r-1 ], j -> Gcd( j, r ) = 1 ), j -> x^j );
      new := ForAll( reps, y -> y[2] <> iv or ( not full and ForAll( cy, z -> not IsConjugate( GV, z, y[1] ) ) ) );
      if new then Add( reps, [ x, iv ] ); fi; od;
    for x in reps do Add( res, [ r, x[1] ] ); od;
  od;
  return res;
end;;
# the classes in the model G of Aut(P); as the kernel of G -> G_V is a 5-group, they correspond to the classes in G_V
G58_Classes := function( R, rs )
  local G, gens, gV, vecs, GV, hV, mats, x, y, ord, e, r, res;
  G := R.h.model; gens := GeneratorsOfGroup( G ); gV := List( gens, g -> R.matV( R.h.from( g ) ) );
  vecs := Filtered( AsList( F5^R.d ), v -> not IsZero( v ) ); mats := List( gV, g -> PermList( List( vecs, v -> PositionSorted( vecs, v*g ) ) ) );
  GV := Group( mats, () ); hV := GroupHomomorphismByImagesNC( G, GV, gens, mats ); R.orderGV := Size( GV ); res := [];
  for x in G58_ClassesGV( GV, gV, vecs, R.d, rs ) do r := x[1]; y := PreImagesRepresentative( hV, x[2] ); ord := Order( y ); e := ord/r; if e mod r = 0 then Error( "order" ); fi;
    # y has order r*5^j: the power which is trivial modulo 5^j and 1 modulo r
    y := y^ChineseRem( [ r, e ], [ 1, 0 ] ); if Order( y ) <> r then Error( "order of the lift" ); fi; Add( res, [ r, y ] ); od;
  return res;
end;;

# the homogeneous components of M^* under <y> (row vectors f, action by the inverse transpose), as rec( fac, f, dim, basis ):
# fac = irreducible factor of X^r - 1, f its degree; and the generators of H = N_G( <y> ) on M^*
G58_Comps := function( R, A, r ) local x, res, fac, b; x := Indeterminate( F5, 1 ); res := [];
  for fac in Factors( x^r - 1 ) do b := NullspaceMat( Value( fac, A ) );
    if Length( b ) > 0 then Add( res, rec( fac := fac, f := Degree( fac ), dim := Length( b ), basis := b, dimN := RankMat( b*TransposedMat( R.Nm ) ) ) ); fi; od;
  return res; end;;
# N_G( <y> ) by the centralizer and conjugacy tests for the powers (the backtrack search of Normalizer sometimes does not finish)
G58_CyclicNormalizer := function( G, y ) local r, C, gens, j, x; r := Order( y ); C := Centralizer( G, y ); gens := ShallowCopy( GeneratorsOfGroup( C ) );
  for j in Filtered( [ 2 .. r-1 ], j -> Gcd( j, r ) = 1 ) do x := RepresentativeAction( G, y, y^j ); if x <> fail then Add( gens, x ); fi; od; return SubgroupNC( G, gens ); end;;
# A permutation group of smaller degree with the action of Aut(P) on V and on M: the kernel of Aut(P) -> GL(V) x GL(M) is a 5-group, so the
# image of N_Aut(P)( <y> ) is the normalizer of the image of <y> (Frattini argument), and only the action on M is used for the orbits.
# The points are orbits of vectors of V and of M (or M^*) which span these spaces.  R.sm = rec( G, perm, dual ): perm( a ) = the permutation of
# the automorphism a, dual( x ) = the matrix of the permutation x on M^*.  fail if the orbits are too large (bound BD).
G58_SmallModel := function( R, BD )
  local G, as, mV, mM, mD, part, opts, best, x, a, ptsV, pts, n1, perms, onM, b, Gs;
  as := List( GeneratorsOfGroup( R.h.model ), R.h.from ); mV := List( as, R.matV ); mM := List( as, R.matM ); mD := List( mM, A -> ImmutableMatrix( F5, TransposedMat( A^-1 ) ) );
  # orbits of vectors under the matrices, spanning the space, as small as possible: rec( pts (sorted), basis ) or fail
  part := function( mats, n, bound ) local cand, orbs, v, orb, i, j, w, seen, tot, sp, res, k, bd, big;
    cand := List( IdentityMat( n, F5 ), ShallowCopy ); if n > 1 then Append( cand, List( [ 1 .. 12 ], i -> List( [ 1 .. n ], j -> Random( F5 ) ) ) ); fi;
    cand := List( Filtered( cand, v -> not IsZero( v ) ), v -> ImmutableVector( F5, v ) ); orbs := [];
    # complete orbits of length at most bd, for increasing bounds bd, until they span the space
    for bd in Set( List( [ 200, 1000, 5000, bound ], x -> Minimum( x, bound ) ) ) do big := [];
      for v in cand do if ForAny( orbs, o -> v in o ) then continue; fi;
        orb := [ v ]; seen := NewDictionary( v, false, F5^n ); AddDictionary( seen, v ); i := 1;
        while i <= Length( orb ) and Length( orb ) <= bd do for j in mats do w := orb[i]*j; if not KnowsDictionary( seen, w ) then AddDictionary( seen, w ); Add( orb, w ); fi; od; i := i+1; od;
        if Length( orb ) <= bd then Add( orbs, Set( orb ) ); else Add( big, v ); fi; od;
      cand := big; SortBy( orbs, Length ); sp := []; res := []; tot := 0;
      for orb in orbs do k := Length( sp ); for w in orb do if Length( sp ) = n then break; fi; if RankMat( Concatenation( sp, [ w ] ) ) > Length( sp ) then Add( sp, w ); fi; od;
        if Length( sp ) > k then Append( res, orb ); tot := tot+Length( orb ); fi; if Length( sp ) = n then break; fi; od;
      if Length( sp ) = n then return rec( pts := Set( res ), basis := ImmutableMatrix( F5, sp ) ); fi; od;
    return fail; end;
  ptsV := part( mV, R.d, 5^R.d ); a := part( mM, R.m, BD ); if a = fail then x := BD; else x := Length( a.pts ); fi; b := part( mD, R.m, x );
  if a = fail and b = fail then return fail; fi; onM := b = fail; if onM then pts := a; else pts := b; fi;
  n1 := Length( ptsV.pts );
  R.sm := rec( perm := function( a ) local A, B; A := R.matV( a ); B := R.matM( a ); if not onM then B := ImmutableMatrix( F5, TransposedMat( B^-1 ) ); fi;
     return PermList( Concatenation( List( ptsV.pts, v -> PositionSorted( ptsV.pts, v*A ) ), List( pts.pts, v -> n1+PositionSorted( pts.pts, v*B ) ) ) ); end,
     dual := function( x ) local B; B := ImmutableMatrix( F5, pts.basis^-1*List( pts.basis, v -> pts.pts[ ( n1+PositionSorted( pts.pts, v ) )^x-n1 ] ) ); if onM then return ImmutableMatrix( F5, TransposedMat( B^-1 ) ); fi; return B; end );
  R.sm.G := Group( List( as, R.sm.perm ), () ); R.sm.degree := n1+Length( pts.pts ); return R.sm;
end;;
if not IsBound( G58_SMALLDEG ) then G58_SMALLDEG := 4000; fi;
G58_Dual := function( R, y )
  local G, dual, H, A, x, gens;
  G := R.h.model; dual := g -> ImmutableMatrix( F5, TransposedMat( R.matM( R.h.from( g ) )^-1 ) );
  if IsPermGroup( G ) and LargestMovedPoint( G ) > G58_SMALLDEG and not IsBound( R.sm ) then x := G58_SmallModel( R, 40000 ); if x = fail or x.degree > LargestMovedPoint( G )/2 then R.sm := fail; fi; fi;
  if IsBound( R.sm ) and R.sm <> fail then H := G58_CyclicNormalizer( R.sm.G, R.sm.perm( R.h.from( y ) ) ); gens := List( SmallGeneratingSet( H ), R.sm.dual );
  else H := G58_CyclicNormalizer( G, y ); gens := List( SmallGeneratingSet( H ), dual ); fi;
  A := dual( y ); return rec( y := y, H := H, A := A, gens := gens, comps := G58_Comps( R, A, Order( y ) ) );
end;;

# the number of invariant Y of dimension s with Y cap N^0 = 0
G58_Gbin := function( n, k, q ) local r, i; if k < 0 or k > n then return 0; fi; r := 1; for i in [ 0 .. k-1 ] do r := r*( q^(n-i)-1 )/( q^(i+1)-1 ); od; return r; end;;
G58_Count := function( D, s )
  local rec1;
  rec1 := function( j, s ) local c, q, e, en, tot, i;
    if j > Length( D.comps ) then if s = 0 then return 1; else return 0; fi; fi;
    c := D.comps[j]; q := 5^c.f; e := c.dim/c.f; en := c.dimN/c.f; tot := 0;
    for i in [ 0 .. QuoInt( s, c.f ) ] do tot := tot + G58_Gbin( en, i, q )*q^( i*(e-en) )*rec1( j+1, s-i*c.f ); od;
    return tot; end;
  return rec1( 1, s );
end;;
