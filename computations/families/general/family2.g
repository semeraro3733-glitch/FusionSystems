#############################################################################
##
##  family2.g    The groups S_b^m(q) of order q^(m+1), p >= 5, 3 <= m <= p-1, q = p^a, and their torus.
##
##  N is the Lie algebra over GF(p) with elements x_i(t), 1 <= i <= m, t in GF(q), and
##       [ x_i(t), x_{p-i}(w) ] = x_1( (-1)^i b (tw)^sigma ),  p-m <= i <= m,  sigma = q/p,     all other brackets 0.
##  It has class at most 2, so N is a group with  m n = m + n + [m,n]/2.  D_s : x_{i+1}(t) -> x_i(st), x_1(t) -> 0 is a derivation of N, and
##  S_b = N : { v(s) : s in GF(q) }, where  n^v(s) = exp( D_s )( n ).
##  E = { v(s) x_1(r) },  Lambda = { lambda_k : v(s) -> v(k^-1 s), x_i(t) -> x_i(k^i t) }, k in GF(q)^*.
##
##  Here b = 0 if m = p-1 or m < p/2.  S_b(q) is S_b^(p-2)(q).
##
##  FF2_Model( p, a, b, m ) returns the pc group; FF2_Check( p, a, b, m ) checks: the presentation is consistent; |S|, class, exponent (for the generators and products of the form
##  v x); C_S(E) = E, N_S(E) = <v,x_2,x_1> of order q^3; lambda_k is an automorphism and acts on E as diag( k^-1, k ).
##
LoadPackage( "polycyclic", false );;
FF2_Co := function( F, B, p, z ) return List( Coefficients( B, z ), IntFFE ); end;;
FF2_Model := function( p, a, b, m )
  local F, B, n, coll, idx, word, toProduct, i, j, k, l, t, s, vec, fac, sg, G, gens;
  F := GF( p^a ); B := Basis( F, List( [ 0 .. a-1 ], i -> Z( p^a )^i ) ); n := a*( m+1 ); sg := p^( a-1 );
  # generators: v: 1..a, x_m: a+1..2a, ..., x_1: last a.  position of the block x_i:
  idx := i -> a*( m+1-i );
  # a Lie element, given by the list vec[i] in F, as the product x_m(..) ... x_1(..): the factor x_1 is corrected by -1/2 sum_{i>j} [ x_i(t_i), x_j(t_j) ]
  toProduct := function( vec ) local c, i, w, l, k; c := vec[1];
    for i in [ p-m .. m ] do if i > p-i then c := c - ( -1 )^i*b*( vec[i]*vec[p-i] )^sg/( 2*One( F ) ); fi; od;
    w := []; for i in Reversed( [ 1 .. m ] ) do l := FF2_Co( F, B, p, vec[i] ); if i = 1 then l := FF2_Co( F, B, p, c ); fi;
      for k in [ 1 .. a ] do if l[k] <> 0 then Append( w, [ idx( i )+k, l[k] ] ); fi; od; od; return w; end;
  coll := FromTheLeftCollector( n ); for i in [ 1 .. n ] do SetRelativeOrder( coll, i, p ); od;
  for k in [ 1 .. a ] do s := B[k];
    # x_i(t)^v(s) = sum_j x_{i-j}( s^j t )/j!
    for i in [ 2 .. m ] do for l in [ 1 .. a ] do t := B[l]; vec := List( [ 1 .. m ], j -> Zero( F ) ); fac := One( F );
      for j in [ 0 .. i-1 ] do if j > 0 then fac := fac/( j*One( F ) ); fi; vec[i-j] := fac*s^j*t; od; SetConjugate( coll, idx( i )+l, k, toProduct( vec ) ); od; od;
  od;
  # x_j(w)^x_i(t) = x_j(w) [ x_j(w), x_i(t) ]  for i > j, i+j = p
  for i in [ p-m .. m ] do j := p-i; if i > j then for k in [ 1 .. a ] do for l in [ 1 .. a ] do
      SetConjugate( coll, idx( j )+l, idx( i )+k, Concatenation( [ idx( j )+l, 1 ], Concatenation( List( [ 1 .. a ], function( r ) local e; e := FF2_Co( F, B, p, ( -1 )^j*b*( B[l]*B[k] )^sg )[r];
          if e = 0 then return []; else return [ idx( 1 )+r, e ]; fi; end ) ) ) ); od; od; fi; od;
  UpdatePolycyclicCollector( coll ); if not IsConfluent( coll ) then return fail; fi;
  G := PcpGroupByCollectorNC( coll ); return rec( G := G, F := F, B := B, idx := idx, a := a, p := p, b := b, n := n, gens := GeneratorsOfGroup( G ) ); end;;
FF2_Check := function( p, a, b, m )
  local M, S, g, x, v, E, N, C, k, lam, imgs, i, t0, o, q, el;
  t0 := Runtime(); q := p^a; M := FF2_Model( p, a, b, m ); if M = fail then return "NOT CONSISTENT"; fi;
  S := PcGroupFpGroup( Image( IsomorphismFpGroup( M.G ) ) ); IsPGroup( S ); g := Pcgs( S );
  x := function( i, t ) return Product( [ 1 .. a ], k -> g[ M.idx( i )+k ]^FF2_Co( M.F, M.B, p, t )[k] ); end; v := function( s ) return Product( [ 1 .. a ], k -> g[k]^FF2_Co( M.F, M.B, p, s )[k] ); end;
  E := Subgroup( S, Concatenation( g{[ 1 .. a ]}, g{[ M.idx( 1 )+1 .. M.idx( 1 )+a ]} ) ); C := Centralizer( S, E ); N := Normalizer( S, E );
  k := Z( q ); imgs := Concatenation( List( M.B, s -> v( k^-1*s ) ), Concatenation( List( Reversed( [ 1 .. m ] ), i -> List( M.B, t -> x( i, k^i*t ) ) ) ) );
  lam := GroupHomomorphismByImages( S, S, g, imgs ); el := List( [ 1 .. 200 ], i -> Random( S ) );
  return rec( p := p, q := q, b := b, logorder := Length( g ), class := NilpotencyClassOfGroup( S ), rank := RankPGroup( S ), Z := Size( Center( S ) ) = q, exp := ForAll( el, y -> IsOne( y^p ) ), CE := C = E, Eelab := IsElementaryAbelian( E ) and Size( E ) = q^2,
    NE := N = ClosureGroup( E, g{[ M.idx( 2 )+1 .. M.idx( 2 )+a ]} ) and Size( N ) = q^3, lambda := lam <> fail and IsBijective( lam ), ms := Runtime()-t0 ); end;;
