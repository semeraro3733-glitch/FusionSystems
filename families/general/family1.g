#############################################################################
##
##  family1.g    The groups S(b,e,c) of order q^(p+1) |Y|, q = p^a, p odd, and their torus.
##
##  b, e, c in GF(q), (b,e) <> (0,0); rho(t) is the p-th root of t; Y = { b rho^2(r) - e rho(r) : r in GF(q) }, an additive subgroup of order q or q/p.
##  Generators x_p(w), v(s), z(y) (y in Y), x_i(t) (1 <= i <= p-1), additive in s, t, y;  A = < z(y), x_i(t) > is elementary abelian,
##     x_i(t)^v(s)       = prod_{j < i} x_{i-j}( (-1)^j s^j t / j! ),                                                    ( [ v(s), x_{i+1}(t) ] = x_i(st) in the Lie algebra )
##     v(s)^x_p(w)       = v(s) z( beta(s^p w) ) prod_{j=0..p-2} x_{p-1-j}( (-1)^j s^(j+1) w / (j+1)! ) x_1( Q(s,w) ),    beta(r) = b rho^2(r) - e rho(r),
##     z(y)^x_p(w)       = z(y) x_1( y rho(w) ),     x_{p-1}(t)^x_p(w) = x_{p-1}(t) x_1( b rho(t) rho^2(w) ),
##     Q(s,w)            = b rho(s) rho(w) rho^2(w) - (e/2) s rho(w)^2,        x_p(w)^p = x_1( c rho(w) ) for the elements w of the chosen basis,
##  all other pairs of generators commute.
##  E = < v(s), x_1(r), z(y) >,  lambda_k : v(s) -> v(k^-1 s), x_i(t) -> x_i(k^i t) (1 <= i <= p), z(y) -> z(y).
##
##  FF1_Check( p, a, b, e, c ) checks: the presentation is consistent; order and class; C_S(E) = E; N_S(E) = E < x_2(t) >, |N_S(E):E| = q; lambda_k is an automorphism of S.
##
LoadPackage( "polycyclic", false );;
FF1_Model := function( p, a, b, e, c )
  local F, B, q, rho, rho2, beta, Q, vY, bY, dy, yv, n, pos, co, co_y, W, coll, i, j, k, l, w, s, t, G, V;
  q := p^a; F := GF( q ); B := Basis( F, List( [ 0 .. a-1 ], i -> Z( q )^i ) ); rho := t -> t^( p^( a-1 ) ); rho2 := t -> rho( rho( t ) );
  beta := r -> b*rho2( r )-e*rho( r ); Q := function( s, w ) return b*rho( s )*rho( w )*rho2( w )-e/2*s*rho( w )^2; end;
  co := t -> Coefficients( B, t ); bY := Filtered( TriangulizedMat( List( B, r -> co( beta( r ) ) ) ), v -> not IsZero( v ) ); dy := Length( bY );
  V := VectorSpace( GF( p ), bY ); yv := List( bY, v -> v*BasisVectors( B ) ); co_y := y -> Coefficients( Basis( V, bY ), co( y ) );
  # positions: x_p: 1..a, v: a+1..2a, z: 2a+1..2a+dy, x_{p-1}, ..., x_1
  n := a*( p+1 )+dy; pos := i -> 2*a+dy+a*( p-1-i );
  # the word z(y) prod x_i(vec[i]), i = p-1, ..., 1
  W := function( y, vec ) local r, i, l, k; r := []; if y <> fail and not IsZero( y ) then l := co_y( y ); for k in [ 1 .. dy ] do if not IsZero( l[k] ) then Append( r, [ 2*a+k, IntFFE( l[k] ) ] ); fi; od; fi;
    for i in Reversed( [ 1 .. p-1 ] ) do if not IsZero( vec[i] ) then l := co( vec[i] ); for k in [ 1 .. a ] do if not IsZero( l[k] ) then Append( r, [ pos( i )+k, IntFFE( l[k] ) ] ); fi; od; fi; od; return r; end;
  coll := FromTheLeftCollector( n ); for i in [ 1 .. n ] do SetRelativeOrder( coll, i, p ); od;
  for k in [ 1 .. a ] do w := B[k]; t := List( [ 1 .. p-1 ], i -> Zero( F ) ); t[1] := c*rho( w ); SetPower( coll, k, W( fail, t ) );
    for l in [ 1 .. a ] do s := B[l]; t := List( [ 1 .. p-1 ], i -> Zero( F ) ); for j in [ 0 .. p-2 ] do t[p-1-j] := ( -1 )^j*s^( j+1 )*w/( Factorial( j+1 )*One( F ) ); od; t[1] := t[1]+Q( s, w );
      SetConjugate( coll, a+l, k, Concatenation( [ a+l, 1 ], W( beta( s^p*w ), t ) ) );
      t := List( [ 1 .. p-1 ], i -> Zero( F ) ); t[p-1] := B[l]; t[1] := t[1]+b*rho( B[l] )*rho2( w ); SetConjugate( coll, pos( p-1 )+l, k, W( fail, t ) );
      for i in [ 2 .. p-1 ] do t := List( [ 1 .. p-1 ], i -> Zero( F ) ); for j in [ 0 .. i-1 ] do t[i-j] := ( -1 )^j*B[k]^j*B[l]/( Factorial( j )*One( F ) ); od; SetConjugate( coll, pos( i )+l, a+k, W( fail, t ) ); od; od;
    for l in [ 1 .. dy ] do t := List( [ 1 .. p-1 ], i -> Zero( F ) ); t[1] := yv[l]*rho( w ); SetConjugate( coll, 2*a+l, k, W( yv[l], t ) ); od; od;
  UpdatePolycyclicCollector( coll ); if not IsConfluent( coll ) then return fail; fi;
  return rec( G := PcpGroupByCollectorNC( coll ), p := p, a := a, q := q, F := F, B := B, dy := dy, pos := pos, co := co, n := n ); end;;
FF1_Check := function( p, a, b, e, c )
  local M, S, g, el, E, C, N, k, imgs, lam, i, t0;
  t0 := Runtime(); M := FF1_Model( p, a, b, e, c ); if M = fail then return "NOT CONSISTENT"; fi;
  S := PcGroupFpGroup( Image( IsomorphismFpGroup( M.G ) ) ); IsPGroup( S ); g := Pcgs( S );
  el := function( o, t ) return Product( [ 1 .. a ], k -> g[ o+k ]^IntFFE( M.co( t )[k] ) ); end;
  E := Subgroup( S, Concatenation( g{[ a+1 .. 2*a+M.dy ]}, g{[ M.pos( 1 )+1 .. M.pos( 1 )+a ]} ) ); C := Centralizer( S, E ); N := Normalizer( S, E ); k := Z( M.q );
  imgs := Concatenation( List( M.B, w -> el( 0, k^p*w ) ), List( M.B, s -> el( a, k^-1*s ) ), g{[ 2*a+1 .. 2*a+M.dy ]}, Concatenation( List( Reversed( [ 1 .. p-1 ] ), i -> List( M.B, t -> el( M.pos( i ), k^i*t ) ) ) ) );
  lam := GroupHomomorphismByImages( S, S, g, imgs );
  return [ "log_p|S|", Length( g ), "|Y|", p^M.dy, "class", NilpotencyClassOfGroup( S ), "rank", RankPGroup( S ), "exp", Exponent( S ), "E el.ab., C_S(E)=E", IsElementaryAbelian( E ) and C = E,
    "N_S(E)=E<x_2>", N = ClosureGroup( E, g{[ M.pos( 2 )+1 .. M.pos( 2 )+a ]} ) and Index( N, E ) = M.q, "lambda in Aut(S)", lam <> fail and IsBijective( lam ), "ms", Runtime()-t0 ]; end;;
