#############################################################################
##
##  identify_s0.g   The automizers in the 33 fusion systems on S_0(25), a Sylow 5-subgroup of PSp_4(25), named as in the table of
##                  writing/addendum (and as in the table for the order 3^8, see ../../order38/scripts/identify_automisers.g).
##
##  Let w = Z(25) and phi: x -> x^5.  For an essential subgroup E of F in ../../../results/5_8/S_0.g let M = Out_F(E) act on X = E/Phi(E) and D = O^{5'}(M).
##   * |X| = 5^4: D = SL_2(25) and X is its natural module.  M lies in GammaL_2(25) = SL_2(25).<delta, phi>, delta = diag(w,1), and is named by M/D, a subgroup
##     of <delta, phi> = C_24 : C_2 given up to conjugation.
##   * |X| = 5^6: D = PSL_2(25) = Omega_3(25) and X is its natural module over GF(25).  M lies in (<w> x SO_3(25)).<phi>, delta = diag(w,1,w^-1) (delta^2 is in
##     Omega_3(25)), and is named by M/D, a subgroup of <w, delta, phi> given up to conjugation.
##  The structure of X over GF(25) is found from a matrix J that commutes with D; in the second case we take a basis in which the invariant form is y^2 - 4xz.
##
##  Usage (in this directory):  gap -q -b -l ";../../../gap" identify_s0.g        (about one minute; writes data/s0_automizers.txt; not with DRY := true)
##
LoadPackage( "FusionSystems", false );  Read( "../../../results/load.g" );
F5 := GF( 5 );;  K := GF( 25 );;  w := Z( 25 );;  BK := Basis( K, [ w^0, w ] );;
# the matrices of the automorphisms (given by images of generators) on E/Phi(E)
MatsOn := function( S, e )
  local el, gens, E, hom, V, pc, bas, h;
  el := v -> PcElementByExponents( Pcgs( S ), v );  gens := List( e.gens, el );  E := Subgroup( S, gens );
  hom := NaturalHomomorphismByNormalSubgroup( E, FrattiniSubgroup( E ) );  V := Image( hom );  pc := Pcgs( V );  bas := List( pc, v -> PreImagesRepresentative( hom, v ) );
  h := List( e.auts, a -> GroupHomomorphismByImages( E, E, gens, List( a, el ) ) );
  h := Concatenation( h, List( GeneratorsOfGroup( Normalizer( S, E ) ), s -> ConjugatorAutomorphism( E, s ) ) );
  return List( h, a -> List( bas, b -> ExponentsOfPcElement( pc, Image( hom, Image( a, b ) ) )*One( F5 ) ) ); end;;
# O^{5'} of a matrix group over GF(5): the normal closure of a Sylow 5-subgroup
Res := M -> NormalClosure( M, SylowSubgroup( M, 5 ) );;
# a matrix J in the centralizer algebra of D that is a root of the minimal polynomial of w
FindJ := function( D )
  local E, f, x;
  E := MTX.BasisModuleEndomorphisms( GModuleByMats( GeneratorsOfGroup( D ), F5 ) );  f := MinimalPolynomial( F5, w );
  if Length( E ) <> 2 then Error( "endomorphisms" ); fi;
  for x in VectorSpace( F5, E ) do if IsZero( Value( f, x ) ) then return x; fi; od;
  Error( "J" ); end;;
# a basis of X over GF(25), where J acts as w; the coordinates of a vector, and the vector with given coordinates
KBasis := function( J )
  local B, W, v;
  B := [];  W := [];
  for v in IdentityMat( Length( J ), F5 ) do if W = [] or RankMat( Concatenation( W, [ v ] ) ) > Length( W ) then Add( B, v );  Append( W, [ v, v*J ] ); fi; od;
  return B; end;;
Coord := function( B, J, v )
  local c;  c := SolutionMat( Concatenation( List( B, b -> [ b, b*J ] ) ), v );  return List( [ 1 .. Length( B ) ], i -> c[2*i-1]*w^0 + c[2*i]*w ); end;;
Vec := function( B, J, c )
  local v, i, k;
  v := 0*B[1];  for i in [ 1 .. Length( B ) ] do k := Coefficients( BK, c[i] );  v := v + k[1]*B[i] + k[2]*( B[i]*J ); od;  return v; end;;
# the semilinear map m: v -> v^(phi^f) A
Semi := function( B, J, m )
  local f;
  if J*m = m*J then f := 0; elif J*m = m*J^5 then f := 1; else Error( "not semilinear" ); fi;
  return [ List( B, b -> Coord( B, J, b*m ) ), f ]; end;;
# M/D as a group of triples: [ i, j, f ] stands for w^i delta^j phi^f if |X| = 5^6, and [ i, 0, f ] for delta^i phi^f if |X| = 5^4
Mul := function( a, b ) return [ ( a[1]*5^b[3] + b[1] ) mod 24, ( a[2] + b[2] ) mod 2, ( a[3] + b[3] ) mod 2 ]; end;;
Clo := function( gens )
  local H, new, x, g, y;
  H := Set( [ [ 0, 0, 0 ] ] );  new := ShallowCopy( H );
  while new <> [] do x := Remove( new );  for g in gens do y := Mul( x, g );  if not y in H then AddSet( H, y );  Add( new, y ); fi; od; od;
  return H; end;;
Conj := function( H, k ) return Set( H, h -> Mul( Mul( [ -k mod 24, 0, 0 ], h ), [ k, 0, 0 ] ) ); end;;
Word := function( x, d2 )
  local one, s;
  one := function( n, e ) if e = 0 then return ""; elif e = 1 then return n; else return Concatenation( n, "^", String( e ) ); fi; end;
  if d2 then s := Concatenation( one( "delta", x[1] ), " ", one( "phi", x[3] ) ); else s := Concatenation( one( "w", x[1] ), " ", one( "delta", x[2] ), " ", one( "phi", x[3] ) ); fi;
  NormalizeWhitespace( s );  return s; end;;
# a name for the class of H: a shortest list of generators of a conjugate of H, the first one in a fixed order
Weight := x -> [ x[2]+x[3], x[1], x[2], x[3] ];;
ClassName := function( H, d2 )
  local best, C, els, n, G, g, s;
  best := fail;
  for C in Set( [ 0 .. 23 ], k -> Conj( H, k ) ) do
    els := Filtered( C, x -> x <> [ 0, 0, 0 ] );  SortBy( els, Weight );
    for n in [ 0 .. 3 ] do
      G := First( Combinations( [ 1 .. Length( els ) ], n ), c -> Length( Clo( els{c} ) ) = Length( C ) );
      if G <> fail then
        g := [ n, List( els{G}, Weight ), List( els{G}, x -> Word( x, d2 ) ) ];  if best = fail or g < best then best := g; fi;  break;
      fi; od; od;
  if d2 then s := "SL_2(25)"; else s := "PSL_2(25)"; fi;
  if best[1] = 0 then return s; fi;
  return Concatenation( s, ".<", JoinStringsWithSeparator( best[3], ", " ), ">" ); end;;
Sym2 := function( g ) local a, b, c, d; a := g[1][1];  b := g[1][2];  c := g[2][1];  d := g[2][2];  return [ [ a^2, 2*a*b, b^2 ], [ a*c, a*d+b*c, b*d ], [ c^2, 2*c*d, d^2 ] ]; end;;
Om := Group( List( GeneratorsOfGroup( SL( 2, 25 ) ), Sym2 ) );;  if Size( Om ) <> 7800 then Error( "Omega" ); fi;
B0 := [ [ 0, 0, -2 ], [ 0, 1, 0 ], [ -2, 0, 0 ] ]*w^0;;            # the polar form of y^2 - 4xz
if not ForAll( GeneratorsOfGroup( Om ), g -> g*B0*TransposedMat( g ) = B0 ) then Error( "form" ); fi;
Ident := function( mats )
  local M, D, J, B, n, gensD, one, X, c, F, iso, v, u, y, e, C, res, g, q, A, mu, la, s, j;
  M := Group( mats );  D := Res( M );  J := FindJ( D );  B := KBasis( J );  n := Length( B );
  if n = 2 then
    if Size( D ) <> 15600 then Error( "D" ); fi;
    res := List( mats, m -> Semi( B, J, m ) );
    return rec( order := Size( M ), name := ClassName( Clo( List( res, x -> [ LogFFE( DeterminantMat( x[1] ), w ), 0, x[2] ] ) ), true ) );
  fi;
  if n <> 3 or Size( D ) <> 7800 then Error( "D" ); fi;
  # the symmetric form F of D, and a basis of X in which it is a multiple of B0
  gensD := List( GeneratorsOfGroup( D ), g -> Semi( B, J, g )[1] );  X := [ [1,1], [1,2], [1,3], [2,2], [2,3], [3,3] ];
  one := function( t ) local m; m := NullMat( 3, 3, K );  m[t[1]][t[2]] := w^0;  m[t[2]][t[1]] := w^0;  return m; end;
  c := NullspaceMat( List( X, t -> Concatenation( List( gensD, g -> Concatenation( g*one( t )*TransposedMat( g ) - one( t ) ) ) ) ) );  if Length( c ) <> 1 then Error( "forms" ); fi;
  F := Sum( [ 1 .. 6 ], i -> c[1][i]*one( X[i] ) );
  iso := Filtered( NormedRowVectors( K^3 ), v -> IsZero( v*F*v ) );  v := iso[1];  u := First( iso, x -> not IsZero( v*F*x ) );
  y := NullspaceMat( TransposedMat( [ v*F, u*F ] ) )[1];  e := y*F*y;  u := u*( -2*e/( v*F*u ) );
  C := [ v, y, u ];  if C*F*TransposedMat( C ) <> e*B0 then Error( "basis" ); fi;
  B := List( C, x -> Vec( B, J, x ) );  res := [];
  for g in mats do
    q := Semi( B, J, g );  A := q[1];  mu := ( A*B0*TransposedMat( A ) )[2][2];  if A*B0*TransposedMat( A ) <> mu*B0 then Error( "similitude" ); fi;
    la := DeterminantMat( A )/mu;  s := A/la;  if DeterminantMat( s ) <> w^0 or s*B0*TransposedMat( s ) <> B0 then Error( "SO" ); fi;
    if s in Om then j := 0; else j := 1; fi;  Add( res, [ LogFFE( la, w ), j, q[2] ] );
  od;
  return rec( order := Size( M ), name := ClassName( Clo( res ), false ) ); end;;
if not IsBound( DRY ) then DRY := false; fi;  if not IsBound( RANGE ) then RANGE := [ 1 .. 33 ]; fi;
Run := function()
  local r, out, j, e, E1, L, x, t, d, l;
  r := FusionResults( "5_8", "S_0" );  out := "data/s0_automizers.txt";  if not DRY then out := OutputTextFile( out, false );  SetPrintFormattingStatus( out, false ); fi;
  SetPrintFormattingStatus( "*stdout*", false );
  for j in RANGE do
    L := [];
    for e in r.data[j].ess do
      E1 := Subgroup( r.group, List( e.gens, v -> PcElementByExponents( Pcgs( r.group ), v ) ) );  x := Ident( MatsOn( r.group, e ) );
      if Size( E1 ) = 5^4 then t := "V"; elif IsAbelian( E1 ) then t := "E_2"; else t := "E_1"; fi;
      Add( L, Concatenation( t, " ", String( x.order ), " ", x.name ) );
    od;
    d := r.descriptions[j];  d := d{[ 1 .. PositionSublist( d, ";" )-1 ]};
    l := Concatenation( String( j ), ";", d, ";", JoinStringsWithSeparator( L, ";" ), "\n" );  Print( l );  if not DRY then WriteAll( out, l ); fi;
  od;
  if not DRY then CloseStream( out ); fi;  Print( "RESULT ", Length( RANGE ), " systems\n" ); end;;
Run();
QUIT_GAP();
