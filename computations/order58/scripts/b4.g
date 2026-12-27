#############################################################################
##
##  b4.g   The saturated fusion systems F with O_5(F) = 1, O^5(F) = F on S = (C_5 wr C_5) x C_5^2 (order 5^8).  THEORY.md, Section 11.
##
##  S = A:<x> with A = GF(5)^7 elementary abelian, x = the permutation (1,2,3,4,5) of the coordinates.  By Craven, Oliver, Semeraro (arXiv:1606.05133), Lemmas 2.2-2.7 and
##  the proof of Theorem 2.8, the systems correspond to the pairs (G, P): G = Aut_F(A) <= GL_7(5) up to conjugacy, with Aut_S(A) = <x> a Sylow 5-subgroup, not normal, and
##  P = H_0 = Z<x> or P = B_0 = Z_2<x> the second class of essential subgroups, such that G^v = { g in N_G(<x>) : [Z,g] <= Z_0 } has mu(G^v) >= Delta_t,
##  t = -1 for H_0 and t = 0 for B_0, where mu(g) = (r,s), x^g = x^r, z^g = s z for z in Z_0, Delta_t = { (r,r^t) }.
##  L = O^{5'}(G) is one of the four groups A_8, Sp_6(2), 2^6:A_7, 4^6:A_7 (THEORY.md), and G/L is a subgroup of N/L, N = N_GL(L), which is abelian.
##
##  B4_List()        the groups G with the admissible types of P
##  B4_System( G, type )   the fusion system in the package;   B4_Check() tests all of them: saturated, O_5(F) = 1, O^5(F) = F
##  usage (in this directory):  gap -q -b -o 6g -l ";../../../gap" -c 'B4_RUN := true;' b4.g < /dev/null
##
if not IsBound( FS76_P ) then FS76_P := 5; FS76_N := 8; fi;
Read( "stage2_58.g" ); SetPrintFormattingStatus( "*stdout*", false );
B4_F := GF( 5 ); B4_n := 7; B4_one := One( B4_F );
B4_Perm := pi -> PermutationMat( pi, 7, B4_F );
B4_Diag := l -> DiagonalMat( List( l, a -> a*B4_one ) );
B4_x := B4_Perm( (1,2,3,4,5) );
B4_Rk := M -> RankMat( List( M, v -> List( v ) ) );   # (the rows can have different representations)

# the four groups L (generators) and generators of N modulo L with names
B4_Types := function()
  local perm, alt7, d1, d2, t, res, B, W, refl, gens, V, br, act, s, a8, s8t, i, j, e, conv, M, r, w, x, h, F, lam, rts, L, sc, sp;
  F := B4_F; sc := B4_Diag( [ 2, 2, 2, 2, 2, 2, 2 ] ); res := [];
  alt7 := List( [ (1,2,3,4,5), (5,6,7) ], B4_Perm ); t := B4_Perm( (1,2,3,4) );
  Add( res, rec( name := "4^6:A7", L := Concatenation( alt7, [ B4_Diag( [ 2, 3, 1, 1, 1, 1, 1 ] ) ] ), N := [ [ "nu", B4_Diag( [ 1, 1, 1, 1, 1, 1, 2 ] ) ], [ "sgn", t ] ] ) );
  Add( res, rec( name := "2^6:A7", L := Concatenation( alt7, [ B4_Diag( [ 4, 4, 1, 1, 1, 1, 1 ] ) ] ), N := [ [ "scalar", sc ], [ "sgn", t ] ] ) );
  # A_8 on the vectors with sum 0 in F^8, basis b_1..b_7 adapted: the module is isomorphic to F^8/<(1,..,1)>, with basis the images of e_1, .., e_7 (e_8 = -(e_1+..+e_7))
  act := function( pi ) local m, i, j; m := NullMat( 7, 7, F ); for i in [ 1 .. 7 ] do j := i^pi; if j <= 7 then m[i][j] := One( F ); else m[i] := List( [ 1 .. 7 ], k -> -One( F ) ); fi; od; return m; end;
  Add( res, rec( name := "A8", L := List( [ (1,2,3,4,5), (4,5,6), (6,7,8) ], act ), N := [ [ "scalar", sc ], [ "sgn", act( (1,2,3,4) ) ] ] ) );
  # Sp_6(2) = W(E_7)^+ : reflections in the roots of E_7 (the A_7-roots e_i - e_j and the vectors with four entries 1/2 and four entries -1/2) on the vectors with sum 0 in F^8;
  # here on the dual F^8/<1>: the reflections are v -> v - (v,r) r with r of norm 2, computed on F^8 and projected
  r := List( [ 1, 1, 1, 1, -1, -1, -1, -1 ], a -> a*(2*B4_one)^-1 );
  M := List( [ 1 .. 7 ], function( i ) local v, k, c; v := List( [ 1 .. 8 ], k -> 0*B4_one ); v[i] := B4_one; c := v*r; v := v - c*r; return List( [ 1 .. 7 ], k -> v[k] - v[8] ); end );
  Add( res, rec( name := "Sp6(2)", L := Concatenation( List( [ (1,2,3,4,5), (4,5,6), (6,7,8) ], act ), [ M * act( (1,2) ) ] ), N := [ [ "scalar", sc ] ] ) );
  return res;
end;
# mu and the action on Z/Z_0 for g in N_GL(<x>)
B4_Mu := function( g ) local xg, r, Z, z0, s, q; xg := B4_x^g; r := First( [ 1 .. 4 ], k -> xg = B4_x^k ); if r = fail then return fail; fi;
  Z := NullspaceMat( B4_x - One( B4_x ) ); z0 := BaseMat( ( B4_x - One( B4_x ) )^4 )[1]; s := First( [ 1 .. 4 ], k -> z0*g = k*z0 );
  q := ForAll( Z, z -> B4_Rk( [ z0, z*g - z ] ) <= 1 ); return [ r, s, q ]; end;
B4_List := function()
  local res, T, L, N, hom, NL, U, G, ty, P, nx, cond, el, m, gens, iso;
  res := [];
  for T in B4_Types() do
    # conjugate so that the element (1,2,3,4,5) of L is B4_x : all four groups contain it (or act( (1,2,3,4,5) )) as first generator
    if T.L[1] <> B4_x then m := B4_Conj( T.L[1], B4_x ); T.L := List( T.L, g -> g^m ); T.N := List( T.N, a -> [ a[1], a[2]^m ] ); fi;
    L := Group( T.L ); N := Group( Concatenation( T.L, List( T.N, a -> a[2] ) ) );
    iso := IsomorphismPermGroup( N ); P := Image( iso ); hom := NaturalHomomorphismByNormalSubgroup( P, Image( iso, L ) ); NL := Image( hom );
    Print( "# L = ", T.name, ": |L| = ", Size( L ), ", N/L = ", AbelianInvariants( NL ), " of order ", Size( NL ), "\n" );
    if not IsAbelian( NL ) then Error( "N/L not abelian" ); fi;
    for U in AllSubgroups( NL ) do
      G := PreImage( hom, U ); nx := Normalizer( G, Group( Image( iso, B4_x ) ) );
      el := List( Elements( nx ), g -> B4_Mu( PreImagesRepresentative( iso, g ) ) ); el := Set( Filtered( el, a -> a[3] ), a -> a{[ 1, 2 ]} );
      ty := []; if ForAll( [ 1 .. 4 ], r -> [ r, (1/r) mod 5 ] in el ) then Add( ty, "H" ); fi; if ForAll( [ 1 .. 4 ], r -> [ r, 1 ] in el ) then Add( ty, "B" ); fi;
      Print( "#   |G/L| = ", Size( U ), " ", AbelianInvariants( U ), ", |G| = ", Size( G ), ", mu( G^v ) = ", el, ": ", ty, "\n" );
      if ty <> [] then gens := SmallGeneratingSet( G ); Add( res, rec( L := T.name, index := Size( U ), order := Size( G ), gens := List( gens, g -> PreImagesRepresentative( iso, g ) ), nx := List( SmallGeneratingSet( nx ), g -> PreImagesRepresentative( iso, g ) ), types := ty ) ); fi;
    od;
  od;
  return res;
end;
B4_S1 := function( type ) if type = "H" then return 3; else return 1; fi; end;
# a matrix m with a^m = b, for a, b of order 5 with the same Jordan form
B4_Conj := function( a, b ) local J, f; f := function( g ) local n, v, w, k, B, c, i; n := g - One( g ); v := First( IdentityMat( 7, B4_F ), u -> not IsZero( u*n^4 ) ); B := List( [ 0 .. 4 ], i -> v*n^i ); c := NullspaceMat( n ); for w in c do if B4_Rk( Concatenation( B, [ w ] ) ) > Length( B ) then Add( B, w ); fi; od; return B; end;
  J := f( a )^-1 * f( b ); if a^J <> b then Error( "conjugation" ); fi; return J; end;

# the fusion system with Aut_F(A) = <gens> and the second class of type "H" or "B"
B4_System := function( r, type )
  local S, pc, f, A, el, mat, autA, lift, autS, P, x, Z, z0, W, zs, al, gP, K, k1, k2, g, mu, resP, U, v, e, rest, c, Fs, i;
  # S = A:<x>: pc group with pcgs [ x, a_1, .., a_7 ]
  if not IsBound( B4_S ) then
    f := FreeGroup( 8 ); g := GeneratorsOfGroup( f );
    e := List( g, y -> y^5 );
    for i in [ 1 .. 7 ] do c := B4_x[i]; Add( e, g[i+1]^g[1] * Product( [ 1 .. 7 ], k -> g[k+1]^IntFFE( c[k] ) )^-1 ); od;
    for i in [ 2 .. 8 ] do for k1 in [ 2 .. i-1 ] do Add( e, Comm( g[i], g[k1] ) ); od; od;
    B4_S := PcGroupFpGroup( f/e );
  fi;
  S := B4_S; IsPGroup( S ); pc := AsList( Pcgs( S ) ); if Length( pc ) <> 8 then Error( "pcgs" ); fi; x := S.1; A := SubgroupNC( S, List( [ 2 .. 8 ], i -> S.(i) ) );
  el := v -> Product( [ 1 .. 7 ], k -> S.(k+1)^IntFFE( v[k] ) );
  autA := m -> GroupHomomorphismByImagesNC( A, A, List( [ 1 .. 7 ], i -> S.(i+1) ), List( [ 1 .. 7 ], i -> el( m[i] ) ) );
  lift := function( m ) local mu; mu := B4_Mu( m ); return GroupHomomorphismByImagesNC( S, S, Concatenation( [ x ], List( [ 1 .. 7 ], i -> S.(i+1) ) ), Concatenation( [ x^mu[1] ], List( [ 1 .. 7 ], i -> el( m[i] ) ) ) ); end;
  autS := List( r.nx, lift );
  Z := NullspaceMat( B4_x - One( B4_x ) ); z0 := BaseMat( ( B4_x - One( B4_x ) )^4 )[1];
  # an element al of N_G(<x>) with trivial action on Z/Z_0 and mu = (2, 2^t)
  al := First( List( Elements( Group( List( r.nx, m -> ImmutableMatrix( B4_F, m ) ) ) ) ), m -> B4_Mu( m ) = [ 2, B4_S1( type ), true ] and Order( m ) mod 5 <> 0 );
  if al = fail then Error( "no element alpha" ); fi;
  if type = "H" then
    # P = Z<x> = Z* x <z0,x>, Z* = C_Z(al);  SL_2(5) acts on <z0,x>
    zs := Filtered( BaseMat( SumIntersectionMat( Z, NullspaceMat( al - One( al ) ) )[2] ), v -> not IsZero( v ) ); if Length( zs ) <> 2 then Error( "Z*" ); fi;
    gP := Concatenation( [ x, el( z0 ) ], List( zs, el ) ); P := SubgroupNC( S, gP );
    k1 := GroupHomomorphismByImagesNC( P, P, gP, Concatenation( [ x*el( z0 ), el( z0 ) ], List( zs, el ) ) ); k2 := GroupHomomorphismByImagesNC( P, P, gP, Concatenation( [ x, el( z0 )*x ], List( zs, el ) ) );
  else
    # P = Z_2<x> = Z P*, P* = <w,x> extraspecial, w in Z_2 cap S', normalized by al;  SL_2(5) acts on P* and centralizes Z
    W := BaseMat( ( B4_x - One( B4_x ) )^3 ); v := First( W, u -> B4_Rk( [ z0, u ] ) = 2 );
    # an eigenvector of al in W outside Z_0
    v := First( List( [ 0 .. 4 ], c -> v + c*z0 ), u -> B4_Rk( [ u, u*al ] ) = 1 ); if v = fail then Error( "w" ); fi;
    zs := Filtered( Z, u -> B4_Rk( [ z0, u ] ) = 2 ); zs := Filtered( Combinations( zs, 2 ), c -> B4_Rk( Concatenation( [ z0 ], c ) ) = 3 )[1];
    gP := Concatenation( [ x, el( v ), el( z0 ) ], List( zs, el ) ); P := SubgroupNC( S, gP );
    k1 := GroupHomomorphismByImages( P, P, gP, Concatenation( [ x*el( v ), el( v ), el( z0 ) ], List( zs, el ) ) ); k2 := GroupHomomorphismByImages( P, P, gP, Concatenation( [ x, el( v )*x, el( z0 ) ], List( zs, el ) ) );
    if k1 = fail or k2 = fail then Error( "SL_2(5)" ); fi;
  fi;
  # the restrictions to P of the automorphisms of S in Aut_F(S) which normalize P (after a conjugation)
  rest := []; for g in autS do c := RepresentativeAction( S, ImagesSet( g, P ), P ); if c = fail then Error( "the class of P is not invariant" ); fi; g := g * InnerAutomorphism( S, c ); Add( rest, GroupHomomorphismByImagesNC( P, P, gP, List( gP, y -> ImagesRepresentative( g, y ) ) ) ); od;
  return FusionSystem( S, autS, [ A, P ], [ List( r.gens, autA ), Concatenation( [ k1, k2 ], rest ) ] );
end;
B4_Check := function()
  local L, r, ty, F, t, n, s; L := B4_List(); n := 0;
  Print( "# ", Sum( L, r -> Length( r.types ) ), " pairs (G, type)\n" );
  for r in L do for ty in r.types do t := Runtime(); F := B4_System( r, ty ); s := [ IsSaturated( F ), IsOpFTrivial( F ), IsPPerfectFusionSystem( F ) ]; if s = [ true, true, true ] then n := n+1; fi;
    Print( "SYSTEM L = ", r.L, ", |G/L| = ", r.index, ", |G| = ", r.order, ", second class ", ty, "_0: saturated, O_5 = 1, O^5(F) = F: ", s, ", |Out_F(S)| = ", OutFSOrder( F ), " (", Runtime()-t, " ms)\n" ); od; od;
  Print( "TOTAL: ", n, " systems on (5 wr 5) x 5^2\n" ); return n; end;
if IsBound( B4_RUN ) then B4_Check(); fi;
