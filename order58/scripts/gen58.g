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

# representatives of the classes of cyclic subgroups of order r (a prime <> 5, or 4) of G = the model of Aut(P): these correspond to the classes
# in the image G_V in GL_d(5), as the kernel of G -> G_V is a 5-group
G58_Classes := function( R, rs )
  local G, gens, gV, vecs, act, GV, hV, res, r, Sy, reps, cl, x, y, ord, e;
  G := R.h.model; gens := GeneratorsOfGroup( G );
  gV := List( gens, g -> R.matV( R.h.from( g ) ) );
  vecs := Filtered( AsList( F5^R.d ), v -> not IsZero( v ) );
  GV := Group( List( gV, g -> PermList( List( vecs, v -> PositionSorted( vecs, v*g ) ) ) ), () );
  hV := GroupHomomorphismByImagesNC( G, GV, gens, List( gV, g -> PermList( List( vecs, v -> PositionSorted( vecs, v*g ) ) ) ) );
  R.orderGV := Size( GV ); res := [];
  if rs = fail then rs := Filtered( Set( Factors( Size( GV ) ) ), r -> r <> 5 and r > 1 ); fi;
  for r in rs do
    if Size( GV ) mod r <> 0 then continue; fi;
    Sy := SylowSubgroup( GV, Factors( r )[1] ); reps := [];
    for cl in ConjugacyClasses( Sy ) do x := Representative( cl ); if Order( x ) <> r then continue; fi;
      if not ForAny( reps, y -> IsConjugate( GV, Group( x ), Group( y ) ) ) then Add( reps, x ); fi; od;
    for x in reps do y := PreImagesRepresentative( hV, x ); ord := Order( y ); e := ord/r; while e mod r = 0 do Error( "order" ); od;
      # y has order r*5^j: the power which is trivial modulo 5^j and 1 modulo r
      y := y^ChineseRem( [ r, e ], [ 1, 0 ] ); if Order( y ) <> r then Error( "order of the lift" ); fi; Add( res, [ r, y ] ); od;
  od;
  return res;
end;;

# the homogeneous components of M^* under <y> (row vectors f, action by the inverse transpose), as rec( fac, f, dim, basis ):
# fac = irreducible factor of X^r - 1, f its degree; and the generators of H = N_G( <y> ) on M^*
G58_Dual := function( R, y )
  local G, dual, H, A, x, res, fac, b;
  G := R.h.model; H := Normalizer( G, Group( y ) );
  dual := g -> ImmutableMatrix( F5, TransposedMat( R.matM( R.h.from( g ) )^-1 ) );
  A := dual( y ); x := Indeterminate( F5, 1 ); res := [];
  for fac in Factors( x^Order( y ) - 1 ) do
    b := NullspaceMat( Value( fac, A ) );
    if Length( b ) > 0 then Add( res, rec( fac := fac, f := Degree( fac ), dim := Length( b ), basis := b, dimN := RankMat( b*TransposedMat( R.Nm ) ) ) ); fi;
  od;
  return rec( y := y, H := H, A := A, gens := List( SmallGeneratingSet( H ), dual ), comps := res );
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
