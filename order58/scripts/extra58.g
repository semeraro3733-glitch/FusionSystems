#############################################################################
##
##  extra58.g    The 41 groups of order 5^8 which ../THEORY.md lists besides the output of enum58.g:
##               (A') 34 groups of class 3 (Proposition 3) and (B') 7 groups X R with X = 5^5 the regular module of R/C (Proposition 6).
##
##  FS58_ExtraGroups()  returns the list of the records rec( name, S ), S a pc group of order 5^8.
##
FS58_ToPc := function( G ) local P, S; P := SylowSubgroup( G, 5 ); S := Image( IsomorphismSpecialPcGroup( Image( IsomorphismPcGroup( P ) ) ) ); IsPGroup( S ); return S; end;;
# the semidirect product GF(5)^n : <mats> as a pc group: mats = commuting or not, the images of the generators of the pc group R on the rows
FS58_Semidirect := function( R, gens, mats ) local n, V, alpha; n := Length( mats[1] ); V := ElementaryAbelianGroup( 5^n );
  alpha := GroupHomomorphismByImages( R, Group( List( mats, m -> GroupHomomorphismByImages( V, V, Pcgs( V ), List( m, r -> PcElementByExponents( Pcgs( V ), List( r, IntFFE ) ) ) ) ) ), gens,
      List( mats, m -> GroupHomomorphismByImages( V, V, Pcgs( V ), List( m, r -> PcElementByExponents( Pcgs( V ), List( r, IntFFE ) ) ) ) ) );
  return FS58_ToPc( SemidirectProduct( R, alpha, V ) ); end;;
FS58_J := function( n ) local m, i; m := IdentityMat( n, GF( 5 ) ); for i in [ 1 .. n-1 ] do m[i][i+1] := One( GF( 5 ) ); od; return m; end;;
# the Sylow 5-subgroup of SL_2( GR ), GR = Z/25[w]/(w^2 - a w - b) or Z/25 (a = fail), as a permutation group on the vectors of GR^2 (generators given by 2x2-matrices over GR)
FS58_SL2 := function( a, b )
  local d, one, W, mk, I, emb, gens, el, vecs, M;
  if a = fail then
    d := 1; W := [ [ 1 ] ]; el := [ [ [ 1 ] ] ];
  else d := 2; W := [ [ 0, 1 ], [ b, a ] ]; el := [ IdentityMat( 2 ), W ]; fi;
  I := IdentityMat( d ); mk := function( p, q, r, s ) return Concatenation( List( [ 1 .. d ], i -> Concatenation( p[i], q[i] ) ), List( [ 1 .. d ], i -> Concatenation( r[i], s[i] ) ) ); end;
  gens := Concatenation( List( el, x -> mk( I, x, 0*I, I ) ), List( el, x -> mk( I, 0*I, 5*x, I ) ), List( el, x -> mk( I+5*x, 0*I, 0*I, I-5*x ) ) );
  gens := List( gens, m -> m mod 25 ); vecs := Tuples( [ 0 .. 24 ], 2*d ); if d = 2 then vecs := Set( Orbit( Group( gens*ZmodnZObj( 1, 25 ) ), [ 1, 0, 0, 0 ]*ZmodnZObj( 1, 25 ) ) ); vecs := Union( vecs, Orbit( Group( gens*ZmodnZObj( 1, 25 ) ), [ 0, 1, 0, 0 ]*ZmodnZObj( 1, 25 ) ),
      Orbit( Group( gens*ZmodnZObj( 1, 25 ) ), [ 0, 0, 1, 0 ]*ZmodnZObj( 1, 25 ) ), Orbit( Group( gens*ZmodnZObj( 1, 25 ) ), [ 0, 0, 0, 1 ]*ZmodnZObj( 1, 25 ) ) );
    else vecs := Set( vecs, v -> v*ZmodnZObj( 1, 25 ) ); fi;
  M := List( gens, m -> m*ZmodnZObj( 1, 25 ) ); return Group( List( M, m -> PermList( List( vecs, v -> PositionSorted( vecs, v*m ) ) ) ) ); end;;
FS58_ExtraGroups := function()
  local res, C5, P1, P2, i, C, P3, P4, D, e1, e2, f1, f2, T, S0, S0p, add, R, r, X, reg, c, q, ims, l, name, mats, x;
  res := []; add := function( name, G ) G := FS58_ToPc( G ); if Size( G ) <> 5^8 then Error( "order" ); fi; Add( res, rec( name := name, S := G ) ); end;
  C5 := CyclicGroup( IsPcGroup, 5 );
  # (a) 5^3:5 with J_3, (b) the Sylow 5-subgroup of PSL_2(Z/25) (isomorphic to that of SL_2(Z/25))
  P1 := FS58_Semidirect( C5, [ C5.1 ], [ FS58_J( 3 ) ] ); P2 := FS58_ToPc( FS58_SL2( fail, 0 ) ); if Size( P1 ) <> 5^4 or Size( P2 ) <> 5^4 then Error( "order 5^4" ); fi;
  for i in [ 1 .. 15 ] do C := SmallGroup( 5^4, i ); add( Concatenation( "A1.", String( i ) ), DirectProduct( P1, C ) ); add( Concatenation( "A2.", String( i ) ), DirectProduct( P2, C ) ); od;
  # (5^3+5^3):5 and the fibre product of P2 and P1 over C_5
  P3 := FS58_Semidirect( C5, [ C5.1 ], [ DirectSumMat( FS58_J( 3 ), FS58_J( 3 ) )*One( GF( 5 ) ) ] ); add( "A3", DirectProduct( P3, C5 ) );
  f1 := First( Filtered( MaximalSubgroups( P1 ), IsElementaryAbelian ), U -> Size( U ) = 125 ); f2 := First( MaximalSubgroups( P2 ), U -> IsElementaryAbelian( U ) and Size( U ) = 125 );
  e1 := First( GeneratorsOfGroup( P1 ), x -> not x in f1 ); e2 := First( GeneratorsOfGroup( P2 ), x -> not x in f2 ); D := DirectProduct( P1, P2 );
  P4 := Subgroup( D, Concatenation( List( GeneratorsOfGroup( f1 ), x -> Image( Embedding( D, 1 ), x ) ), List( GeneratorsOfGroup( f2 ), x -> Image( Embedding( D, 2 ), x ) ), [ Image( Embedding( D, 1 ), e1 )*Image( Embedding( D, 2 ), e2 ) ] ) );
  if Size( P4 ) <> 5^7 then Error( "fibre product" ); fi; add( "A4", DirectProduct( P4, C5 ) );
  # S_0: GF(25)^3 : 5^2 (adjoint module); S_0': the Sylow 5-subgroup of SL_2 over the Galois ring of order 625
  T := ElementaryAbelianGroup( 25 ); x := Z( 25 );
  mats := List( [ x^0, x ], s -> BlownUpMat( Basis( GF( 25 ) ), [ [ 1, 2*s, -s^2 ], [ 0, 1, -s ], [ 0, 0, 1 ] ]*x^0 ) ); add( "S0", FS58_Semidirect( T, [ T.1, T.2 ], mats ) );
  add( "S0'", FS58_SL2( 1, -2 ) );
  # (B')
  for l in [ [ "B1", CyclicGroup( IsPcGroup, 125 ), [ 25 ] ], [ "B2", AbelianGroup( IsPcGroup, [ 25, 5 ] ), [ 25 ] ], [ "B3", AbelianGroup( IsPcGroup, [ 25, 5 ] ), [ 5, 5 ] ], [ "B4", ElementaryAbelianGroup( 125 ), [ 5, 5 ] ],
      [ "B5", ExtraspecialGroup( 125, "+" ), [ 5, 5 ] ], [ "B6", ExtraspecialGroup( 125, "-" ), [ 25 ] ], [ "B7", ExtraspecialGroup( 125, "-" ), [ 5, 5 ] ] ] do
    R := l[2]; c := First( MaximalSubgroups( R ), U -> IsAbelian( U ) and AbelianInvariants( U ) = l[3] ); q := NaturalHomomorphismByNormalSubgroup( R, c ); r := First( Image( q ), y -> not IsOne( y ) );
    ims := List( Pcgs( R ), g -> FS58_J( 5 )^First( [ 0 .. 4 ], j -> r^j = Image( q, g ) ) ); add( l[1], FS58_Semidirect( R, AsList( Pcgs( R ) ), ims ) ); od;
  return res; end;;
